import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/venue.dart';

Color sportColor(String id) => switch (id) {
      'futsal' => AppColors.futsal,
      'padel' => AppColors.padel,
      'pickleball' => AppColors.pickleball,
      'cricket' => AppColors.cricket,
      _ => AppColors.primary,
    };

class VenueCard extends StatelessWidget {
  final Venue venue;
  final Map<String, String> sportNames;

  /// Optional, so the card can still be built without navigation
  /// (for example in a golden test).
  final VoidCallback? onTap;

  const VenueCard({
    super.key,
    required this.venue,
    required this.sportNames,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final price = NumberFormat('#,##0').format(venue.minPricePerHour);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 72,
              width: double.infinity,
              child: CustomPaint(painter: _PitchPainter()),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(venue.name, style: text.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(venue.area, style: text.bodyMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final id in venue.sportIds)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: sportColor(id).withValues(alpha: 0.14),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: Text(
                            sportNames[id] ?? id,
                            style: text.labelSmall
                                ?.copyWith(color: AppColors.textPrimary),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                                   Text(
                    venue.minPricePerHour > 0
                        ? 'From Rs $price per hour'
                        : 'No courts yet',
                    style: text.titleMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pitch markings in place of a photo (photo upload comes in M4).
class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.primary);
    final line = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final field = (Offset.zero & size).deflate(AppSpacing.sm);
    canvas.drawRect(field, line);
    canvas.drawLine(field.topCenter, field.bottomCenter, line);
    canvas.drawCircle(field.center, field.height / 4, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}