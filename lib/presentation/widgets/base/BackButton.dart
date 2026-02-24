
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:liyana_mart/core/theme/app_theme.dart';

class CustomBackButton extends StatelessWidget {
  final bool isDark;
  const CustomBackButton({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: Get.back,
      child: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          color: isDark ? AppColors.navyCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isDark ? AppColors.navyBorder : AppColors.lightBorder),
        ),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: isDark ? AppColors.white : AppColors.lightText,
        ),
      ),
    );
  }
}