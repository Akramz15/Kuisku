import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class ScoreHelper {
  ScoreHelper._();

  static int calculateScore(int correctAnswers, int totalQuestions) {
    if (totalQuestions <= 0) return 0;
    return ((correctAnswers / totalQuestions) * 100).round().clamp(0, 100);
  }

  static double calculateAccuracy(int correctAnswers, int totalQuestions) {
    if (totalQuestions <= 0) return 0;
    return (correctAnswers / totalQuestions).clamp(0.0, 1.0);
  }

  static String getGradeLabel(int score) {
    if (score >= 90) return 'Sempurna';
    if (score >= 75) return 'Sangat Baik';
    if (score >= 60) return 'Baik';
    if (score >= 40) return 'Cukup';
    return 'Perlu Latihan';
  }

  static Color getScoreColor(int score, Brightness brightness) {
    if (score >= 75) return AppColors.success(brightness);
    if (score >= 55) return AppColors.primary(brightness);
    if (score >= 40) return AppColors.warning(brightness);
    return AppColors.error(brightness);
  }

  static String difficultyLabel(String? difficulty) {
    switch (difficulty?.toLowerCase()) {
      case 'easy':
        return 'Mudah';
      case 'medium':
        return 'Sedang';
      case 'hard':
        return 'Sulit';
      default:
        return 'Semua';
    }
  }

  static Color difficultyColor(String? difficulty, Brightness brightness) {
    switch (difficulty?.toLowerCase()) {
      case 'easy':
        return AppColors.success(brightness);
      case 'medium':
        return AppColors.warning(brightness);
      case 'hard':
        return AppColors.error(brightness);
      default:
        return AppColors.primary(brightness);
    }
  }
}
