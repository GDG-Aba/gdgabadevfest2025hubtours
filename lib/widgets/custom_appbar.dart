import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/back_button.dart';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppbar({
    super.key,
    this.title,
    this.trailing,
    this.hasBackButton = true,
  });

  final String? title;
  final Widget? trailing;
  final bool hasBackButton;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: title != null ? AppText.body(title!, fontSize: 17.sp) : SizedBox(),
      leading: hasBackButton ? CustomBackButton() : SizedBox.shrink(),
      backgroundColor: scaffoldBackgroundColor,
      scrolledUnderElevation: 0,
      foregroundColor: Colors.black,
      elevation: 0,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: trailing ?? SizedBox.shrink(),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
