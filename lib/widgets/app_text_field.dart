import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class AppTextField1 extends StatefulWidget {
  final String? text;
  final String? hint;
  final TextStyle? hintStyle;
  final TextStyle? textFormStyle;
  final String? labelText;
  final String? Function(String? value)? validator;
  final TextInputType keyboardType;
  final bool isPassword;
  final List<TextInputFormatter> formatter;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final int? maxLines;
  final int? minLines;
  final Color? fillColor;
  final Color? focusColor;
  final Color? hintColor;
  final Color? borderColor;
  final Function(String)? onSubmitted;
  final int? maxLength;
  final double? height;
  final double? width;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? prefix;
  final EdgeInsets? padding;
  final TextCapitalization textCapitalization;
  final EdgeInsets? contentPadding;
  final bool enabled;
  final bool validCode;
  final bool readOnly;
  final FocusNode? focusNode;
  final Function()? onTap;
  final bool isUnderlined;
  final String? suffixText;
  final TextStyle? suffixTextStyle;

  const AppTextField1({
    super.key,
    this.hint,
    this.hintStyle,
    this.textFormStyle,
    this.text,
    this.labelText,
    this.height,
    this.width,
    this.prefixIcon,
    this.suffixIcon,
    this.padding,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.enabled = true,
    this.validCode = false,
    this.minLines,
    this.prefix,
    this.hintColor,
    this.borderColor,
    this.contentPadding,
    this.isPassword = false,
    this.formatter = const [],
    this.onChanged,
    this.onSubmitted,
    this.fillColor,
    this.maxLength,
    this.focusColor,
    this.readOnly = false,
    this.onTap,
    this.focusNode,
    this.isUnderlined = false,
    this.suffixText,
    this.suffixTextStyle,
  });

  @override
  State<AppTextField1> createState() => _AppTextField1State();
}

class _AppTextField1State extends State<AppTextField1> {
  late bool obscure;
  bool hasContent = false;

  @override
  void initState() {
    obscure = widget.isPassword;
    hasContent = widget.controller.text.isNotEmpty;

    // Listen to controller changes to update border color
    widget.controller.addListener(_updateBorderState);
    super.initState();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateBorderState);
    super.dispose();
  }

  void _updateBorderState() {
    final newHasContent = widget.controller.text.isNotEmpty;
    if (hasContent != newHasContent) {
      setState(() {
        hasContent = newHasContent;
      });
    }
  }

  toggleVisibility() {
    setState(() {
      obscure = !obscure;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Use the custom height if provided, otherwise default to 64.h
    double fieldHeight = widget.height ?? 64.h;

    return SizedBox(
      height: fieldHeight,
      width: widget.width,
      child: TextFormField(
        focusNode: widget.focusNode,
        readOnly: widget.readOnly,
        cursorColor: primary,
        textCapitalization: widget.textCapitalization,
        maxLength: widget.maxLength,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        style:
            widget.textFormStyle ??
            GoogleFonts.inter(
              color: black,
              fontSize: widget.isUnderlined ? 22.sp : 16.sp,
              fontWeight:
                  widget.isUnderlined ? FontWeight.w500 : FontWeight.normal,
            ),
        controller: widget.controller,
        inputFormatters: widget.formatter,
        onFieldSubmitted: widget.onSubmitted,
        validator: widget.validator,
        keyboardType: widget.keyboardType,
        obscureText: obscure,
        enabled: widget.enabled,
        decoration: InputDecoration(
          fillColor: widget.fillColor,
          focusColor: widget.focusColor,
          errorStyle: TextStyle(color: red, fontSize: 14.sp),
          labelText: widget.labelText,
          suffixIconConstraints: BoxConstraints(maxHeight: 40.h),
          prefixIconConstraints: BoxConstraints(maxHeight: 40.h),
          prefix: widget.prefix,
          prefixIcon: widget.prefixIcon,
          suffixIcon:
              widget.isPassword
                  ? IconButton(
                    icon: Icon(
                      obscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: toggleVisibility,
                    color: secondary,
                    iconSize: 20,
                  )
                  : widget.suffixText != null && widget.suffixIcon == null
                  ? Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: Center(
                      child: Text(
                        widget.suffixText!,
                        style: widget.suffixTextStyle,
                      ),
                    ),
                  )
                  : widget.suffixIcon,
          contentPadding:
              widget.contentPadding ??
              EdgeInsets.symmetric(
                vertical: widget.isUnderlined ? 8.h : (fieldHeight - 32.h) / 2,
                horizontal: widget.suffixText != null ? 8.w : 16.w,
              ),
          hintText: widget.hint,
          hintStyle:
              widget.hintStyle ??
              GoogleFonts.inter(
                color: black.withOpacity(.3),
                fontSize: widget.isUnderlined ? 22.sp : 12.sp,
                fontWeight: FontWeight.w500,
              ),
          filled: true,

          enabledBorder:
              widget.isUnderlined
                  ? UnderlineInputBorder(
                    borderSide: BorderSide(
                      width: 2,
                      color:
                          hasContent ? secondary.withOpacity(0.5) : lightGrey,
                    ),
                  )
                  : OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(15.r)),
                    borderSide: BorderSide(
                      width: 2,
                      color:
                          hasContent ? secondary.withOpacity(0.5) : lightGrey,
                    ),
                  ),
          border: OutlineInputBorder(borderSide: BorderSide.none),
          focusedBorder:
              widget.isUnderlined
                  ? UnderlineInputBorder(
                    borderSide: BorderSide(width: 2, color: secondary),
                  )
                  : OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(15.r)),
                    borderSide: BorderSide(width: 2, color: secondary),
                  ),
          errorBorder:
              widget.isUnderlined
                  ? UnderlineInputBorder(
                    borderSide: BorderSide(width: 0.5, color: red),
                  )
                  : OutlineInputBorder(
                    borderSide: BorderSide(width: 0.5, color: red),
                  ),
        ),
        onChanged: widget.onChanged,
        onTap: widget.onTap,
      ),
    );
  }
}

// Second app Textfield

class AppTextField2 extends StatefulWidget {
  final String? text;
  final String? hint;
  final TextStyle? hintStyle;
  final TextStyle? textFormStyle;
  final String? labelText;
  final String? Function(String? value)? validator;
  final TextInputType keyboardType;
  final bool isPassword;
  final List<TextInputFormatter> formatter;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final int? maxLines;
  final int? minLines;
  final Color? fillColor;
  final Color? focusColor;
  final Color? hintColor;
  final Color? borderColor;
  final Function(String)? onSubmitted;
  final int? maxLength;
  final double? height;
  final double? width;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? prefix;
  final EdgeInsets? padding;
  final TextCapitalization textCapitalization;
  final EdgeInsets? contentPadding;
  final bool enabled;
  final bool validCode;
  final bool readOnly;
  final FocusNode? focusNode;
  final Function()? onTap;
  final bool isUnderlined;
  final String? suffixText;
  final TextStyle? suffixTextStyle;

  const AppTextField2({
    super.key,
    this.hint,
    this.hintStyle,
    this.textFormStyle,
    this.text,
    this.labelText,
    this.height,
    this.width,
    this.prefixIcon,
    this.suffixIcon,
    this.padding,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.enabled = true,
    this.validCode = false,
    this.minLines,
    this.prefix,
    this.hintColor,
    this.borderColor,
    this.contentPadding,
    this.isPassword = false,
    this.formatter = const [],
    this.onChanged,
    this.onSubmitted,
    this.fillColor,
    this.maxLength,
    this.focusColor,
    this.readOnly = false,
    this.onTap,
    this.focusNode,
    this.isUnderlined = false,
    this.suffixText,
    this.suffixTextStyle,
  });

  @override
  State<AppTextField2> createState() => _AppTextField2State();
}

class _AppTextField2State extends State<AppTextField2> {
  late bool obscure;
  bool hasContent = false;

  @override
  void initState() {
    obscure = widget.isPassword;
    hasContent = widget.controller.text.isNotEmpty;

    // Listen to controller changes to update border color
    widget.controller.addListener(_updateBorderState);
    super.initState();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateBorderState);
    super.dispose();
  }

  void _updateBorderState() {
    final newHasContent = widget.controller.text.isNotEmpty;
    if (hasContent != newHasContent) {
      setState(() {
        hasContent = newHasContent;
      });
    }
  }

  toggleVisibility() {
    setState(() {
      obscure = !obscure;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Calculate height based on maxLines
    double? calculatedHeight;
    if (widget.height == null &&
        widget.maxLines != null &&
        widget.maxLines! > 1) {
      // Base height for one line is approximately 56.h
      // Each additional line adds about 20.h
      calculatedHeight = 56.h + ((widget.maxLines! - 1) * 20.h);
    }

    return SizedBox(
      width: widget.width,
      height: widget.height ?? calculatedHeight,
      child: TextFormField(
        focusNode: widget.focusNode,
        readOnly: widget.readOnly,
        cursorColor: primary,
        textCapitalization: widget.textCapitalization,
        maxLength: widget.maxLength,
        maxLines: widget.maxLines,
        minLines:
            widget.minLines ??
            (widget.maxLines != null && widget.maxLines! > 1
                ? widget.maxLines
                : 1),
        style:
            widget.textFormStyle ??
            GoogleFonts.inter(
              color: black,
              fontSize: widget.isUnderlined ? 22.sp : 16.sp,
              fontWeight:
                  widget.isUnderlined ? FontWeight.w500 : FontWeight.normal,
            ),
        controller: widget.controller,
        inputFormatters: widget.formatter,
        onFieldSubmitted: widget.onSubmitted,
        validator: widget.validator,
        keyboardType: widget.keyboardType,
        obscureText: obscure,
        enabled: widget.enabled,
        decoration: InputDecoration(
          counterStyle: TextStyle(color: secondary),
          fillColor: widget.fillColor,
          focusColor: widget.focusColor,
          errorStyle: TextStyle(color: red, fontSize: 14.sp),
          labelText: widget.labelText,
          suffixIconConstraints: BoxConstraints(maxHeight: 40.h),
          prefixIconConstraints: BoxConstraints(maxHeight: 40.h),
          prefix: widget.prefix,
          prefixIcon: widget.prefixIcon,
          suffixIcon:
              widget.isPassword
                  ? IconButton(
                    icon: Icon(
                      obscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: toggleVisibility,
                    color: secondary,
                    iconSize: 20,
                  )
                  : widget.suffixText != null && widget.suffixIcon == null
                  ? Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: Center(
                      child: Text(
                        widget.suffixText!,
                        style: widget.suffixTextStyle,
                      ),
                    ),
                  )
                  : widget.suffixIcon,
          contentPadding:
              widget.contentPadding ??
              EdgeInsets.symmetric(
                vertical: widget.isUnderlined ? 8.h : 16.h,
                horizontal: widget.suffixText != null ? 8.w : 16.w,
              ),
          hintText: widget.hint,
          hintStyle:
              widget.hintStyle ??
              GoogleFonts.inter(
                color: black.withOpacity(.3),
                fontSize: widget.isUnderlined ? 22.sp : 12.sp,
                fontWeight: FontWeight.w500,
              ),
          filled: true,
          alignLabelWithHint: (widget.maxLines ?? 1) > 1,

          enabledBorder:
              widget.isUnderlined
                  ? UnderlineInputBorder(
                    borderSide: BorderSide(
                      width: .5,
                      color: hasContent ? secondary.withOpacity(0.5) : black,
                    ),
                  )
                  : OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10.r)),
                    borderSide: BorderSide(
                      width: 1,
                      color: hasContent ? secondary.withOpacity(0.5) : black,
                    ),
                  ),
          border: OutlineInputBorder(borderSide: BorderSide.none),
          focusedBorder:
              widget.isUnderlined
                  ? UnderlineInputBorder(
                    borderSide: BorderSide(width: .2, color: secondary),
                  )
                  : OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10.r)),
                    borderSide: BorderSide(width: 2, color: secondary),
                  ),
          errorBorder:
              widget.isUnderlined
                  ? UnderlineInputBorder(
                    borderSide: BorderSide(width: 0.5, color: red),
                  )
                  : OutlineInputBorder(
                    borderSide: BorderSide(width: 0.5, color: red),
                  ),
        ),
        onChanged: widget.onChanged,
        onTap: widget.onTap,
      ),
    );
  }
}

class PinCodeField extends StatefulWidget {
  const PinCodeField({
    super.key,
    this.height,
    this.width,
    required this.otpController,
    required this.length,
    this.onSubmitted,
    this.onCompleted,
    this.textInputAction,
    this.enabled = true,
    this.isCompleted = false,
    this.isError = false,
    this.autoDismissKeyboard,
  });
  final double? width;
  final double? height;
  final int length;
  final Function(String)? onSubmitted;
  final Function(String)? onCompleted;
  final TextInputAction? textInputAction;
  final bool enabled;
  final bool? autoDismissKeyboard;
  final bool isCompleted;
  final bool isError;
  final TextEditingController otpController;

  @override
  State<PinCodeField> createState() => _PinCodeFieldState();
}

class _PinCodeFieldState extends State<PinCodeField> {
  String? text;
  int currentIndex = -1;

  @override
  void initState() {
    super.initState();
    widget.otpController.addListener(_updateState);
  }

  @override
  void dispose() {
    widget.otpController.removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    setState(() {
      text = widget.otpController.text;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PinCodeTextField(
      backgroundColor: white,
      autoDismissKeyboard: widget.autoDismissKeyboard ?? true,
      onSubmitted: widget.onSubmitted,
      textInputAction: widget.textInputAction ?? TextInputAction.done,
      keyboardType: TextInputType.number,
      cursorColor: primary,
      textStyle: GoogleFonts.inter(
        fontWeight: FontWeight.w600,
        color: black,
        fontSize: 18.sp,
      ),
      controller: widget.otpController,
      hintStyle: TextStyle(
        fontWeight: FontWeight.w400,
        color: Colors.grey.shade400,
        fontSize: 18.sp,
      ),
      appContext: context,
      length: widget.length,
      autoDisposeControllers: false,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp("[0-9]"))],
      onTap: () {
        setState(() {
          currentIndex = widget.otpController.text.length;
        });
      },
      onChanged: (value) {
        setState(() {
          text = value;
          currentIndex = value.length < widget.length ? value.length : -1;
        });
      },
      enabled: widget.enabled,
      onCompleted: widget.onCompleted,
      pinTheme: PinTheme(
        shape: PinCodeFieldShape.box,
        borderRadius: BorderRadius.all(Radius.circular(15.r)),
        fieldOuterPadding: EdgeInsets.symmetric(horizontal: 6.w),
        fieldWidth: 65.w,
        fieldHeight: 65.h,
        borderWidth: 2,
        inactiveColor: lightGrey,
        activeColor: secondary,
        selectedColor: secondary,
        errorBorderColor: red,
        inactiveFillColor: lightGrey,
        activeFillColor: lightGrey,
        selectedFillColor: lightGrey,
        disabledColor: Colors.grey.shade300,
      ),
      enableActiveFill: true,
      beforeTextPaste: (text) {
        return true;
      },
      animationType: AnimationType.fade,
      animationDuration: const Duration(milliseconds: 150),
    );
  }
}
