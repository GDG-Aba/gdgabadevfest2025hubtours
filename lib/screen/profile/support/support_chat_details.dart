import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/data/Chat_services/chat_model.dart';
import 'package:maxplug/data/Chat_services/chat_services.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

// --- MOCK CONSTANTS & WIDGETS (Must match the setup in ChatWithSupportScreen) ---
const Color white = Colors.white;
const Color black = Colors.black;
const Color grey = Color(0xFF8E8E93);
const Color primary = Colors.blue;
const Color accentColor = Color(0xFF34C759);
const Color scaffoldBackgroundColor = Color(0xFFF2F2F7);

// Support Agent's view of a specific chat with a customer
class SupportChatDetailScreen extends ConsumerStatefulWidget {
  final String chatRoomId;
  final String customerUserId;

  const SupportChatDetailScreen({
    super.key,
    required this.chatRoomId,
    required this.customerUserId,
  });

  @override
  ConsumerState<SupportChatDetailScreen> createState() =>
      _SupportChatDetailScreenState();
}

class _SupportChatDetailScreenState
    extends ConsumerState<SupportChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final String _currentUserId;
  String _customerName = 'Customer';

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception(
        "User must be authenticated for SupportChatDetailScreen.",
      );
    }
    _currentUserId = user.uid;
    // Safety check: ensure the current user is the support ID
    if (_currentUserId != SUPPORT_USER_ID) {
      print("Error: Non-support user accessing support detail screen.");
    }

    // Fetch customer name
    _fetchCustomerName();
  }

  // Fetch customer name from Firestore
  Future<void> _fetchCustomerName() async {
    try {
      final userDoc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(widget.customerUserId)
              .get();

      if (userDoc.exists && mounted) {
        final data = userDoc.data();
        setState(() {
          _customerName =
              data?['name'] ??
              data?['displayName'] ??
              data?['fullName'] ??
              data?['firstName'] ??
              'Customer';
        });
      }
    } catch (e) {
      print('Error fetching customer name: $e');
    }
  }

  // Function to send the message
  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      try {
        final chatService = ref.read(chatServiceProvider);
        // The receiver for the Support Agent is the specific customerUserId
        await chatService.sendMessage(
          widget.chatRoomId,
          text,
          widget.customerUserId,
        );

        _messageController.clear();
        _scrollToBottom();
      } catch (e) {
        print('Error sending message: $e');
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // --- Widget Builders ---

  // Builds a single chat message bubble (reused logic from customer screen)
  Widget _buildMessageBubble(Message message) {
    final isCurrentUser = message.senderId == _currentUserId;

    // Support Agent sends in accent color (green), Customer receives in white/default (primary blue)
    final bubbleColor = isCurrentUser ? accentColor : Colors.white;
    final textColor = isCurrentUser ? Colors.white : black;
    final alignment =
        isCurrentUser ? Alignment.centerRight : Alignment.centerLeft;

    final timeString =
        '${message.timestamp.toDate().hour.toString().padLeft(2, '0')}:${message.timestamp.toDate().minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: alignment,
      child: Container(
        constraints: BoxConstraints(maxWidth: 0.75.sw),
        padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
        margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 10.w),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16.r),
            topRight: Radius.circular(16.r),
            bottomLeft:
                isCurrentUser ? Radius.circular(16.r) : Radius.circular(4.r),
            bottomRight:
                isCurrentUser ? Radius.circular(4.r) : Radius.circular(16.r),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 2,
              offset: const Offset(1, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AppText.body(
              message.text,
              color: textColor,
              fontSize: 14.sp,
              textAlign: TextAlign.start,
              fontWeight: FontWeight.w500,
            ),
            SizedBox(height: 3.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText.body(
                  timeString,
                  color: textColor.withOpacity(0.6),
                  fontSize: 10.sp,
                ),
                if (isCurrentUser) ...[
                  SizedBox(width: 5.w),
                  // Double-Tick: Only visible to the sender (Support Agent)
                  Icon(
                    Icons.done_all,
                    size: 14.sp,
                    // Check if the CUSTOMER (receiver) has read the message
                    color:
                        message.isRead
                            ? primary // Use primary blue for Support's read indicator
                            : textColor.withOpacity(0.6),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch the chat stream provider, passing the unique chatRoomId
    final chatAsyncValue = ref.watch(chatStreamProvider(widget.chatRoomId));

    return Scaffold(
      appBar: CustomAppbar(title: "Chat with $_customerName"),
      backgroundColor: scaffoldBackgroundColor,
      body: Column(
        children: [
          Expanded(
            child: chatAsyncValue.when(
              loading:
                  () => const Center(
                    child: CircularProgressIndicator(color: primary),
                  ),
              error: (err, stack) {
                print('Chat Error: $err');
                return Center(
                  child: AppText.body(
                    "Error loading chat: ${err.toString().split(':')[0]}",
                    color: Colors.red,
                  ),
                );
              },
              data: (messages) {
                if (messages.isEmpty) {
                  return Center(
                    child: AppText.body(
                      "Start your conversation with the customer!",
                      color: grey,
                    ),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: messages.length,
                  padding: EdgeInsets.only(top: 10.h),
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return _buildMessageBubble(message);
                  },
                );
              },
            ),
          ),
          // Message Input Container
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField1(
                      controller: _messageController,
                      hint: "Reply to $_customerName...",
                      onTap: _sendMessage,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  InkWell(
                    onTap: _sendMessage,
                    child: CircleAvatar(
                      radius: 25.r,
                      backgroundColor: accentColor,
                      child: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
