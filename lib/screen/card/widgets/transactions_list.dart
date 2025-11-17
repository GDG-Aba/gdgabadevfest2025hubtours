import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_data.dart';
import 'package:maxplug/utils/text.dart';

class TransactionsList extends StatelessWidget {
  final List<Transaction> transactions;

  const TransactionsList({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 10, left: 15, right: 15),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText.body(
                'Card Transactions',
                color: Colors.black,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
              // Row(
              //   children: [
              //     Text(
              //       'Sort by',
              //       style: TextStyle(color: Colors.grey[600], fontSize: 14.sp),
              //     ),
              //     SizedBox(width: 4.w),
              //     Icon(
              //       Icons.keyboard_arrow_down,
              //       color: Colors.green,
              //       size: 20,
              //     ),
              //   ],
              // ),
            ],
          ),

          SizedBox(height: 10.h),

          // Transaction List
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 0.w),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final transaction = transactions[index];

                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                transaction.status == '1'
                                    ? Icons.error_outline_outlined
                                    : Icons.check_circle_outline_outlined,
                                color:
                                    transaction.status == '1'
                                        ? Colors.red
                                        : Colors.green,
                              ),
                              SizedBox(width: 5),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      // width: 200,
                                      child: AppText.body(
                                        transaction.servicename,
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(
                                      // width: 150,
                                      child: AppText.body(
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        transaction.servicedesc,
                                        color: textgrey,
                                        fontSize: 10.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              AppText.body(
                                "₦${transaction.amount}",
                                fontSize: 12.sp,
                              ),
                              SizedBox(
                                width: 70,
                                child: AppText.body(
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  transaction.transref,
                                  color: textgrey,
                                  fontSize: 8.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 90.h),
        ],
      ),
    );
  }
}
