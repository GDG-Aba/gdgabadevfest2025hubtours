import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'chat_model.dart'; // Assuming this defines the Message model

// --- Configuration Constants ---
// MANDATORY: The support user's ID
const String SUPPORT_USER_ID = 'SMXTrm2Edidc2xkY4Y5gOKln3g63';
const String _APP_ID = 'maxplug_app'; // Placeholder for the app ID

// --- Support Models ---

// Model to represent a single active chat room for the support dashboard view.
class ChatRoomInfo {
  final String chatRoomId;
  final String customerId;
  final String lastMessageText;
  final Timestamp lastMessageTimestamp;
  final int unreadCount; // Number of messages unread by the Support Agent

  ChatRoomInfo({
    required this.chatRoomId,
    required this.customerId,
    required this.lastMessageText,
    required this.lastMessageTimestamp,
    this.unreadCount = 0,
  });

  factory ChatRoomInfo.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    // Find the customer ID (the member that is NOT the SUPPORT_USER_ID)
    final customerId = (data['members'] as List<dynamic>?)?.firstWhere(
      (id) => id != SUPPORT_USER_ID,
      orElse: () => 'Unknown User',
    );

    // Calculate unread count for the SUPPORT_USER_ID
    final unreadMap = data['unreadCounts'] as Map<String, dynamic>? ?? {};
    final unreadCount = unreadMap[SUPPORT_USER_ID] ?? 0;

    return ChatRoomInfo(
      chatRoomId: doc.id,
      customerId: customerId ?? 'Unknown User',
      lastMessageText: data['lastMessageText'] ?? 'Start of chat...',
      lastMessageTimestamp: data['lastMessageTimestamp'] ?? Timestamp.now(),
      unreadCount: unreadCount,
    );
  }
}

// --- Providers ---

final chatServiceProvider = Provider((ref) => ChatService());

// Stream provider for messages in a SPECIFIC chat room (reused for Customer and Support Detail)
// We use .family to pass the required chatRoomId
final chatStreamProvider = StreamProvider.family
    .autoDispose<List<Message>, String>((ref, chatRoomId) {
      final service = ref.watch(chatServiceProvider);
      return service.getMessagesStream(chatRoomId);
    });

// Stream provider for the SUPPORT view (list of all active chat rooms)
final supportChatsStreamProvider =
    StreamProvider.autoDispose<List<ChatRoomInfo>>((ref) {
      print('supportChatsStreamProvider CALLED');
      final service = ref.watch(chatServiceProvider);
      return service.getSupportChatRoomsStream();
    });

// --- Chat Service Implementation ---

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _currentUserId {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw Exception("User is not authenticated.");
    }
    print('uid');
    print(uid);
    return uid;
  }

  // Calculates the unique chat room ID by sorting member UIDs
  static String getChatRoomId(String userId1, String userId2) {
    List<String> ids = [userId1, userId2];
    ids.sort();
    return ids.join('_');
  }

  // Full path to the main 'chats' collection
  CollectionReference get _chatRoomsCollection {
    // Stores chat rooms in the public space for cross-user access
    return _firestore
        .collection('artifacts')
        .doc(_APP_ID)
        .collection('public')
        .doc('data')
        .collection('chats');
  }

  // --- NEW: Method to clear the entire local Firestore cache ---
  Future<void> clearLocalCache() async {
    try {
      print('Attempting to clear Firestore persistence (local cache)...');
      // NOTE: This clears ALL cached data for ALL collections and requires
      // the database to be idle (no active streams/writes).
      await _firestore.clearPersistence();
      print('Firestore persistence cleared successfully.');
    } catch (e) {
      // Often fails if there are active listeners, but is still worth the attempt.
      print('Error clearing Firestore persistence: $e');
    }
  }

  // --- READ: Get Real-time Stream of Messages ---

  Stream<List<Message>> getMessagesStream(String chatRoomId) {
    final receiverId = _currentUserId;

    // Mark messages as read as soon as the stream starts listening
    _markMessagesAsRead(chatRoomId, receiverId);

    return _chatRoomsCollection
        .doc(chatRoomId)
        .collection('messages')
        .orderBy(
          'timestamp',
          descending: true,
        ) // Newest messages at top for reverse list
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Message.fromFirestore(doc)).toList(),
        );
  }

  // --- SUPPORT VIEW: Get List of Active Chat Rooms ---

  Stream<List<ChatRoomInfo>> getSupportChatRoomsStream() {
    if (_currentUserId != SUPPORT_USER_ID) {
      print('_currentUserId');
      print(_currentUserId);
      print('Warning: Only SUPPORT_USER_ID should call this stream.');
      return Stream.value([]);
    }

    return _chatRoomsCollection
        .where('members', arrayContains: SUPPORT_USER_ID)
        .orderBy(
          'lastMessageTimestamp',
          descending: true,
        ) // Sort by most recent activity
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => ChatRoomInfo.fromFirestore(doc))
                  .toList(),
        );
  }

  // --- WRITE: Send Message ---

  Future<void> sendMessage(
    String chatRoomId,
    String message,
    String receiverId,
  ) async {
    final timestamp = Timestamp.now();
    final senderId = _currentUserId;

    final newMessage = Message(
      senderId: senderId,
      receiverId: receiverId,
      text: message,
      timestamp: timestamp,
      isRead: false,
    );

    // 1. Write message to the subcollection
    await _chatRoomsCollection
        .doc(chatRoomId)
        .collection('messages')
        .add(newMessage.toMap());

    // 2. Update the parent chat room document with metadata and increment unread count for the receiver
    await _chatRoomsCollection.doc(chatRoomId).set({
      'members': [senderId, receiverId],
      'lastMessageText': message,
      'lastMessageTimestamp': timestamp,
      // Increment the unread count for the receiver
      'unreadCounts': {receiverId: FieldValue.increment(1)},
    }, SetOptions(merge: true));
  }

  // --- UPDATE: Mark Messages as Read ---
  Future<void> _markMessagesAsRead(String chatRoomId, String receiverId) async {
    // 1. Find and update all unread messages addressed to this receiverId
    final unreadMessages =
        await _chatRoomsCollection
            .doc(chatRoomId)
            .collection('messages')
            .where('receiverId', isEqualTo: receiverId)
            .where('isRead', isEqualTo: false)
            .get();

    if (unreadMessages.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (var doc in unreadMessages.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    // 2. Reset the unread count for this user in the parent document
    batch.update(_chatRoomsCollection.doc(chatRoomId), {
      'unreadCounts.$receiverId': 0,
    });

    await batch.commit();
  }

  Future<String> getOrCreateSupportChatRoom() async {
    final currentUserId = _currentUserId;
    final chatRoomId = getChatRoomId(currentUserId, SUPPORT_USER_ID);

    // Check if chat room exists, if not create it
    final doc = await _chatRoomsCollection.doc(chatRoomId).get();

    if (!doc.exists) {
      // Create the document if it doesn't exist
      await _chatRoomsCollection.doc(chatRoomId).set({
        'members': [currentUserId, SUPPORT_USER_ID],
        'lastMessageText': 'Start of conversation',
        'lastMessageTimestamp': Timestamp.now(),
        'unreadCounts': {currentUserId: 0, SUPPORT_USER_ID: 0},
      });
    }

    return chatRoomId;
  }
}
