import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../sports/domain/entities/sport.dart';
import '../../../sports/presentation/bloc/sports_cubit.dart';
import '../../domain/entities/venue.dart';
import '../bloc/venue_form_cubit.dart';

import '../../../../core/utils/areas.dart';
import '../../../../core/utils/text_format.dart';

class VenueFormPage extends StatefulWidget {
  final String ownerId;
  final Venue? venue;
  const VenueFormPage({super.key, required this.ownerId, this.venue});

  @override
  State<VenueFormPage> createState() => _VenueFormPageState();
}

class _VenueFormPageState extends State<VenueFormPage> {
  static const _allFeatures = ['floodlights', 'parking', 'changing_rooms'];

  late final _name = TextEditingController(text: widget.venue?.name);
    late String? _area = widget.venue?.area;
  late final _address = TextEditingController(text: widget.venue?.address);
  late final _description =
      TextEditingController(text: widget.venue?.description);
  late final _sports = <String>{...?widget.venue?.sportIds};
  late final _features = <String>{...?widget.venue?.features};
  late int _open = widget.venue?.openHour ?? 8;
  late int _close = widget.venue?.closeHour ?? 23;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    final old = widget.venue;
    final venue = Venue(
      id: old?.id ?? '',
      ownerId: widget.ownerId,
      name: titleCase(_name.text),
      area: _area ?? '',
      address: _address.text.trim(),
      description: _description.text.trim(),
      sportIds: _sports.toList(),
      features: _features.toList(),
      photoUrl: old?.photoUrl,
      openHour: _open,
      closeHour: _close,
      isActive: old?.isActive ?? true,
      ratingAvg: old?.ratingAvg ?? 0,
      minPricePerHour: old?.minPricePerHour ?? 0,
    );
    context.read<VenueFormCubit>().save(venue, widget.ownerId);
  }

  Widget _field(TextEditingController controller, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: label),
        ),
      );

  Widget _chips(Map<String, String> options, Set<String> selected) => Wrap(
        spacing: 8,
        children: [
          for (final option in options.entries)
            FilterChip(
              label: Text(option.value),
              selected: selected.contains(option.key),
              onSelected: (on) => setState(() => on
                  ? selected.add(option.key)
                  : selected.remove(option.key)),
            ),
        ],
      );

  Widget _hour(String label, int value, int from, ValueChanged<int> onPick) =>
      Expanded(
        child: DropdownButtonFormField<int>(
          initialValue: value,
          decoration: InputDecoration(labelText: label),
          items: [
            for (var h = from; h < from + 24; h++)
              DropdownMenuItem(value: h, child: Text('$h:00')),
          ],
          onChanged: (h) => onPick(h ?? value),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final List<Sport> sports = context.watch<SportsCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.venue == null ? 'Add venue' : 'Edit venue'),
      ),
      body: BlocConsumer<VenueFormCubit, VenueFormState>(
        listener: (context, state) {
          if (state.saved) Navigator.of(context).pop();
          if (state.error != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.error!)));
          }
        },
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_name, 'Venue name'),
                        Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: DropdownButtonFormField<String>(
                initialValue: _area,
                decoration: const InputDecoration(labelText: 'Area'),
                items: [
                  // Keeps an older, hand-typed area selectable.
                  for (final a in {...karachiAreas, ?widget.venue?.area})
                    DropdownMenuItem(value: a, child: Text(a)),
                ],
                onChanged: (v) => _area = v,
              ),
            ),
            _field(_address, 'Address'),
            _field(_description, 'Description'),
            const Text('Sports'),
            _chips({for (final s in sports) s.id: s.name}, _sports),
            const SizedBox(height: 16),
            const Text('Features'),
                        _chips(
              {
                for (final f in _allFeatures)
                  f: '${f[0].toUpperCase()}${f.substring(1).replaceAll('_', ' ')}',
              },
              _features,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _hour('Opens', _open, 0, (h) => _open = h),
                const SizedBox(width: 16),
                _hour('Closes', _close, 1, (h) => _close = h),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: state.saving ? null : _save,
              child: Text(state.saving ? 'Saving...' : 'Save venue'),
            ),
          ],
        ),
      ),
    );
  }
}