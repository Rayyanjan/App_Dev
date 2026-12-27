import 'package:flutter/material.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/booking.dart';
import '../../domain/usecases/cancel_venue_booking.dart';
import '../../domain/usecases/watch_venue_bookings.dart';
import '../booking_format.dart';

class VenueBookingsPage extends StatefulWidget {
  final String venueId;
  final String ownerId;
  const VenueBookingsPage(
      {super.key, required this.venueId, required this.ownerId});

  @override
  State<VenueBookingsPage> createState() => _VenueBookingsPageState();
}

class _VenueBookingsPageState extends State<VenueBookingsPage> {
  late final _stream = sl<WatchVenueBookings>()(widget.venueId);

  Future<void> _cancel(Booking booking) async {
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
    final result = await sl<CancelVenueBooking>()(
      booking: booking,
      venueOwnerId: widget.ownerId,
      userId: widget.ownerId,
    );
    result.fold(
      (f) => messenger.showSnackBar(SnackBar(content: Text(f.message))),
      (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upcoming bookings')),
      body: StreamBuilder(
        stream: _stream,
        builder: (context, snapshot) {
          final result = snapshot.data;
          if (result == null) return const LoadingView();
          return result.fold(
            (failure) => ErrorView(message: failure.message),
            (all) {
              final now = DateTime.now();
              final list = all
                  .where((b) => b.isConfirmed && b.startsAt.isAfter(now))
                  .toList()
                ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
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
                        subtitle: Text('${b.unitName} • Rs ${b.price.round()}'),
                        trailing: IconButton(
                          tooltip: 'Cancel booking',
                          icon: const Icon(Icons.event_busy_rounded),
                          onPressed: () => _cancel(b),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}