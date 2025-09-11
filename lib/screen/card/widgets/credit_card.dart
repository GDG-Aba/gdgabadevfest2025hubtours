import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/card/widgets/geometric_painter.dart';
import 'package:maxplug/utils/text.dart';

class CreditCard extends StatelessWidget {
  final Map<String, dynamic> card;
  final bool isExpanded;

  const CreditCard({super.key, required this.card, required this.isExpanded});

  @override
  Widget build(BuildContext context) {
    if (isExpanded) {
      return _buildExpandedCard();
    } else {
      return _buildCompactCard();
    }
  }

  Widget _buildCompactCard() {
    final bool isDarkTheme = card['currency'] == 'USD';
    return Container(
      width: double.infinity,
      height: 190.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors:
              isDarkTheme
                  ? [
                    const Color(0xFF0f0f0f),
                    const Color(0xFF1a1a1a),
                    const Color(0xFF2a2a2a),
                  ]
                  : [
                    const Color(0xFF1a1a1a),
                    const Color(0xFF2d5a3d),
                    const Color(0xFF4a1a2e),
                  ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CustomPaint(
                painter: GeometricPatternPainter(isDarkTheme: isDarkTheme),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(maxplugLogo, height: 40.h),
                    Text(
                      card['currency'],
                      style: GoogleFonts.urbanist(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.body(
                      card['holderName'],
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.2,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '**** **** **** ${card["maskedNumber"].split(" ").last}',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14.sp,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),

                // Card Type
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    card['type'],
                    style: GoogleFonts.adamina(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedCard() {
    final bool isDarkTheme = card['currency'] == 'USD';

    return Container(
      width: double.infinity,
      height: 220.h,
      decoration: BoxDecoration(
        color: scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors:
                    isDarkTheme
                        ? [
                          const Color(0xFF0f0f0f),
                          const Color(0xFF1a1a1a),
                          const Color(0xFF2a2a2a),
                        ]
                        : [
                          const Color(0xFF1a1a1a),
                          const Color(0xFF2d5a3d),
                          const Color(0xFF4a1a2e),
                        ],
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CustomPaint(
                      painter: GeometricPatternPainter(
                        isDarkTheme: isDarkTheme,
                      ),
                    ),
                  ),
                ),

                // Miniature card content
                Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Logo
                          Image.asset(maxplugLogo, height: 20.h),
                          // Currency
                          Text(
                            card['currency'],
                            style: GoogleFonts.urbanist(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.body(
                            card['holderName'],
                            color: white,
                            fontSize: 8.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '**** ${card["maskedNumber"].split(" ").last}',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 8.sp,
                            ),
                          ),
                        ],
                      ),

                      // Card Type
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Text(
                          card['type'],
                          style: GoogleFonts.adamina(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 20.w),

          // Right side - Card details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Card Number',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  card['cardNumber'],
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: 16.h),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Expiry Date',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            card['expiryDate'],
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: 20.w),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CVV',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            card['cvv'],
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
