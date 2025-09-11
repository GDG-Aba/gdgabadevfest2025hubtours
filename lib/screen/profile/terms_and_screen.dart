import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Terms and Condition"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Introduction
            _buildSectionHeader('1. Introduction'),
            SizedBox(height: 12.h),
            _buildSubsection(
              '1.1',
              'These Terms constitute a legally binding agreement between you ("User", "Borrower", "You") and MaxPlug Technologies Ltd., operators of the loan service app ("We", "Us", "Our").',
            ),
            SizedBox(height: 8.h),
            _buildSubsection(
              '1.2',
              'By creating an account, applying for, or receiving a loan from MaxPlug, you acknowledge that you have read, understood, and agreed to comply with these Terms.',
            ),
            SizedBox(height: 8.h),
            _buildSubsection(
              '1.3',
              'If you do not agree with these Terms, you must not use the app or its services.',
            ),
            SizedBox(height: 24.h),

            // Section 2: Eligibility
            _buildSectionHeader('2. Eligibility'),
            SizedBox(height: 12.h),
            _buildSubsection(
              '2.1',
              'To be eligible for a loan on MaxPlug, you must:',
            ),
            SizedBox(height: 8.h),
            _buildBulletPoint('Be at least 18 years old.'),
            _buildBulletPoint('Be a citizen or legal resident of [Country].'),
            _buildBulletPoint(
              'Have a valid bank account and government-issued identification.',
            ),
            _buildBulletPoint(
              'Provide accurate personal, financial, and employment information.',
            ),
            SizedBox(height: 8.h),
            _buildSubsection(
              '2.2',
              'MaxPlug reserves the right to reject, suspend, or terminate any application or account if eligibility requirements are not met.',
            ),
            SizedBox(height: 24.h),

            // Section 3: Loan Application and Approval
            _buildSectionHeader('3. Loan Application and Approval'),
            SizedBox(height: 12.h),
            _buildSubsection(
              '3.1',
              'Loan applications must be submitted via the MaxPlug app with required details.',
            ),
            SizedBox(height: 8.h),
            _buildSubsection('3.2', 'Approval of loans is subject to:'),
            SizedBox(height: 8.h),
            _buildBulletPoint('Creditworthiness evaluation.'),
            _buildBulletPoint('Verification of submitted information.'),
            _buildBulletPoint('Internal lending policies.'),
            SizedBox(height: 8.h),
            _buildSubsection(
              '3.3',
              'MaxPlug is not obligated to approve every application. Loan approval is at our sole discretion.',
            ),
            SizedBox(height: 24.h),

            // Section 4: Loan Amounts, Interest, and Fees
            _buildSectionHeader('4. Loan Amounts, Interest, and Fees'),
            SizedBox(height: 12.h),
            _buildSubsection(
              '4.1',
              'Loan amounts, repayment periods, interest rates, and applicable fees will be disclosed to you before disbursement.',
            ),
            SizedBox(height: 8.h),
            _buildSubsection('4.2', 'Interest may be charged as:'),
            SizedBox(height: 8.h),
            _buildBulletPoint('A fixed rate, or'),
            _buildBulletPoint(
              'A reducing balance rate, depending on loan type.',
            ),
            SizedBox(height: 8.h),
            _buildSubsection(
              '4.3',
              'Additional fees (such as processing fees, late payment fees, or transaction charges) will also be communicated clearly before loan acceptance.',
            ),
            SizedBox(height: 8.h),
            _buildSubsection(
              '4.4',
              'By accepting a loan, you agree to pay the principal, interest, and fees as agreed.',
            ),
            SizedBox(height: 24.h),

            // Section 5: Repayment Terms
            _buildSectionHeader('5. Repayment Terms'),
            SizedBox(height: 12.h),
            _buildSubsection(
              '5.1',
              'Loan repayment must be made on or before the agreed due date.',
            ),
            SizedBox(height: 8.h),
            _buildSubsection(
              '5.2',
              'Repayments may be deducted automatically from your bank account, debit card, or mobile wallet.',
            ),
            SizedBox(height: 8.h),
            _buildSubsection(
              '5.3',
              'Late repayments will attract penalties, which may include late fees, higher interest charges, or suspension of access to future loans.',
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
    );
  }

  Widget _buildSubsection(String number, String content) {
    return RichText(
      text: TextSpan(
        style: TextStyle(fontSize: 14.sp, color: Colors.black, height: 1.5),
        children: [
          TextSpan(
            text: '$number ',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          TextSpan(text: content),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String content) {
    return Padding(
      padding: EdgeInsets.only(left: 20.w, bottom: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4.w,
            height: 4.w,
            margin: EdgeInsets.only(top: 8.h, right: 8.w),
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.black,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
