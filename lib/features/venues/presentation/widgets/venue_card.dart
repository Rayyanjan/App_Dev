import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/sport_style.dart';
import '../../domain/entities/venue.dart';

class VenueCard extends StatelessWidget {
  final Venue venue;
  final Map<String, String> sportNames;

  /// Sport id to `iconName`. Missing entries get a generic icon.
  final Map<String, String> sportIcons;

  /// Optional, so the card can still be built without navigation
  /// (for example in a golden test).
  final VoidCallback? onTap;

  const VenueCard({
    super.key,
    required this.venue,
    required this.sportNames,
    this.sportIcons = const {},
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final price = NumberFormat('#,##0').format(venue.minPricePerHour);
    final mainSport = venue.sportIds.isEmpty ? '' : venue.sportIds.first;
    final mainColor = sportColor(mainSport);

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
              child: CustomPaint(
                painter: _PitchPainter(mainColor),
                child: Center(
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white,
                    child: Icon(
                      sportIcon(sportIcons[mainSport]),
                      color: mainColor,
                    ),
                  ),
                ),
              ),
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
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                sportIcon(sportIcons[id]),
                                size: 14,
                                color: sportColor(id),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                sportNames[id] ?? id,
                                style: text.labelSmall
                                    ?.copyWith(color: context.textPrimary),
                              ),
                            ],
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

/// Pitch markings in the venue's main sport colour, in place of a photo.
class _PitchPainter extends CustomPainter {
  final Color color;
  const _PitchPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final field = (Offset.zero & size).deflate(AppSpacing.sm);
    canvas.drawRect(field, line);
    canvas.drawLine(field.topCenter, field.bottomCenter, line);
  }

  @override
  bool shouldRepaint(covariant _PitchPainter oldDelegate) =>
      oldDelegate.color != color;
}