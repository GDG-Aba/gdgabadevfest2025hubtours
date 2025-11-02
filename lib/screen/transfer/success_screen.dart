import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Corrected import to flutter_riverpod
import 'package:google_fonts/google_fonts.dart';

// --- START: Required Placeholder Definitions for self-containment ---

// Placeholder for colors and text utility
// Assuming these are defined in your constants and utils files,
// but included here so the screen can be runnable.

const Color primary = Color(0xFF00C853); // A bright green
const Color secondary = Color(0xFF1E88E5); // A nice blue
const Color primaryLight = Color(0xFF69F0AE);
const Color secondaryLight = Color(0xFF4FC3F7);
const Color black = Color(0xFF212121);
const Color lightGreen = Color(0xFFE8F5E9);
const Color scaffoldBackgroundColor = Color(0xFFFAFAFA);

class AppText {
  static Widget body(
    String text, {
    double? fontSize,
    Color? color,
    FontWeight? fontWeight,
    bool centered = false,
  }) {
    return Text(
      text,
      textAlign: centered ? TextAlign.center : TextAlign.left,
      style: GoogleFonts.inter(
        fontSize: fontSize ?? 14.sp,
        color: color ?? black,
        fontWeight: fontWeight,
      ),
    );
  }
}

class AppButton {
  static Widget primary({required String title, VoidCallback? onTap}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          // backgroundColor: Colors,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: AppText.body(
          title,
          color: black,
          fontWeight: FontWeight.w700,
          fontSize: 16.sp,
        ),
      ),
    );
  }
}

// Transaction Response Model (Placeholder - replace with your actual model)
class TransactionResponse {
  final String status; // 'success' or 'failed'
  final String message;
  final double? amount;
  final String? accountName;
  final String? bankName;

  TransactionResponse({
    required this.status,
    required this.message,
    this.amount,
    this.accountName,
    this.bankName,
  });
}

// Current tab index provider is assumed to be defined elsewhere
final currentTabIndexProvider = StateProvider<int>((ref) => 0);

// --- END: Required Placeholder Definitions ---

class SuccessScreen extends ConsumerWidget {
  // Field to receive the transaction result from GoRouter's state.extra
  final TransactionResponse response;

  // Constructor must take the response object
  const SuccessScreen({super.key, required this.response});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine if it was a success
    final isSuccess = response.status == 'success';

    // Set colors and text based on status
    final titleText =
        isSuccess ? "Transaction Successful" : "Transaction Failed";
    final messageColor = isSuccess ? black : Colors.red;
    final iconColor = isSuccess ? Colors.green.shade600 : Colors.red.shade600;
    final messageBackgroundColor =
        isSuccess ? lightGreen : Colors.red.withOpacity(0.1);

    // Build dynamic success message
    String transactionMessage;
    if (isSuccess) {
      final amountFormatted =
          '₦${response.amount?.toStringAsFixed(2) ?? '0.00'}';
      transactionMessage =
          "Congratulations! Your transfer of $amountFormatted to ${response.accountName} (${response.bankName}) was successful.";
    } else {
      transactionMessage = response.message;
    }

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Icon(
              isSuccess ? Icons.check_circle_outline : Icons.cancel_outlined,
              color: iconColor,
              size: 80.h,
            ),
            SizedBox(height: 20.h),
            AppText.body(
              titleText,
              centered: true,
              fontSize: 32.sp,
              color: messageColor,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 20.h),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              decoration: BoxDecoration(
                color: messageBackgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: AppText.body(
                transactionMessage,
                centered: true,
                color: isSuccess ? black : Colors.red.shade800,
                fontSize: 15.sp,
              ),
            ),
            SizedBox(height: 30.h),

            // Show receipt options only on success
            if (isSuccess)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- Share Receipt Button ---
                  _ReceiptButton(
                    icon: Icons.share,
                    label: "Share receipt",
                    onTap: () {
                      // Implement sharing logic here
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Share functionality Tapped")),
                      );
                    },
                  ),
                  SizedBox(width: 10.w),
                  // --- Download Receipt Button ---
                  _ReceiptButton(
                    icon: Icons.download_for_offline_outlined,
                    label: "Download receipt",
                    onTap: () {
                      // Implement download logic here
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Download functionality Tapped"),
                        ),
                      );
                    },
                  ),
                ],
              ),

            const Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: AppButton.primary(
                title: "Dismiss",
                onTap: () {
                  // Navigate to the dashboard/home tab by setting index
                  // Assuming index 3 corresponds to the home/main view
                  ref.read(currentTabIndexProvider.notifier).state = 3;
                },
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

// Helper widget for receipt buttons
class _ReceiptButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ReceiptButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(
          color: primaryLight.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primary, width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: black, size: 20),
            SizedBox(width: 6),
            AppText.body(
              label,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: black,
            ),
          ],
        ),
      ),
    );
  }
}
