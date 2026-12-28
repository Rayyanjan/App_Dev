import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../venues/domain/entities/venue.dart';
import '../../../venues/domain/entities/venue_unit.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/usecases/book_slot.dart';
import '../bloc/booking_cubit.dart';
import '../bloc/booking_state.dart';
import '../bloc/slots_cubit.dart';
import '../bloc/slots_state.dart';
import '../booking_format.dart';
import '../pages/booking_success_page.dart';
import 'confirm_booking_sheet.dart';

/// Date strip + live slot grid + booking flow for one unit.
/// The parent gives it a key built from the unit and sport, so selecting
/// another court creates a fresh section with fresh cubits.
class BookingSection extends StatefulWidget {
  final Venue venue;
  final VenueUnit unit;
  final String sportId;

  const BookingSection({
    super.key,
    required this.venue,
    required this.unit,
    required this.sportId,
  });

  @override
  State<BookingSection> createState() => _BookingSectionState();
}

class _BookingSectionState extends State<BookingSection> {
  static const _daysAhead = 14;

  late final SlotsCubit _slots;
  late final BookingCubit _booking;
  late final String _userId;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>().state;
    _userId = auth is Authenticated ? auth.user.id : '';
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day);
    _slots = sl<SlotsCubit>();
    _booking = sl<BookingCubit>();
    _loadSlots();
  }

  @override
  void dispose() {
    _slots.close();
    _booking.close();
    super.dispose();
  }

  void _loadSlots() => _slots.watch(
        venue: widget.venue,
        unit: widget.unit,
        date: _date,
        userId: _userId,
      );

  void _selectDate(DateTime d) {
    if (d == _date) return;
    setState(() => _date = d);
    _loadSlots();
  }

  Future<void> _confirm(TimeSlot slot) async {
    final notes = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ConfirmBookingSheet(
        venue: widget.venue,
        unit: widget.unit,
        sportName: titleCase(widget.sportId),
        date: _date,
        slot: slot,
      ),
    );
    if (notes == null || !mounted) return;

    _booking.book(BookSlotParams(
      venue: widget.venue,
      unit: widget.unit,
      sportId: widget.sportId,
      date: _date,
      startMinutes: slot.startMinutes,
      userId: _userId,
      notes: notes.isEmpty ? null : notes,
    ));
  }

  void _onBookingState(BuildContext context, BookingState state) {
    if (state is BookingSuccess) {
      _booking.reset();
      Navigator.of(context).push(BookingSuccessPage.route(state.booking));
    } else if (state is BookingFailure) {
      _booking.reset();
      // For a taken slot the live grid has already turned grey by itself.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

    Widget _slotArea(SlotsState state) {
    return switch (state) {
      SlotsLoading() => const SizedBox(height: 120, child: LoadingView()),
      SlotsError(:final message) =>
        ErrorView(message: message, onRetry: _loadSlots),
      SlotsLoaded(:final slots) => _slotGrid(slots),
    };
  }

  Widget _slotGrid(List<TimeSlot> all) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nowMinutes = now.hour * 60 + now.minute;
    // Hide anything that has already started, booked or not.
    final slots = all
        .where((s) =>
            s.status != SlotStatus.past &&
            !(_date == today && s.startMinutes <= nowMinutes))
        .toList();

    return slots.isEmpty
        ? Text(
            'No more slots on this day.',
            style: Theme.of(context).textTheme.bodyMedium,
          )
        : GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 2.2,
            ),
            itemCount: slots.length,
            itemBuilder: (_, i) => _SlotTile(
              slot: slots[i],
              onTap: slots[i].isBookable ? () => _confirm(slots[i]) : null,
            ),
          );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    return BlocListener<BookingCubit, BookingState>(
      bloc: _booking,
      listener: _onBookingState,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pick a time', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _daysAhead,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, i) {
                final d = DateTime(now.year, now.month, now.day + i);
                return _DateTile(
                  date: d,
                  selected: d == _date,
                  onTap: () => _selectDate(d),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const _Legend(),
          const SizedBox(height: AppSpacing.sm),
          BlocBuilder<BookingCubit, BookingState>(
            bloc: _booking,
            builder: (context, booking) {
              final busy = booking is BookingInProgress;
              return Column(
                children: [
                  if (busy) const LinearProgressIndicator(),
                  AbsorbPointer(
                    absorbing: busy,
                    child: BlocBuilder<SlotsCubit, SlotsState>(
                      bloc: _slots,
                      builder: (context, state) => _slotArea(state),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  const _DateTile({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = selected ? Colors.white : AppColors.textPrimary;

    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        side: BorderSide(
          color: selected ? Colors.transparent : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                DateFormat('EEE').format(date),
                style: theme.textTheme.labelSmall?.copyWith(color: fg),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${date.day}',
                style: theme.textTheme.titleMedium?.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  final TimeSlot slot;
  final VoidCallback? onTap;

  const _SlotTile({required this.slot, this.onTap});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color border) = switch (slot.status) {
      SlotStatus.available => (
          AppColors.slotAvailable.withValues(alpha: 0.12),
          AppColors.textPrimary,
          AppColors.slotAvailable,
        ),
      SlotStatus.booked => (
          AppColors.slotBooked.withValues(alpha: 0.25),
          AppColors.textSecondary,
          Colors.transparent,
        ),
      SlotStatus.mine => (
          AppColors.slotMine,
          Colors.white,
          AppColors.slotMine,
        ),
      SlotStatus.past => (
          AppColors.border.withValues(alpha: 0.5),
          AppColors.textSecondary.withValues(alpha: 0.6),
          Colors.transparent,
        ),
    };

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (slot.status == SlotStatus.mine) ...[
                Icon(Icons.check_rounded, size: 14, color: fg),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                formatMinutes(slot.startMinutes),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                      decoration: slot.status == SlotStatus.booked
                          ? TextDecoration.lineThrough
                          : null,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        _LegendDot(color: AppColors.slotAvailable, label: 'Available'),
        _LegendDot(color: AppColors.slotBooked, label: 'Booked'),
        _LegendDot(color: AppColors.slotMine, label: 'Yours'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}