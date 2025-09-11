import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';

class AppButton extends StatelessWidget {
  final void Function()? onTap;
  final Color? color;
  final String? icon;
  final Color? iconColor;
  final Color? textColor;
  final String title;
  final Color? loadingIndicatorColor;
  final bool disable;
  final BorderSide? borderSide;
  final bool isLoading;
  final Color? loaderColor;
  final String loadingText;

  const AppButton({
    super.key,
    required this.title,
    this.onTap,
    this.color,
    this.icon,
    this.iconColor,
    this.textColor,
    this.loadingIndicatorColor,
    this.disable = false,
    this.borderSide,
    this.isLoading = false,
    this.loaderColor,
    this.loadingText = "Loading, please wait...",
  });

  const AppButton.black({
    super.key,
    required this.title,
    this.onTap,
    this.icon,
    this.iconColor,
    this.loadingIndicatorColor,
    this.disable = false,
    this.isLoading = false,
    this.borderSide = const BorderSide(color: darkPurple),
  }) : color = isLoading ? primaryLight : darkPurple,

       textColor = white,
       loaderColor = darkPurple,
       loadingText = "Loading, please wait...";

  const AppButton.business({
    super.key,
    required this.title,
    this.onTap,
    this.icon,
    this.iconColor,
    this.loadingIndicatorColor,
    this.disable = false,
    this.borderSide,
    this.isLoading = false,
  }) : color = isLoading ? primaryLight : primary,
       textColor = Colors.white,
       loaderColor = secondary,
       loadingText = "Loading, please wait...";

  const AppButton.primary({
    super.key,
    required this.title,
    this.onTap,
    this.icon,
    this.iconColor,
    this.disable = false,
    this.borderSide,
    this.isLoading = false,
    this.loaderColor = primary,
    this.loadingIndicatorColor,
    this.loadingText = "Loading, please wait...",
  }) : color = isLoading ? primaryLight : secondary,
       textColor = Colors.white;

  AppButton.red({
    super.key,
    required this.title,
    this.onTap,
    this.icon,
    this.iconColor,
    this.disable = false,
    this.borderSide,
    this.isLoading = false,
    this.loadingIndicatorColor,
    this.loadingText = "Loading, please wait...",
  }) : color = isLoading ? Colors.redAccent.withOpacity(.2) : Colors.redAccent,
       textColor = Colors.white,
       loaderColor = Color(0xffFD4755);

  const AppButton.secondaryLight({
    super.key,
    required this.title,
    this.onTap,
    this.icon,
    this.iconColor,
    this.disable = false,
    this.loadingIndicatorColor,
    this.borderSide,
    this.isLoading = false,
  }) : color = isLoading ? primaryLight : primaryLight,
       textColor = disable ? white : primary,
       loaderColor = secondary,
       loadingText = "Loading, please wait...";

  const AppButton.white({
    super.key,
    required this.title,
    this.onTap,
    this.icon,
    this.iconColor,
    Color? textColor,
    this.loadingIndicatorColor,
    this.disable = false,
    this.borderSide,
    this.isLoading = false,
  }) : color = isLoading ? primaryLight : Colors.white,
       textColor = textColor ?? secondary,
       loaderColor = primary,
       loadingText = "Loading, please wait...";

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 350.w,
      height: 45.h,
      child: TextButton(
        onPressed: disable || isLoading ? null : onTap,
        style: TextButton.styleFrom(
          backgroundColor: disable ? Color(0xffC4C4C4) : color,
          iconColor: iconColor,
          side: isLoading ? BorderSide(color: primaryLight) : borderSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10.r)),
          ),
        ),
        child:
            isLoading
                ? Center(
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    padding: EdgeInsets.all(2.w),
                    child: CircularProgressIndicator(
                      strokeWidth: 5.w,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        loaderColor ?? primaryLight,
                      ),
                    ),
                  ),
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon != null
                        ? SvgPicture.asset(icon!, height: 15)
                        : const SizedBox.shrink(),
                    icon != null
                        ? const SizedBox(width: 20)
                        : const SizedBox.shrink(),
                    AppText.body(
                      title,
                      color: textColor,
                      centered: true,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ],
                ),
      ),
    );
  }
}
