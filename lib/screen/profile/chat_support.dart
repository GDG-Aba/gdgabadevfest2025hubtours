import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:maxplug/controller/kyc_provider/kyc_status_provider.dart';
import 'package:maxplug/data/Chat_services/chat_model.dart';
import 'package:maxplug/data/Chat_services/chat_services.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_text_field.dart';

// Customer's view of the chat with support
class ChatWithSupportScreen extends ConsumerStatefulWidget {
  // Use a static constant for the Support ID for clarity
  static const String receiverId = SUPPORT_USER_ID;

  const ChatWithSupportScreen({super.key});

  @override
  ConsumerState<ChatWithSupportScreen> createState() =>
      _ChatWithSupportScreenState();
}

class _ChatWithSupportScreenState extends ConsumerState<ChatWithSupportScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final String _currentUserId;
  late final String _chatRoomId;

  @override
  void initState() {
    super.initState();
    // Safely get user ID and calculate chat room ID
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // In a real app, handle unauthenticated state (e.g., navigate to login)
      throw Exception("User must be authenticated for ChatWithSupportScreen.");
    }
    _currentUserId = user.uid;
    _chatRoomId = ChatService.getChatRoomId(
      _currentUserId,
      ChatWithSupportScreen.receiverId,
    );
  }

  // Function to send the message
  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      // 1. Capture text and clear the input field immediately
      _messageController.clear();
      // Use setState to ensure the UI rebuilds instantly after clearing the text field
      setState(() {});

      // 2. Scroll down immediately to make the UI feel responsive
      _scrollToBottom();

      try {
        final chatService = ref.read(chatServiceProvider);
        // 3. Perform the asynchronous database write
        await chatService.sendMessage(
          _chatRoomId,
          text, // Use the captured text
          ChatWithSupportScreen.receiverId,
        );

        // Note: The message display is handled by the StreamProvider,
        // which will automatically refresh the list when the database updates.
      } catch (e) {
        print('Error sending message: $e');
        // Optionally show a SnackBar error to the user
      }
    }
  }

  void _scrollToBottom() {
    // Only scroll if we have clients
    if (_scrollController.hasClients) {
      // Use a shorter duration for a faster, snappier feel
      _scrollController.animateTo(
        _scrollController.position.minScrollExtent,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // --- Widget Builders ---

  // Builds a single chat message bubble
  Widget _buildMessageBubble(Message message) {
    // Determine if the message was sent by the current user
    final isCurrentUser = message.senderId == _currentUserId;

    // Define colors and alignment based on sender
    final bubbleColor = isCurrentUser ? primary : Colors.white;
    final textColor = isCurrentUser ? Colors.white : black;
    final alignment =
        isCurrentUser ? Alignment.centerRight : Alignment.centerLeft;

    // Format time for display
    final timeString =
        '${message.timestamp.toDate().hour.toString().padLeft(2, '0')}:${message.timestamp.toDate().minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: alignment,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
              0.75.sw, // Message bubbles take up a maximum of 75% of screen width
        ),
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
                  // Double-Tick (WhatsApp style)
                  Icon(
                    Icons.done_all,
                    size: 14.sp,
                    // If read, use the accent color (green for read)
                    color:
                        message.isRead
                            ? Colors.grey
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
    final chatAsyncValue = ref.watch(chatStreamProvider(_chatRoomId));

    return Scaffold(
      appBar: const CustomAppbar(title: "Chat with Support"),
      backgroundColor: scaffoldBackgroundColor,
      body: Column(
        children: [
          Expanded(
            // Use the stream builder based on the async value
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
                      "Start your conversation with the support team!",
                      color: Colors.grey,
                    ),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  // Reverse to show the newest messages at the bottom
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
              top: false, // Ensure the input is above the keyboard
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField1(
                      controller: _messageController,
                      hint: "Type your message...",
                      onTap: _sendMessage,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  InkWell(
                    onTap: _sendMessage,
                    child: CircleAvatar(
                      radius: 25.r,
                      backgroundColor: primary,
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
