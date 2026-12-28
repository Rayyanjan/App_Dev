import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_views.dart';
import '../bloc/venue_detail_cubit.dart';
import '../bloc/venue_detail_state.dart';

import '../../../bookings/presentation/widgets/booking_section.dart';

import '../../../../core/utils/text_format.dart';

class VenueDetailPage extends StatelessWidget {
  final String venueId;
  const VenueDetailPage({super.key, required this.venueId});

  static Route<void> route(String venueId) =>
      MaterialPageRoute(builder: (_) => VenueDetailPage(venueId: venueId));

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<VenueDetailCubit>()..load(venueId),
      child: _VenueDetailView(venueId: venueId),
    );
  }
}

class _VenueDetailView extends StatelessWidget {
  final String venueId;
  const _VenueDetailView({required this.venueId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: BlocBuilder<VenueDetailCubit, VenueDetailState>(
        builder: (context, state) {
          return switch (state) {
            VenueDetailLoading() => const LoadingView(),
            VenueDetailError(:final message) => ErrorView(
                message: message,
                onRetry: () => context.read<VenueDetailCubit>().load(venueId),
              ),
            VenueDetailLoaded() => _Content(state: state),
          };
        },
      ),
    );
  }
}

String _label(String s) {
  if (s.isEmpty) return s;
  final spaced = s.replaceAll('_', ' ');
  return spaced[0].toUpperCase() + spaced.substring(1);
}

class _Content extends StatelessWidget {
  final VenueDetailLoaded state;
  const _Content({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<VenueDetailCubit>();
    final venue = state.venue;
    final unit = state.selectedUnit;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppSpacing.radius),
          ),
          child: const Center(
            child: Icon(Icons.stadium_rounded,
                size: 64, color: AppColors.accent),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(venue.name, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            const Icon(Icons.place_outlined,
                size: 16, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                venueLocation(venue.area, venue.address),
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
            const SizedBox(width: 2),
            Text(venue.ratingAvg.toStringAsFixed(1),
                style: theme.textTheme.bodyMedium),
          ],
        ),
        if (venue.description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(venue.description, style: theme.textTheme.bodyMedium),
        ],
        if (venue.features.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Facilities', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final f in venue.features) Chip(label: Text(_label(f))),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text('Sport', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final id in venue.sportIds)
              ChoiceChip(
                label: Text(_label(id)),
                selected: id == state.selectedSportId,
                onSelected: (_) => cubit.selectSport(id),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Court', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (state.visibleUnits.isEmpty)
          Text('No courts available for this sport yet.',
              style: theme.textTheme.bodyMedium)
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final u in state.visibleUnits)
                ChoiceChip(
                  label: Text(u.name),
                  selected: u.id == state.selectedUnitId,
                  onSelected: (_) => cubit.selectUnit(u.id),
                ),
            ],
          ),
        if (unit != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            '${unit.surface}  •  Rs ${unit.pricePerHour.toStringAsFixed(0)} per hour  •  ${unit.slotMinutes} min slots',
            style: theme.textTheme.bodyMedium,
          ),
        ],
                if (unit != null && state.selectedSportId != null) ...[
          const SizedBox(height: AppSpacing.lg),
          BookingSection(
            key: ValueKey(
              '${unit.id}-${unit.slotMinutes}-${state.selectedSportId}',
            ),
            venue: venue,
            unit: unit,
            sportId: state.selectedSportId!,
          ),
        ],
      ],
    );
  }
}