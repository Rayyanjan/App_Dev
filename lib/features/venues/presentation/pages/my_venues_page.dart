import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/state_views.dart';
import '../bloc/my_venues_cubit.dart';

class MyVenuesPage extends StatelessWidget {
  final String ownerId;
  const MyVenuesPage({super.key, required this.ownerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My venues')),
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
                  child: SwitchListTile(
                    title: Text(venue.name),
                    subtitle: Text(
                      '${venue.area} • ${venue.isActive ? 'Active' : 'Inactive'}',
                    ),
                    value: venue.isActive,
                    onChanged: (value) =>
                        context.read<MyVenuesCubit>().toggle(venue, value),
                  ),
                );
              },
            ),
        },
      ),
    );
  }
}