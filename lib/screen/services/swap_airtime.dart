import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/airtime_swap_provider.dart/airtime_swap_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class SwapAirtimeScreen extends ConsumerStatefulWidget {
  const SwapAirtimeScreen({super.key});

  @override
  ConsumerState<SwapAirtimeScreen> createState() => _SwapAirtimeScreenState();
}

class _SwapAirtimeScreenState extends ConsumerState<SwapAirtimeScreen> {
  String? selectedNetworkId;
  String? selectedNetworkName;
  List<Network> networks = [];
  bool isLoadingNetworks = true;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController pinController = TextEditingController();

  String? identifier;
  String? sessionId;
  String? airtimeBalance;
  String? tariffPlan;
  String? tariffType;
  bool isOtpRequested = false;
  bool isOtpVerified = false;
  bool isLoading = false;
  bool isVerifyingOtp = false;

  @override
  void initState() {
    super.initState();
    _fetchNetworks();
  }

  // Fetch networks on screen load
  Future<void> _fetchNetworks() async {
    try {
      final fetchedNetworks =
          await ref.read(airtimeSwapNotifierProvider.notifier).fetchNetworks();
      setState(() {
        networks = fetchedNetworks;
        isLoadingNetworks = false;
      });
    } catch (e) {
      setState(() {
        isLoadingNetworks = false;
      });
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Error: ${e.toString()}',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  // Helper method to get network icon
  String? _getNetworkIcon(String? networkName) {
    if (networkName == null) return null;
    const networks = [mtnLogo, airtelLogo, gloLogo, etisalatLogo];
    final networkNames = ["MTN", "AIRTEL", "GLO", "9MOBILE"];
    final index = networkNames.indexWhere(
      (name) => name.toUpperCase() == networkName.toUpperCase(),
    );
    return index != -1 ? networks[index] : null;
  }

  void _showNetworkBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                "Select Network",
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 10),
              ...networks.map((network) {
                return ListTile(
                  dense: true,
                  leading:
                      _getNetworkIcon(network.network) != null
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              _getNetworkIcon(network.network)!,
                              width: 40.w,
                              height: 40.h,
                              fit: BoxFit.cover,
                            ),
                          )
                          : null,
                  title: AppText.body(network.network, fontSize: 14.sp),
                  subtitle: AppText.body(
                    "Charges: ${network.charges}%",
                    fontSize: 12.sp,
                    color: Colors.grey[600]!,
                  ),
                  onTap: () {
                    setState(() {
                      selectedNetworkId = network.networkId;
                      selectedNetworkName = network.network;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ref
        .read(notificationNotifierProvider.notifier)
        .show(
          NotificationData(
            title: isError ? 'Error!' : 'Success!',
            message: message,
            color: isError ? Colors.red : Colors.green,
            icon: isError ? Icons.error : Icons.check,
          ),
        );
  }

  void _showOtpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return SingleChildScrollView(
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: const Text(
                  "Enter OTP",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Enter the OTP sent to your phone number"),
                    const SizedBox(height: 16),
                    AppTextField2(
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      hint: "Enter OTP",
                      enabled: !isVerifyingOtp,
                    ),
                    if (isVerifyingOtp) ...[
                      const SizedBox(height: 16),
                      const CircularProgressIndicator(),
                      const SizedBox(height: 8),
                      const Text("Verifying OTP..."),
                    ],
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed:
                        isVerifyingOtp
                            ? null
                            : () {
                              Navigator.pop(context);
                            },
                    child: const Text("Cancel"),
                  ),
                  TextButton(
                    onPressed:
                        isVerifyingOtp
                            ? null
                            : () async {
                              setDialogState(() {
                                isVerifyingOtp = true;
                              });
                              setState(() {
                                isVerifyingOtp = true;
                              });
                              await _verifyOtp();
                              setDialogState(() {
                                isVerifyingOtp = false;
                              });
                              setState(() {
                                isVerifyingOtp = false;
                              });
                              if (mounted) {
                                Navigator.pop(context);
                              }
                            },
                    child: const Text("Verify"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPinDialog() {
    // Get default PIN based on selected network
    String getDefaultPin() {
      switch (selectedNetworkName?.toUpperCase()) {
        case 'MTN':
          return '0000';
        case 'AIRTEL':
          return '1234';
        case 'GLO':
          return '00000';
        case '9MOBILE':
          return 'N/A'; // or whatever default 9mobile uses
        default:
          return 'N/A';
      }
    }

    // Get PIN length info
    String getPinLengthInfo() {
      switch (selectedNetworkName?.toUpperCase()) {
        case 'MTN':
        case 'AIRTEL':
          return '4-digit';
        case 'GLO':
          return '5-digit';
        case '9MOBILE':
          return '4-digit'; // adjust if needed
        default:
          return '';
      }
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return SingleChildScrollView(
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              "Enter ${getPinLengthInfo()} PIN",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Please enter your $selectedNetworkName Share & Sell PIN to complete this Airtime Swap transaction.",
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "If you haven't changed it before, the default Share & Sell PIN for $selectedNetworkName is ${getDefaultPin()}.",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField2(
                  controller: pinController,
                  keyboardType: TextInputType.number,
                  hint: "Enter ${getPinLengthInfo()} PIN",
                  // obscureText: true, // Uncommented for security
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _sendAirtimeSwap();
                },
                child: const Text("Submit"),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _requestOtp() async {
    if (selectedNetworkId == null) {
      _showSnackBar('Please select a network', isError: true);
      return;
    }
    if (phoneController.text.trim().isEmpty) {
      _showSnackBar('Please enter phone number', isError: true);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ref
          .read(airtimeSwapNotifierProvider.notifier)
          .requestOtp(
            networkId: selectedNetworkId!,
            senderNumber: phoneController.text.trim(),
          );

      setState(() {
        isOtpRequested = true;
        identifier = response.identifier;
        isLoading = false;
      });

      _showSnackBar(response.message);
      _showOtpDialog();
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showSnackBar('Error: ${e.toString()}', isError: true);
    }
  }

  Future<void> _verifyOtp() async {
    if (otpController.text.trim().isEmpty) {
      _showSnackBar('Please enter OTP', isError: true);
      return;
    }

    try {
      final response = await ref
          .read(airtimeSwapNotifierProvider.notifier)
          .verifyOtp(identifier: identifier!, otp: otpController.text.trim());

      setState(() {
        isOtpVerified = true;
        sessionId = response.sessionId;
        airtimeBalance = response.airtimeBalance;
        tariffPlan = response.tariffPlan;
        tariffType = response.tariffType;
      });

      _showSnackBar(response.message);
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', isError: true);
      rethrow;
    }
  }

  Future<void> _sendAirtimeSwap() async {
    if (amountController.text.trim().isEmpty) {
      _showSnackBar('Please enter amount', isError: true);
      return;
    }
    if (pinController.text.trim().isEmpty) {
      _showSnackBar('Please enter PIN', isError: true);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ref
          .read(airtimeSwapNotifierProvider.notifier)
          .sendAirtimeSwap(
            networkId: selectedNetworkId!,
            amount: amountController.text.trim(),
            quantity: "1",
            pin: pinController.text.trim(),
            sessionId: sessionId!,
          );

      setState(() {
        isLoading = false;
      });

      _showSnackBar(response['data']?['message'] ?? 'Airtime swap successful!');

      // Reset form after successful transaction
      _resetForm();
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showSnackBar('Error: ${e.toString()}', isError: true);
    }
  }

  void _resetForm() {
    setState(() {
      selectedNetworkId = null;
      selectedNetworkName = null;
      phoneController.clear();
      amountController.clear();
      otpController.clear();
      pinController.clear();
      identifier = null;
      sessionId = null;
      airtimeBalance = null;
      tariffPlan = null;
      tariffType = null;
      isOtpRequested = false;
      isOtpVerified = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Airtime Swap"),
      body: Stack(
        children: [
          isLoadingNetworks
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20.h),
                      AppText.body(
                        "Network",
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _showNetworkBottomSheet,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  selectedNetworkName != null
                                      ? secondary.withOpacity(.5)
                                      : black,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              if (selectedNetworkName != null) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    _getNetworkIcon(selectedNetworkName)!,
                                    width: 32.w,
                                    height: 32.h,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                              ],
                              Expanded(
                                child: AppText.body(
                                  selectedNetworkName ?? "Select Network",
                                  fontSize: 14.sp,
                                  color:
                                      selectedNetworkName != null
                                          ? black
                                          : Colors.grey[600]!,
                                ),
                              ),
                              Icon(Icons.arrow_drop_down, color: black),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      AppText.body(
                        "Phone Number",
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 8),
                      AppTextField2(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        hint: "Enter Phone Number",
                        enabled: !isOtpVerified,
                      ),
                      SizedBox(height: 20.h),

                      if (!isOtpRequested)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AppButton.primary(
                            title:
                                isLoading ? "Requesting OTP..." : "Request OTP",
                            onTap: isLoading ? null : _requestOtp,
                          ),
                        ),

                      if (isOtpVerified) ...[
                        // Display verification details
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.green.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 20.sp,
                                  ),
                                  SizedBox(width: 8.w),
                                  AppText.body(
                                    "Verification Successful",
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              _buildInfoRow(
                                "Airtime Balance",
                                airtimeBalance ?? "N/A",
                              ),
                              SizedBox(height: 8.h),
                              _buildInfoRow("Tariff Plan", tariffPlan ?? "N/A"),
                              SizedBox(height: 8.h),
                              _buildInfoRow("Tariff Type", tariffType ?? "N/A"),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.h),
                        AppText.body(
                          "Amount",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        const SizedBox(height: 8),
                        AppTextField2(
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(left: 8, right: 4),
                            child: Container(
                              width: 30.w,
                              height: 30.h,
                              decoration: BoxDecoration(
                                color: primaryLight,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Center(
                                child: AppText.amount("₦", color: white),
                              ),
                            ),
                          ),
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          hint: "Enter Amount",
                        ),
                        SizedBox(height: 20.h),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AppButton.primary(
                            title:
                                isLoading ? "Processing..." : "Complete Swap",
                            onTap: isLoading ? null : _showPinDialog,
                          ),
                        ),
                      ],
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
          const NotificationTab(),
        ],
      ),
    );
  }
  //

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText.body(label, fontSize: 14.sp, color: Colors.grey[700]!),
        AppText.body(
          value,
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: black,
        ),
      ],
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    amountController.dispose();
    otpController.dispose();
    pinController.dispose();
    super.dispose();
  }
}
