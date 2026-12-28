import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/booking.dart';
import '../bloc/venue_bookings_cubit.dart';
import '../booking_format.dart';
import '../../../../core/utils/text_format.dart';

class VenueBookingsPage extends StatelessWidget {
  final String venueId;
  final String ownerId;
  const VenueBookingsPage(
      {super.key, required this.venueId, required this.ownerId});

  Future<void> _cancel(BuildContext context, Booking booking) async {
    final cubit = context.read<VenueBookingsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Cancel this booking?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Keep')),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Cancel booking')),
        ],
      ),
    );
    if (yes != true) return;
    final error = await cubit.cancel(booking, ownerId);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<VenueBookingsCubit>()..load(venueId),
      child: Scaffold(
        appBar: AppBar(title: const Text('Upcoming bookings')),
        body: BlocBuilder<VenueBookingsCubit, VenueBookingsState>(
          builder: (context, state) {
            if (state.error != null) {
              return ErrorView(
                message: state.error!,
                onRetry: () =>
                    context.read<VenueBookingsCubit>().load(venueId),
              );
            }
            final list = state.bookings;
            if (list == null) return const LoadingView();
            if (list.isEmpty) {
              return const EmptyView(
                icon: Icons.event_available_rounded,
                title: 'No upcoming bookings',
                message: 'New bookings appear here as players make them.',
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final b in list)
                  Card(
                    child: ListTile(
                      title: Text(
                          '${formatDateKey(b.date)}, ${formatMinutes(b.startMinutes)}'),
                                            subtitle: Text('${b.unitName} • ${formatRs(b.price)}'),
                      trailing: IconButton(
                        tooltip: 'Cancel booking',
                        icon: const Icon(Icons.event_busy_rounded),
                        onPressed: () => _cancel(context, b),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}