import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/booking.dart';
import '../bloc/my_bookings_cubit.dart';
import '../bloc/my_bookings_state.dart';
import '../booking_format.dart';

class MyBookingsPage extends StatelessWidget {
  const MyBookingsPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const MyBookingsPage());

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthCubit>().state;
    final userId = auth is Authenticated ? auth.user.id : '';
    return BlocProvider(
      create: (_) => sl<MyBookingsCubit>()..watch(userId),
      child: _MyBookingsView(userId: userId),
    );
  }
}

class _MyBookingsView extends StatelessWidget {
  final String userId;
  const _MyBookingsView({required this.userId});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My bookings'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Upcoming'), Tab(text: 'Past')],
          ),
        ),
        body: BlocBuilder<MyBookingsCubit, MyBookingsState>(
          builder: (context, state) {
            return switch (state) {
              MyBookingsLoading() => const LoadingView(),
              MyBookingsError(:final message) => ErrorView(
                  message: message,
                  onRetry: () => context.read<MyBookingsCubit>().watch(userId),
                ),
              MyBookingsEmpty() => const EmptyView(
                  icon: Icons.event_busy_rounded,
                  title: 'No bookings yet',
                  message: 'Book a court and it will show up here.',
                ),
              MyBookingsLoaded(:final upcoming, :final past) => TabBarView(
                  children: [
                    _BookingList(
                      bookings: upcoming,
                      userId: userId,
                      cancellable: true,
                      emptyTitle: 'No upcoming bookings',
                      emptyMessage: 'Find a venue and book your next game.',
                    ),
                    _BookingList(
                      bookings: past,
                      userId: userId,
                      cancellable: false,
                      emptyTitle: 'No past bookings',
                      emptyMessage:
                          'Finished and cancelled bookings appear here.',
                    ),
                  ],
                ),
            };
          },
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<Booking> bookings;
  final String userId;
  final bool cancellable;
  final String emptyTitle;
  final String emptyMessage;

  const _BookingList({
    required this.bookings,
    required this.userId,
    required this.cancellable,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyView(
        icon: Icons.event_busy_rounded,
        title: emptyTitle,
        message: emptyMessage,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, i) => _BookingTile(
        booking: bookings[i],
        userId: userId,
        cancellable: cancellable,
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  final Booking booking;
  final String userId;
  final bool cancellable;

  const _BookingTile({
    required this.booking,
    required this.userId,
    required this.cancellable,
  });

  Future<void> _cancel(BuildContext context) async {
    // Captured before any await, so no BuildContext is used afterwards.
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<MyBookingsCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: Text(
          '${booking.venueName}, ${formatDateKey(booking.date)} at '
          '${formatMinutes(booking.startMinutes)}. '
          'The slot becomes available to other players.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final error = await cubit.cancel(booking, userId);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error ?? 'Booking cancelled.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = NumberFormat('#,##0').format(booking.price);
    final cancelled = booking.status == BookingStatus.cancelled;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(booking.venueName,
                      style: theme.textTheme.titleMedium),
                ),
                _StatusChip(cancelled: cancelled),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${booking.unitName}  •  ${titleCase(booking.sportId)}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(Icons.event_rounded,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    '${formatDateKey(booking.date)}  '
                    '${formatMinutes(booking.startMinutes)} - '
                    '${formatMinutes(booking.endMinutes)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('Rs $price', style: theme.textTheme.titleMedium),
            if (cancellable && !cancelled)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _cancel(context),
                  child: const Text(
                    'Cancel booking',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool cancelled;
  const _StatusChip({required this.cancelled});

  @override
  Widget build(BuildContext context) {
    final color = cancelled ? AppColors.error : AppColors.slotAvailable;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        cancelled ? 'Cancelled' : 'Confirmed',
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}