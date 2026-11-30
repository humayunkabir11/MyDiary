import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_drivly/core/config/color/app_colors.dart';

import '../../../config/theme/style.dart';

class CustomButton extends StatelessWidget {
  final bool isEnabled;
  final bool isLoading;
  final VoidCallback onPressed;
  final double? height;
  final double? width;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final String text;
  final double borderRadius;
  const CustomButton({
    super.key,
    this.isEnabled = true,
    this.isLoading = false,
    required this.onPressed,
    this.height,
    this.width,
    this.backgroundColor,
    required this.text,
    this.borderRadius = 100,
    this.textColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDisabled = isLoading || !isEnabled;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius.r),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius.r),
          border: borderColor == null
              ? null
              : Border.all(
                  color: isDisabled
                      ? theme.disabledColor.withValues(alpha: 0.4)
                      : (borderColor ?? Colors.transparent),
                  width: 1,
                ),
          color: isDisabled
              ? theme.disabledColor.withValues(alpha: 0.4)
              : backgroundColor,
          gradient: (!isDisabled && backgroundColor == null)
              ? const LinearGradient(
                  colors: [Color(0xFF1120FF), Color(0xFFB247FF)],
                )
              : null,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius.r),
          onTap: isDisabled ? null : onPressed,
          highlightColor: theme.highlightColor.withValues(alpha: 0.1),
          splashColor: theme.splashColor.withValues(alpha: 0.2),
          child: Container(
            width: width ?? double.infinity,
            height: height ?? 44.h,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            child: isLoading
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                      strokeCap: StrokeCap.round,
                    ),
                  )
                : Text(
                    text,
                    style: interSemiBold.copyWith(
                      fontSize: 15.sp,
                      color: isDisabled
                          ? AppColors.primarySlate300
                          : (textColor ?? Colors.white),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
