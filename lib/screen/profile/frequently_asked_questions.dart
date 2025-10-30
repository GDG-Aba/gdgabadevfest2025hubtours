import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

import '../../utils/text.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  final List<Map<String, String>> _faqItems = const [
    {
      'question': 'How long does a deposit take to reflect?',
      'answer':
          'Instant deposits usually reflect within 5 minutes. If a bank transfer is used, it may take up to 2 hours. If it exceeds this, please use the "Fix Funding Issues" option.',
    },
    {
      'question': 'Can I reverse a transaction?',
      'answer':
          'Transactions are usually instant and irreversible. If an error occurred, please submit an "Undelivered Transaction" request immediately.',
    },
    {
      'question': 'How do I block my MaxPlug card?',
      'answer':
          'You can instantly block your card via the Card Settings section in your main account profile. Alternatively, submit a "Card Related Issues" request.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: "Frequently Asked Questions"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Column(
          children:
              _faqItems
                  .map((faq) => _buildFAQTile(faq['question']!, faq['answer']!))
                  .toList(),
        ),
      ),
    );
  }

  Widget _buildFAQTile(String question, String answer) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
        title: AppText.body(
          question,
          fontWeight: FontWeight.w600,
          fontSize: 15.sp,
        ),
        collapsedIconColor: Colors.grey,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            child: AppText.body(
              answer,
              color: Colors.black.withOpacity(0.7),
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }
}
