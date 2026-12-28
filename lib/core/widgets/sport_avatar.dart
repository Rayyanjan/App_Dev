import 'package:flutter/material.dart';
import '../utils/sport_style.dart';

/// Round sport icon in the sport's colour, used on list cards.
class SportAvatar extends StatelessWidget {
  final String sportId;
  final String? iconName;

  const SportAvatar({super.key, required this.sportId, this.iconName});

  @override
  Widget build(BuildContext context) {
    final color = sportColor(sportId);
    return CircleAvatar(
      backgroundColor: color.withValues(alpha: 0.14),
      child: Icon(sportIcon(iconName), color: color),
    );
  }
}