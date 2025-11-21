import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/card/card_actions.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class MoreCardOptionScreen extends ConsumerStatefulWidget {
  final String cardId;
  final String currency;
  final bool isFrozen;

  const MoreCardOptionScreen({
    super.key,
    required this.cardId,
    this.currency = 'NGN',
    this.isFrozen = false,
  });

  @override
  ConsumerState<MoreCardOptionScreen> createState() =>
      _MoreCardOptionScreenState();
}

class _MoreCardOptionScreenState extends ConsumerState<MoreCardOptionScreen> {
  bool _isLoading = false;
  bool _isFrozen = false;

  @override
  void initState() {
    super.initState();
    _isFrozen = widget.isFrozen;
  }

  Future<void> _handleFreezeUnfreeze() async {
    setState(() => _isLoading = true);

    final action = _isFrozen ? CardAction.unfreeze : CardAction.freeze;
    final service = ref.read(cardActionServiceProvider);

    final result = await service.performCardAction(
      cardId: widget.cardId,
      action: action,
    );

    setState(() => _isLoading = false);

    if (result != null) {
      setState(() {
        _isFrozen = !_isFrozen;
      });

      // Optional: Navigate back after successful action
      // Navigator.of(context).pop();
    }
  }

  Future<void> _handleDisableCard() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Disable Card'),
            content: const Text(
              'Are you sure you want to disable this card? This action may be irreversible.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Disable'),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    final service = ref.read(cardActionServiceProvider);
    final result = await service.performCardAction(
      cardId: widget.cardId,
      action: CardAction.disable,
    );

    setState(() => _isLoading = false);

    if (result != null) {
      // Navigate back to cards screen after successful disable
      Navigator.of(context).pop();
    }
  }

  void _handleCustomerSupport() {
    // Navigate to customer support/chat page
    // Replace 'supportchat' with your actual route constant
    ref.read(routerProvider).pushNamed(chatsupport);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: 'Card Settings'),
      backgroundColor: scaffoldBackgroundColor,
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // _buildSectionTitle(),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildSettingsItem(
                        _isFrozen ? 'Unfreeze Card' : 'Freeze Card',
                        Icons.chevron_right,
                        onTap: _handleFreezeUnfreeze,
                      ),
                      _buildSettingsItem(
                        'Disable Card',
                        Icons.chevron_right,
                        onTap: _handleDisableCard,
                        textColor: Colors.red,
                      ),
                      _buildSettingsItem(
                        'Customer Support',
                        Icons.chevron_right,
                        onTap: _handleCustomerSupport,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Card info display
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isFrozen ? Icons.ac_unit : Icons.credit_card,
                        color: _isFrozen ? Colors.blue : Colors.green,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText.body(
                              'Card Status',
                              fontSize: 12.sp,
                              color: Colors.grey.shade700,
                            ),
                            const SizedBox(height: 4),
                            AppText.body(
                              _isFrozen ? 'Frozen' : 'Active',
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: _isFrozen ? Colors.blue : Colors.green,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),

          const NotificationTab(),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(
    String title,
    IconData icon, {
    VoidCallback? onTap,
    Color? textColor,
  }) {
    return InkWell(
      onTap: _isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText.body(title, fontSize: 15.sp, color: textColor ?? black),
            Icon(icon, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return AppText.body(
      title,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Colors.black,
    );
  }
}
