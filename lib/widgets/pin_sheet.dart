import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/colors.dart' as AppButton;
import 'package:maxplug/utils/text.dart';

class PinKeypad extends StatefulWidget {
  final String? title;
  final String? subtitle;
  final Color? backgroundColor;
  final Color? keypadColor;
  final Color? textColor;
  final Color? dotColor;
  final Color? accentColor;
  final double? keypadSize;
  final bool isDismissible;

  const PinKeypad({
    super.key,
    this.title,
    this.subtitle,
    this.backgroundColor,
    this.keypadColor,
    this.textColor,
    this.dotColor,
    this.accentColor,
    this.keypadSize,
    this.isDismissible = true,
  });

  /// Show the PIN keypad as a bottom sheet and return the entered PIN
  static Future<String?> show(
    BuildContext context, {
    String? title,
    String? subtitle,
    Color? backgroundColor,
    Color? keypadColor,
    Color? textColor,
    Color? dotColor,
    Color? accentColor,
    double? keypadSize,
    bool isDismissible = true,
  }) async {
    return await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      backgroundColor: Colors.transparent,
      builder:
          (context) => PinKeypad(
            title: title,
            subtitle: subtitle,
            backgroundColor: backgroundColor,
            keypadColor: keypadColor,
            textColor: textColor,
            dotColor: dotColor,
            accentColor: accentColor,
            keypadSize: keypadSize,
            isDismissible: isDismissible,
          ),
    );
  }

  @override
  State<PinKeypad> createState() => _PinKeypadState();
}

class _PinKeypadState extends State<PinKeypad> with TickerProviderStateMixin {
  String _pin = '';
  late AnimationController _shakeController;
  late AnimationController _fadeController;
  late Animation<double> _shakeAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _shakeAnimation = Tween<double>(begin: 0.0, end: 10.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _addDigit(String digit) {
    if (_pin.length < 4) {
      HapticFeedback.lightImpact();
      setState(() {
        _pin += digit;
      });

      if (_pin.length == 4) {
        HapticFeedback.mediumImpact();
        // Small delay for visual feedback
        Future.delayed(const Duration(milliseconds: 200), () {
          Navigator.of(context).pop(_pin);
        });
      }
    }
  }

  void _removeDigit() {
    if (_pin.isNotEmpty) {
      HapticFeedback.selectionClick();
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  void _clearPin() {
    if (_pin.isNotEmpty) {
      HapticFeedback.lightImpact();
      setState(() {
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, screenHeight * (1 - _fadeAnimation.value) * 0.3),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              margin: EdgeInsets.only(bottom: keyboardHeight),
              child: DraggableScrollableSheet(
                initialChildSize: 0.58,
                minChildSize: 0.5,
                maxChildSize: 0.58,
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color:
                          widget.backgroundColor ??
                          theme.scaffoldBackgroundColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Handle bar
                        Container(
                          margin: const EdgeInsets.only(top: 12, bottom: 8),
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),

                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                            child: Column(
                              children: [
                                // Title and subtitle
                                Column(
                                  children: [
                                    AppText.body(
                                      widget.title ?? 'Enter PIN',
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: black,
                                    ),
                                    if (widget.subtitle != null) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        widget.subtitle!,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(color: Colors.grey[600]),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ],
                                ),
                                SizedBox(height: 20.h),

                                // PIN dots display with shake animation
                                AnimatedBuilder(
                                  animation: _shakeAnimation,
                                  builder: (context, child) {
                                    return Transform.translate(
                                      offset: Offset(_shakeAnimation.value, 0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: List.generate(4, (index) {
                                          final isActive = index < _pin.length;
                                          return AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                            width: 50.w,
                                            height: 50.h,
                                            decoration: BoxDecoration(
                                              color: Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color:
                                                    isActive
                                                        ? (widget.accentColor ??
                                                            theme.primaryColor)
                                                        : Colors.grey[300]!,
                                                width: 2,
                                              ),
                                            ),
                                            padding: EdgeInsets.only(top: 6.h),
                                            child: Center(
                                              child:
                                                  isActive
                                                      ? AppText.body(
                                                        "*",
                                                        fontSize: 25.sp,
                                                        color: primary,
                                                      )
                                                      : SizedBox(),
                                            ),
                                          );
                                        }),
                                      ),
                                    );
                                  },
                                ),

                                const Spacer(),

                                // Number keypad
                                _buildKeypad(context),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildKeypad(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Row 1: 1, 2, 3
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKeypadButton(context, '1'),
            _buildKeypadButton(context, '2'),
            _buildKeypadButton(context, '3'),
          ],
        ),
        const SizedBox(height: 16),

        // Row 2: 4, 5, 6
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKeypadButton(context, '4'),
            _buildKeypadButton(context, '5'),
            _buildKeypadButton(context, '6'),
          ],
        ),
        const SizedBox(height: 16),

        // Row 3: 7, 8, 9
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKeypadButton(context, '7'),
            _buildKeypadButton(context, '8'),
            _buildKeypadButton(context, '9'),
          ],
        ),
        const SizedBox(height: 16),

        // Row 4: backspace, 0, clear
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKeypadButton(
              context,
              Icons.backspace_outlined,
              isSpecial: true,
              onTap: _removeDigit,
            ),
            _buildKeypadButton(context, '0'),
            _buildKeypadButton(
              context,
              Icons.copyright_outlined,
              isSpecial: true,
              onTap: _clearPin,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKeypadButton(
    BuildContext context,
    dynamic content, {
    bool isSpecial = false,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap ?? (isSpecial ? null : () => _addDigit(content.toString())),
      borderRadius: BorderRadius.circular(16),
      splashColor: (widget.accentColor ?? theme.primaryColor).withOpacity(0.1),
      highlightColor: (widget.accentColor ?? theme.primaryColor).withOpacity(
        0.05,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 90.w,
        height: 50.h,
        decoration: BoxDecoration(
          color: widget.keypadColor ?? white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!, width: 1),
          boxShadow: [
            BoxShadow(
              color: black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child:
              content is IconData
                  ? Icon(content, size: 24, color: widget.textColor ?? primary)
                  : Text(
                    content.toString(),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: widget.textColor ?? primary,
                    ),
                  ),
        ),
      ),
    );
  }
}
