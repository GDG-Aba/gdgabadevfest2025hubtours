import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

class BuyAirtimeScreen extends StatefulWidget {
  const BuyAirtimeScreen({super.key});

  @override
  State<BuyAirtimeScreen> createState() => _BuyAirtimeScreenState();
}

class _BuyAirtimeScreenState extends State<BuyAirtimeScreen> {
  int selectedNetwork = 0;
  String? selectedDataType;
  int? selectedPlanIndex;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  final List<String> networks = [mtnLogo, airtelLogo, gloLogo, etisalatLogo];

  final List<Map<String, dynamic>> dataPlans = [
    {"price": "₦100", "amount": 100},
    {"price": "₦200", "amount": 200},
    {"price": "₦350", "amount": 350},
    {"price": "₦700", "amount": 700},
    {"price": "₦1050", "amount": 1050},
    {"price": "₦1750", "amount": 1750},
  ];

  void _selectDataPlan(int index) {
    setState(() {
      selectedPlanIndex = index;
      // Auto-fill amount when plan is selected
      amountController.text = dataPlans[index]["amount"].toString();
    });
  }

  // ignore: unused_element
  bool _isFormValid() {
    return selectedDataType != null &&
        phoneController.text.trim().isNotEmpty &&
        selectedPlanIndex != null &&
        amountController.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Airtime"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10.h),
              AppText.body(
                "Select Network",
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(networks.length, (index) {
                  final bool isSelected = selectedNetwork == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedNetwork = index);
                    },
                    child: Container(
                      height: 72.h,
                      width: 72.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              networks[index],
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              bottom: -2.h,
                              right: -3.w,
                              child: SvgPicture.asset(chcekIcon),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ),

              SizedBox(height: 20.h),
              AppText.body(
                "Mobile Number",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                hint: "Enter mobile number",
              ),
              SizedBox(height: 20.h),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: dataPlans.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) {
                  final bool isSelected = selectedPlanIndex == index;
                  return GestureDetector(
                    onTap: () => _selectDataPlan(index),
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? secondaryLight.withOpacity(.1)
                                : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              isSelected
                                  ? secondary.withOpacity(0.5)
                                  : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppText.amount(
                              dataPlans[index]["price"],

                              color: isSelected ? primary : black,
                              fontWeight:
                                  isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              /// Amount
              AppText.body(
                "Amount",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),

              const SizedBox(height: 8),
              AppTextField2(
                controller: amountController,
                keyboardType: TextInputType.number,
                hint: "Enter amount",
                prefix: AppText.body("₦ "),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: "Continue",
                  onTap: () async {
                    String? pin = await PinKeypad.show(
                      context,
                      title: 'Secure Access',
                      subtitle: 'Please enter your 4-digit PIN to continue',
                      accentColor: primary,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
