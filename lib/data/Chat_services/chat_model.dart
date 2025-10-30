import 'package:cloud_firestore/cloud_firestore.dart';

// Represents a single chat message in the Firestore database.
class Message {
  final String senderId;
  final String receiverId;
  final String text;
  final Timestamp timestamp;
  final bool isRead; // If the receiver has read the message

  Message({
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.timestamp,
    this.isRead = false,
  });

  // Factory constructor to create a Message from a Firestore DocumentSnapshot
  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Message(
      senderId: data['senderId'] ?? '',
      receiverId: data['receiverId'] ?? '',
      text: data['text'] ?? '',
      timestamp: data['timestamp'] as Timestamp? ?? Timestamp.now(),
      isRead: data['isRead'] ?? false,
    );
  }

  // Convert Message object to a Map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'timestamp': timestamp,
      'isRead': isRead,
    };
  }
}
