import 'package:flutter/material.dart';

abstract class AppColors {
  static const Color primary = Color(0xFF87CEFA); // Light blue from image
  static const Color divider = Color(0xFFEEEEEE);
  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Colors.black54;
  static const Color cardBorder = Color(0xFFE0E0E0);
  static const Color buttonBackground = Color(0xFF87CEFA);
}

abstract class AppTextStyles {
  static const TextStyle appBarTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle recentBooksTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle bookTitle = TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
  );

  static const TextStyle statsLabel = TextStyle(
    fontSize: 14,
    color: AppColors.textSecondary,
  );

  static const TextStyle statsValue = TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle studyButton = TextStyle(
    fontSize: 18,
    color: Colors.white,
    fontWeight: FontWeight.w500,
  );
}

class AppDimensions {
  static const double pagePadding = 16.0;
  static const double cardSpacing = 8.0;
  static const double bookCardHeight = 180.0;
  static const double statsSpacing = 12.0;
}
