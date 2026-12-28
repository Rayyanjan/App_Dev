import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../sports/domain/entities/sport.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_unit.dart';
import '../bloc/units_cubit.dart';

import '../../../bookings/presentation/pages/venue_bookings_page.dart';

import '../../../../core/utils/text_format.dart';

class UnitsPage extends StatelessWidget {
  final Venue venue;
  final List<Sport> sports;
  const UnitsPage({super.key, required this.venue, required this.sports});

  void _openForm(BuildContext context, [VenueUnit? unit]) {
    final cubit = context.read<UnitsCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _UnitForm(
        cubit: cubit,
        venue: venue,
        sports: sports.where((s) => venue.sportIds.contains(s.id)).toList(),
        unit: unit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
            appBar: AppBar(
        title: Text('${venue.name} courts'),
        actions: [
          IconButton(
            tooltip: 'Bookings',
            icon: const Icon(Icons.event_note_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VenueBookingsPage(
                    venueId: venue.id, ownerId: venue.ownerId),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add court'),
      ),
      body: BlocBuilder<UnitsCubit, UnitsState>(
        builder: (context, state) {
          if (state.loading) return const LoadingView();
          if (state.error != null) {
            return ErrorView(
              message: state.error!,
              onRetry: () => context.read<UnitsCubit>().load(venue.id),
            );
          }
          if (state.units.isEmpty) {
            return const EmptyView(
              icon: Icons.grid_view_rounded,
              title: 'Add your first court',
              message: 'Players can only book venues that have a court.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final unit in state.units)
                Card(
                  child: ListTile(
                    onTap: () => _openForm(context, unit),
                    title: Text(unit.name),
                                        subtitle: Text(
                      '${formatRs(unit.pricePerHour)} per hour • '
                      '${unit.slotMinutes} min',
                    ),
                    trailing: Switch(
                      value: unit.isActive,
                      onChanged: (on) async {
                        final messenger = ScaffoldMessenger.of(context);
                        final error =
                            await context.read<UnitsCubit>().toggle(unit, on);
                        if (error != null) {
                          messenger.showSnackBar(
                              SnackBar(content: Text(error)));
                        }
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _UnitForm extends StatefulWidget {
  final UnitsCubit cubit;
  final Venue venue;
  final List<Sport> sports;
  final VenueUnit? unit;
  const _UnitForm({
    required this.cubit,
    required this.venue,
    required this.sports,
    this.unit,
  });

  @override
  State<_UnitForm> createState() => _UnitFormState();
}

class _UnitFormState extends State<_UnitForm> {
  late final _name = TextEditingController(text: widget.unit?.name);
  late final _price = TextEditingController(
      text: widget.unit?.pricePerHour.round().toString());
  late final _selected = <String>{...?widget.unit?.sportIds};
  late int _minutes = widget.unit?.slotMinutes ?? 60;
  late String _surface = widget.unit?.surface ?? '';
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final unit = VenueUnit(
      id: widget.unit?.id ?? '',
      venueId: widget.venue.id,
      name: _name.text.trim(),
      sportIds: _selected.toList(),
      surface: _surface,
      pricePerHour: double.tryParse(_price.text.trim()) ?? 0,
      slotMinutes: _minutes,
      isActive: widget.unit?.isActive ?? true,
    );
    final error =
        await widget.cubit.save(unit, widget.venue, widget.venue.ownerId);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _error = error;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final surfaces = <String>{
      '',
      _surface,
      for (final s in widget.sports) ...s.surfaces,
    };

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          16, 24, 16, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Court name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Price per hour (Rs)'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final s in widget.sports)
                FilterChip(
                  label: Text(s.name),
                  selected: _selected.contains(s.id),
                  onSelected: (on) => setState(
                      () => on ? _selected.add(s.id) : _selected.remove(s.id)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _minutes,
            decoration: const InputDecoration(labelText: 'Slot length'),
            items: [
              for (final m in <int>{30, 60, 90, 120, _minutes})
                DropdownMenuItem(value: m, child: Text('$m minutes')),
            ],
            onChanged: (m) => _minutes = m ?? _minutes,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _surface,
            decoration: const InputDecoration(labelText: 'Surface'),
            items: [
              for (final s in surfaces)
                DropdownMenuItem(
                    value: s, child: Text(s.isEmpty ? 'Not specified' : s)),
            ],
            onChanged: (s) => _surface = s ?? '',
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving...' : 'Save court'),
          ),
        ],
      ),
    );
  }
}