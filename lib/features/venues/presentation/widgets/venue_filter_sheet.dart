import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/venue_filter.dart';
import '../bloc/venues_event.dart';

import '../../../../core/utils/text_format.dart';

const _features = {
  'floodlights': 'Floodlights',
  'parking': 'Parking',
  'changing_rooms': 'Changing rooms',
};

/// Returns the chosen filters, or null if dismissed.
Future<FilterChanged?> showVenueFilterSheet(
  BuildContext context, {
  required VenueFilter current,
  required List<String> areas,
}) {
  var area = current.area;
  var maxPrice = current.maxPrice;
  final features = {...current.features};

  return showModalBottomSheet<FilterChanged>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setState) {
        Widget section(String title, List<Widget> chips) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Wrap(spacing: AppSpacing.sm, children: chips),
                const SizedBox(height: AppSpacing.md),
              ],
            );

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                section('Area', [
                  for (final a in {...areas, ?current.area})
                    ChoiceChip(
                      label: Text(a),
                      selected: area == a,
                      onSelected: (on) => setState(() => area = on ? a : null),
                    ),
                ]),
                section('Highest price per hour', [
                  for (final p in const [2000.0, 3000.0, 5000.0])
                    ChoiceChip(
                                            label: Text(formatRs(p)),
                      selected: maxPrice == p,
                      onSelected: (on) =>
                          setState(() => maxPrice = on ? p : null),
                    ),
                ]),
                section('Features', [
                  for (final f in _features.entries)
                    FilterChip(
                      label: Text(f.value),
                      selected: features.contains(f.key),
                      onSelected: (on) => setState(() =>
                          on ? features.add(f.key) : features.remove(f.key)),
                    ),
                ]),
                ElevatedButton(
                  onPressed: () => Navigator.pop(
                    sheetContext,
                    FilterChanged(
                      area: area,
                      maxPrice: maxPrice,
                      features: features,
                    ),
                  ),
                  child: const Text('Apply filters'),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.pop(sheetContext, const FilterChanged()),
                  child: const Text('Clear filters'),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}