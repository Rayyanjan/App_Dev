import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

Color sportColor(String id) => switch (id) {
      'futsal' => AppColors.futsal,
      'padel' => AppColors.padel,
      'pickleball' => AppColors.pickleball,
      'cricket' => AppColors.cricket,
      'Badminton' => AppColors.badminton,
      _ => AppColors.primary,
    };

/// Maps the `iconName` stored on a Firestore `sports/` document to an icon.
IconData sportIcon(String? iconName) => switch (iconName) {
      'sports_soccer' => Icons.sports_soccer_rounded,
      'sports_tennis' => Icons.sports_tennis_rounded,
      'sports_cricket' => Icons.sports_cricket_rounded,
      _ => Icons.sports_rounded,
    };