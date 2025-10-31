import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/data/Chat_services/chat_services.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import '../../widgets/app_button.dart';

// List of authorized support email addresses
const List<String> SUPPORT_EMAILS = [
  'support@maxplug.com',
  'admin@maxplug.com', 'muhammedmonsur50@gmail.com',
  // Add more authorized emails here
];

class HelpAndSupportScreen extends ConsumerStatefulWidget {
  const HelpAndSupportScreen({super.key});

  @override
  ConsumerState<HelpAndSupportScreen> createState() =>
      _HelpAndSupportScreenState();
}

class _HelpAndSupportScreenState extends ConsumerState<HelpAndSupportScreen> {
  // Check if current user is a support staff member
  String? chatRoomId;

  bool get _isSupportStaff {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return false;
    return SUPPORT_EMAILS.contains(user.email!.toLowerCase());
  }

  @override
  void initState() {
    super.initState();
    _initializeChatRoom();
  }

  Future<void> _initializeChatRoom() async {
    try {
      final chatService = ref.read(chatServiceProvider);

      // 2. GUARANTEE the parent chat document exists before trying to read messages.
      final id = await chatService.getOrCreateSupportChatRoom();

      if (mounted) {
        setState(() {
          chatRoomId = id;
        });
      }

      // Optional: Manually mark messages as read AFTER the document is confirmed to exist
      // await chatService._markMessagesAsRead(id, chatService._currentUserId);
    } catch (e) {
      // Handle the error (e.g., user not logged in, show error message)
      print("Chat initialization error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // ref.invalidate(referralNotifierProvider);

    return Scaffold(
      appBar: const CustomAppbar(title: "Help and Support"),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // --- Common Issues Section ---
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildSettingsItem(
                    'Fix Funding Issues',
                    'Deposit not reflecting? Use here',
                    Icons.chevron_right,
                    fixfunding,
                  ),
                  _buildSettingsItem(
                    'Undelivered Transaction',
                    "Resolve all your transaction issues",
                    Icons.chevron_right,
                    undeliveredtransactions,
                  ),
                  _buildSettingsItem(
                    'Card Related Issues',
                    "See the frequent questions",
                    Icons.chevron_right,
                    carerelatedissues,
                  ),
                  _buildSettingsItem(
                    'Frequently Asked Questions',
                    "See the frequent questions",
                    Icons.chevron_right,
                    faq,
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            // --- Selfcare History Section ---
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildSettingsItem(
                    'My Selfcare History',
                    'View all your created issues',
                    Icons.chevron_right,
                    selfcare,
                  ),
                ],
              ),
            ),
            const Spacer(),
            // --- Chat Button ---
            AppText.body("Issue not listed above?"),
            SizedBox(height: 10.h),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppButton.primary(
                title: "Chat with us",
                onTap: () {
                  ref.read(routerProvider).pushNamed(chatsupport);
                },
              ),
            ),
            SizedBox(height: 10.h),
            // --- Support Staff Button (Only visible to authorized emails) ---
            if (_isSupportStaff)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: "View Customer Chats",
                  onTap: () {
                    ref.read(routerProvider).pushNamed(supportchatdashboard);
                  },
                ),
              ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  /// Builds a clickable setting item and handles navigation using Riverpod ref.
  Widget _buildSettingsItem(
    String title,
    String subTitle,
    IconData icon,
    String url,
  ) {
    return InkWell(
      onTap: () {
        ref.read(routerProvider).pushNamed(url);
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.body(title, fontSize: 15.sp, color: Colors.black),
                AppText.body(
                  subTitle,
                  fontSize: 12.sp,
                  color: Colors.black.withOpacity(.5),
                ),
              ],
            ),
            Icon(icon, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}
