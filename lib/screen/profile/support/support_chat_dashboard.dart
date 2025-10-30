import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/data/Chat_services/chat_services.dart';
import 'package:maxplug/screen/profile/support/support_chat_details.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

const Color white = Colors.white;
const Color black = Colors.black;
const Color grey = Color(0xFF8E8E93);
const Color primary = Colors.blue;
const Color accentColor = Color(0xFF34C759);
const Color scaffoldBackgroundColor = Color(0xFFF2F2F7);

// Support Agent's view showing a list of all active customer chats
class SupportChatListScreen extends ConsumerWidget {
  const SupportChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supportChatsAsyncValue = ref.watch(supportChatsStreamProvider);

    return Scaffold(
      appBar: const CustomAppbar(title: "Support Dashboard"),
      body: supportChatsAsyncValue.when(
        loading:
            () => const Center(
              child: CircularProgressIndicator(color: primaryLight),
            ),
        error: (err, stack) {
          print('Support Chat List Error: $err');
          print('Stack trace: $stack');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText.body(
                  "Error loading chats: ${err.toString()}",
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.h),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(supportChatsStreamProvider);
                  },
                  child: Text('Retry'),
                ),
              ],
            ),
          );
        },
        data: (chatRooms) {
          print('Support Chat Rooms Loaded: ${chatRooms.length}');
          if (chatRooms.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText.body("No active support conversations.", color: grey),
                  SizedBox(height: 10.h),
                  AppText.body(
                    "Make sure you're logged in as support staff.",
                    color: grey,
                    fontSize: 12.sp,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: chatRooms.length,
            itemBuilder: (context, index) {
              final chatRoom = chatRooms[index];
              return ChatRoomTile(chatRoom: chatRoom);
            },
          );
        },
      ),
    );
  }
}

class ChatRoomTile extends StatelessWidget {
  final ChatRoomInfo chatRoom;
  const ChatRoomTile({super.key, required this.chatRoom});

  // Fetch customer name from Firestore
  Future<String> _getCustomerName() async {
    try {
      final userDoc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(chatRoom.customerId)
              .get();

      if (userDoc.exists) {
        final data = userDoc.data();
        // Try different possible field names for the name
        final name =
            data?['name'] ??
            data?['displayName'] ??
            data?['fullName'] ??
            data?['firstName'] ??
            'Customer';
        return name;
      }
      return 'Customer';
    } catch (e) {
      print('Error fetching customer name: $e');
      return 'Customer';
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor =
        chatRoom.unreadCount > 0 ? accentColor : grey.withOpacity(0.5);
    final isUnread = chatRoom.unreadCount > 0;

    return Container(
      decoration: BoxDecoration(
        color: white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 0.5),
        ),
      ),
      child: FutureBuilder<String>(
        future: _getCustomerName(),
        builder: (context, snapshot) {
          final customerName = snapshot.data ?? 'Loading...';

          return ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 8.h,
            ),
            leading: CircleAvatar(
              backgroundColor:
                  isUnread
                      ? primary.withOpacity(0.2)
                      : primary.withOpacity(0.1),
              child: Icon(Icons.person_pin, color: isUnread ? primary : grey),
            ),
            title: AppText.body(
              customerName,
              fontWeight: isUnread ? FontWeight.bold : FontWeight.w500,
              fontSize: 15.sp,
            ),
            subtitle: AppText.body(
              chatRoom.lastMessageText,
              color: isUnread ? black : grey,
              fontSize: 13.sp,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText.body(
                  '${chatRoom.lastMessageTimestamp.toDate().hour.toString().padLeft(2, '0')}:${chatRoom.lastMessageTimestamp.toDate().minute.toString().padLeft(2, '0')}',
                  color: grey,
                  fontSize: 10.sp,
                ),
                SizedBox(height: 4.h),
                if (chatRoom.unreadCount > 0)
                  Container(
                    padding: EdgeInsets.all(5.w),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      shape: BoxShape.circle,
                    ),
                    child: AppText.body(
                      chatRoom.unreadCount.toString(),
                      color: white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) => SupportChatDetailScreen(
                        chatRoomId: chatRoom.chatRoomId,
                        customerUserId: chatRoom.customerId,
                      ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
