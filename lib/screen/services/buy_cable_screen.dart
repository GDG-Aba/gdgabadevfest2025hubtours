import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/cable_provider/cable_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class BuyCableTvScreen extends ConsumerStatefulWidget {
  const BuyCableTvScreen({super.key});

  @override
  ConsumerState<BuyCableTvScreen> createState() => _BuyCableTvScreenState();
}

class _BuyCableTvScreenState extends ConsumerState<BuyCableTvScreen> {
  CableProvider? selectedProvider;
  CablePlan? selectedPlan;
  CustomerVerification? verifiedCustomer;
  List<CableProvider> providers = [];
  List<CablePlan> plans = [];

  final TextEditingController cardNumberController = TextEditingController();

  bool isLoadingProviders = true;
  bool isLoadingPlans = false;
  bool isVerifying = false;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    _fetchProviders();
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    super.dispose();
  }

  Future<void> _fetchProviders() async {
    setState(() => isLoadingProviders = true);

    try {
      final cableTvNotifier = ref.read(cableTvNotifierProvider.notifier);
      final fetchedProviders = await cableTvNotifier.fetchCableProviders();

      if (mounted) {
        setState(() {
          providers = fetchedProviders;
          isLoadingProviders = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoadingProviders = false);

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: e.toString().replaceAll('Exception: ', ''),
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    }
  }

  Future<void> _fetchPlans(String providerName) async {
    setState(() {
      isLoadingPlans = true;
      plans = [];
      selectedPlan = null;
    });

    try {
      final cableTvNotifier = ref.read(cableTvNotifierProvider.notifier);
      final fetchedPlans = await cableTvNotifier.fetchCablePlans(providerName);

      if (mounted) {
        setState(() {
          plans = fetchedPlans;
          isLoadingPlans = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoadingPlans = false);

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: e.toString().replaceAll('Exception: ', ''),
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    }
  }

  void _showProviderSelection() async {
    final result = await showModalBottomSheet<CableProvider>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildProviderSheet(),
    );

    if (result != null) {
      setState(() {
        selectedProvider = result;
        selectedPlan = null;
        verifiedCustomer = null;
      });

      // Fetch plans for selected provider
      _fetchPlans(result.name);
    }
  }

  Widget _buildProviderSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder:
          (context, scrollController) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.body(
                        "Select Cable TV Provider",
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(Icons.close, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(),
                Expanded(
                  child:
                      isLoadingProviders
                          ? Center(child: CircularProgressIndicator())
                          : providers.isEmpty
                          ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                AppText.body(
                                  "No providers available",
                                  fontSize: 16.sp,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                          )
                          : ListView.separated(
                            controller: scrollController,
                            padding: EdgeInsets.all(20),
                            itemCount: providers.length,
                            separatorBuilder:
                                (context, index) => SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final provider = providers[index];
                              final isSelected =
                                  selectedProvider?.id == provider.id;

                              return GestureDetector(
                                onTap: () => Navigator.pop(context, provider),
                                child: Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected
                                            ? secondary.withOpacity(0.1)
                                            : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color:
                                          isSelected
                                              ? secondary
                                              : Colors.grey.shade300,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: secondary.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.tv,
                                          color: secondary,
                                          size: 24,
                                        ),
                                      ),
                                      SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            AppText.body(
                                              provider.name,
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        provider.status == 'On'
                                                            ? Colors.green
                                                                .withOpacity(
                                                                  0.1,
                                                                )
                                                            : Colors.red
                                                                .withOpacity(
                                                                  0.1,
                                                                ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                  child: AppText.body(
                                                    provider.status,
                                                    fontSize: 11.sp,
                                                    color:
                                                        provider.status == 'On'
                                                            ? Colors.green
                                                            : Colors.red,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                if (provider.discount !=
                                                    null) ...[
                                                  SizedBox(width: 8),
                                                  AppText.body(
                                                    provider.discount!,
                                                    fontSize: 11.sp,
                                                    color: Colors.orange,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isSelected)
                                        Icon(
                                          Icons.check_circle,
                                          color: secondary,
                                          size: 24,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                ),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
              ],
            ),
          ),
    );
  }

  Future<void> _verifyCardNumber() async {
    if (selectedProvider == null || cardNumberController.text.trim().isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please select a provider and enter card number.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    setState(() {
      isVerifying = true;
      verifiedCustomer = null;
    });

    try {
      final cableTvNotifier = ref.read(cableTvNotifierProvider.notifier);
      final verification = await cableTvNotifier.verifyIucNumber(
        selectedProvider!.name,
        cardNumberController.text.trim(),
      );

      if (mounted) {
        setState(() {
          verifiedCustomer = verification;
          isVerifying = false;
        });

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Verified ✓',
                message: "Card verified for ${verification.customer}",
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );
      }
    } catch (e) {
      if (mounted) {
        setState(() => isVerifying = false);

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Verification Failed',
                message: e.toString().replaceAll('Exception: ', ''),
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    }
  }

  void _selectPlan(CablePlan plan) {
    setState(() => selectedPlan = plan);
  }

  bool _isFormValid() {
    return selectedProvider != null &&
        selectedPlan != null &&
        verifiedCustomer != null &&
        cardNumberController.text.trim().isNotEmpty;
  }

  void _handleContinue() async {
    if (!_isFormValid()) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please complete all fields and verify card number.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    if (isProcessing) return;

    setState(() => isProcessing = true);

    try {
      final cableTvNotifier = ref.read(cableTvNotifierProvider.notifier);

      final subscriptionResult = await cableTvNotifier.processSubscription(
        provider: selectedProvider!.name,
        plan: selectedPlan!.planId,
        cardNumber: cardNumberController.text.trim(),
        service: "cable",
      );

      if (mounted) {
        setState(() => isProcessing = false);

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Success! ✅',
                message:
                    subscriptionResult['message'] ?? "Subscription successful!",
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );

        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text(
                      "Subscription Successful",
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subscriptionResult['message'] ??
                          "Subscription successful!",
                    ),
                    if (subscriptionResult.containsKey('data')) ...[
                      SizedBox(height: 12),
                      Text(
                        "Details:",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 8),
                      Text(subscriptionResult['data'].toString()),
                    ],
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        cardNumberController.clear();
                        selectedProvider = null;
                        selectedPlan = null;
                        verifiedCustomer = null;
                        plans = [];
                      });
                    },
                    child: const Text("OK"),
                  ),
                ],
              ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => isProcessing = false);

        String errorMessage = e.toString().replaceAll('Exception: ', '');

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: errorMessage,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Cable TV"),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),

                  // Card Number Input (First)
                  AppText.body(
                    "Card/IUC Number",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField2(
                          controller: cardNumberController,
                          keyboardType: TextInputType.number,
                          hint: "Enter Card/IUC number",
                          formatter: [FilteringTextInputFormatter.digitsOnly],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  // Service Provider Selection
                  AppText.body(
                    "Service Provider",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  SizedBox(height: 8.h),
                  GestureDetector(
                    onTap: _showProviderSelection,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color:
                              selectedProvider != null
                                  ? secondary.withOpacity(.5)
                                  : black,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppText.body(
                              selectedProvider?.name ??
                                  "Select Cable TV Provider",
                              fontSize: 14.sp,
                              color:
                                  selectedProvider != null
                                      ? black
                                      : Colors.grey[600]!,
                            ),
                          ),
                          Icon(Icons.arrow_drop_down, color: black),
                        ],
                      ),
                    ),
                  ),

                  // Verify Button
                  if (selectedProvider != null &&
                      cardNumberController.text.trim().isNotEmpty) ...[
                    SizedBox(height: 16.h),
                    AppButton.primary(
                      title:
                          isVerifying ? "Verifying..." : "Verify Card Number",
                      onTap: isVerifying ? null : _verifyCardNumber,
                    ),
                  ],

                  // Verified Customer Info
                  if (verifiedCustomer != null) ...[
                    SizedBox(height: 20.h),
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.3),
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
                                size: 20,
                              ),
                              SizedBox(width: 8.w),
                              AppText.body(
                                "Verified Customer",
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          _buildInfoRow(
                            "Customer Name",
                            verifiedCustomer!.customer,
                          ),
                          _buildInfoRow(
                            "Card Number",
                            verifiedCustomer!.cardNumber,
                          ),
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: 20.h),

                  // Package Selection Section
                  if (selectedProvider != null) ...[
                    AppText.body(
                      "Select Package",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    SizedBox(height: 12.h),

                    if (isLoadingPlans)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.w),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (plans.isEmpty)
                      Container(
                        padding: EdgeInsets.all(24.w),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.tv,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            SizedBox(height: 12.h),
                            AppText.body(
                              "No packages available for this provider",
                              fontSize: 14.sp,
                              color: Colors.grey.shade600,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: plans.length,
                        separatorBuilder:
                            (context, index) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final plan = plans[index];
                          final isSelected = selectedPlan?.id == plan.id;

                          return GestureDetector(
                            onTap: () => _selectPlan(plan),
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 200),
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? secondary.withOpacity(.1)
                                        : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? secondary
                                          : Colors.grey.shade300,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppText.body(
                                          plan.name,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected ? secondary : black,
                                        ),
                                        SizedBox(height: 4.h),
                                        AppText.body(
                                          plan.cable,
                                          fontSize: 12.sp,
                                          color: Colors.grey.shade600,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      AppText.amount(
                                        plan.priceText,
                                        color: isSelected ? secondary : black,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16.sp,
                                      ),
                                      if (isSelected)
                                        Icon(
                                          Icons.check_circle,
                                          color: secondary,
                                          size: 20,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],

                  // Subscription Summary
                  if (selectedProvider != null || selectedPlan != null) ...[
                    SizedBox(height: 20.h),
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: secondary.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.body(
                            "Subscription Summary",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                          SizedBox(height: 8.h),
                          if (selectedProvider != null)
                            _buildSummaryRow(
                              Icons.tv,
                              "Provider",
                              selectedProvider!.name,
                            ),
                          if (selectedPlan != null)
                            _buildSummaryRow(
                              Icons.live_tv,
                              "Package",
                              selectedPlan!.name,
                            ),
                          if (verifiedCustomer != null)
                            _buildSummaryRow(
                              Icons.person,
                              "Customer",
                              verifiedCustomer!.customer,
                            ),
                          if (cardNumberController.text.isNotEmpty)
                            _buildSummaryRow(
                              Icons.credit_card,
                              "Card Number",
                              cardNumberController.text,
                            ),
                          if (selectedPlan != null) ...[
                            Divider(height: 20.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppText.body(
                                  "Total Amount",
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                                AppText.amount(
                                  selectedPlan!.priceText,
                                  color: secondary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18.sp,
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: 40.h),

                  // Continue Button
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: AppButton.primary(
                      title: isProcessing ? "Processing..." : "Continue",
                      onTap: isProcessing ? null : _handleContinue,
                    ),
                  ),

                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              "$label:",
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Icon(icon, color: secondary, size: 16),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              "$label: $value",
              style: TextStyle(fontSize: 14.sp),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}
