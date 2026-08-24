import 'package:flutter/material.dart';
import '../color/colors.dart';

class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.title,
    required this.onPress,
    this.loading = false,
    this.pinkButton = false,
    this.transparentButton = false,
    this.radius = 14,
    this.height = 44,
    this.width,
    this.icon,
    this.disabled = false,
  });

  final String title;
  final VoidCallback? onPress;

  final bool loading;
  final bool pinkButton;
  final bool transparentButton;
  final bool disabled;

  final double radius;
  final double height;
  final double? width;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = disabled || loading;

    final Color backgroundColor = transparentButton
        ? Colors.transparent
        : pinkButton
            ? AppColors.pink
            : AppColors.buttonColor;

    final Color textColor =
        transparentButton ? AppColors.pink : AppColors.whileColor;

    return InkWell(
      borderRadius: BorderRadius.circular(radius),
      onTap: isDisabled ? null : onPress,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isDisabled ? 0.6 : 1,
        child: Container(
          height: height,
          width: width ?? double.infinity,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(radius),
            border:
                transparentButton ? Border.all(color: AppColors.pink) : null,
          ),
          alignment: Alignment.center,
          child: loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18, color: textColor),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: "Inter",
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
