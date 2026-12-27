import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../venues/domain/entities/venue.dart';
import '../../../venues/domain/entities/venue_unit.dart';
import '../../domain/entities/time_slot.dart';
import '../booking_format.dart';

/// Pops with the (possibly empty) notes text when the user confirms,
/// or with null when the sheet is dismissed.
class ConfirmBookingSheet extends StatefulWidget {
  final Venue venue;
  final VenueUnit unit;
  final String sportName;
  final DateTime date;
  final TimeSlot slot;

  const ConfirmBookingSheet({
    super.key,
    required this.venue,
    required this.unit,
    required this.sportName,
    required this.date,
    required this.slot,
  });

  @override
  State<ConfirmBookingSheet> createState() => _ConfirmBookingSheetState();
}

class _ConfirmBookingSheetState extends State<ConfirmBookingSheet> {
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = widget.unit.pricePerHour * widget.unit.slotMinutes / 60;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Confirm booking', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            _SummaryRow(label: 'Venue', value: widget.venue.name),
            _SummaryRow(label: 'Court', value: widget.unit.name),
            _SummaryRow(label: 'Sport', value: widget.sportName),
            _SummaryRow(
              label: 'Date',
              value: DateFormat('EEE, d MMM yyyy').format(widget.date),
            ),
            _SummaryRow(
              label: 'Time',
              value: '${formatMinutes(widget.slot.startMinutes)} - '
                  '${formatMinutes(widget.slot.endMinutes)}',
            ),
            _SummaryRow(
              label: 'Price',
              value: 'Rs ${NumberFormat('#,##0').format(price)}',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _notes,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_notes.text.trim()),
              child: const Text('Confirm booking'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}