import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/state_views.dart';
import '../bloc/my_venues_cubit.dart';

import '../../../../core/di/injection.dart';
import '../../../sports/presentation/bloc/sports_cubit.dart';
import '../../domain/entities/venue.dart';
import '../bloc/venue_form_cubit.dart';
import 'venue_form_page.dart';

import '../bloc/units_cubit.dart';
import 'units_page.dart';


class MyVenuesPage extends StatelessWidget {
  final String ownerId;
  const MyVenuesPage({super.key, required this.ownerId});

    void _openForm(BuildContext context, [Venue? venue]) {
    final sports = context.read<SportsCubit>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: sports),
            BlocProvider(create: (_) => sl<VenueFormCubit>()),
          ],
          child: VenueFormPage(ownerId: ownerId, venue: venue),
        ),
      ),
    );
  }

    void _openUnits(BuildContext context, Venue venue) {
    final sports = context.read<SportsCubit>().state;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => sl<UnitsCubit>()..load(venue.id),
          child: UnitsPage(venue: venue, sports: sports),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My venues')),
            floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add venue'),
      ),
      body: BlocConsumer<MyVenuesCubit, MyVenuesState>(
        listener: (context, state) {
          if (state is MyVenuesLoaded && state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.actionError!)),
            );
          }
        },
        builder: (context, state) => switch (state) {
          MyVenuesLoading() => const LoadingView(),
          MyVenuesError(:final message) => ErrorView(
              message: message,
              onRetry: () => context.read<MyVenuesCubit>().load(ownerId),
            ),
          MyVenuesLoaded(:final venues) when venues.isEmpty => const EmptyView(
              icon: Icons.stadium_rounded,
              title: 'No venues yet',
              message: 'Your venues will appear here.',
            ),
          MyVenuesLoaded(:final venues) => ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: venues.length,
              itemBuilder: (context, i) {
                final venue = venues[i];
                return Card(
                                    child: ListTile(
                    onTap: () => _openForm(context, venue),
                    title: Text(venue.name),
                    subtitle: Text(
                      '${venue.area} • ${venue.isActive ? 'Active' : 'Inactive'}',
                    ),
                                        trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Courts',
                          icon: const Icon(Icons.grid_view_rounded),
                          onPressed: () => _openUnits(context, venue),
                        ),
                        Switch(
                          value: venue.isActive,
                          onChanged: (value) => context
                              .read<MyVenuesCubit>()
                              .toggle(venue, value),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        },
      ),
    );
  }
}