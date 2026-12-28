import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../sports/presentation/bloc/sports_cubit.dart';
import '../bloc/venues_bloc.dart';
import '../bloc/venues_event.dart';
import '../bloc/venues_state.dart';
import '../widgets/venue_card.dart';
import 'venue_detail_page.dart';
import '../widgets/venue_filter_sheet.dart';

import '../../../bookings/presentation/pages/my_bookings_page.dart';

class VenuesPage extends StatefulWidget {
  const VenuesPage({super.key});

  @override
  State<VenuesPage> createState() => _VenuesPageState();
}

class _VenuesPageState extends State<VenuesPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearAll() {
    _search.clear();
    context.read<VenuesBloc>()
      ..add(const SearchChanged(''))
      ..add(const FilterChanged())
      ..add(const SportFilterChanged(null));
  }

  Future<void> _openFilters(VenuesState state) async {
    final bloc = context.read<VenuesBloc>();
    final areas = switch (state) {
      VenuesLoaded(:final areas) || VenuesEmpty(:final areas) => areas,
      _ => const <String>[],
    };
    final result = await showVenueFilterSheet(
      context,
      current: state.filter,
      areas: areas,
    );
    if (result != null && !bloc.isClosed) bloc.add(result);
  }

  @override
  Widget build(BuildContext context) {
    final sports = context.watch<SportsCubit>().state;
    final names = {for (final s in sports) s.id: s.name};
    final icons = {for (final s in sports) s.id: s.iconName};
    final state = context.watch<VenuesBloc>().state;
    final filter = state.filter;
    final bloc = context.read<VenuesBloc>();

    return Scaffold(
            appBar: AppBar(
        title: const Text('Venues'),
        actions: [
          IconButton(
            tooltip: 'My bookings',
            icon: const Icon(Icons.event_note_rounded),
            onPressed: () =>
                Navigator.of(context).push(MyBookingsPage.route()),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: TextField(
              controller: _search,
              onChanged: (q) => bloc.add(SearchChanged(q)),
              decoration: InputDecoration(
                hintText: 'Search by name or area',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  tooltip: 'Filters',
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: () => _openFilters(state),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: filter.sportId == null,
                  onSelected: (_) => bloc.add(const SportFilterChanged(null)),
                ),
                for (final s in sports) ...[
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: Text(s.name),
                    selected: filter.sportId == s.id,
                    onSelected: (_) => bloc.add(SportFilterChanged(s.id)),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: switch (state) {
              VenuesLoading() => const LoadingView(),
              VenuesError(:final message) => ErrorView(
                message: message,
                onRetry: () => bloc.add(const VenuesSubscribed()),
              ),
              VenuesEmpty() => Center(
                child: SingleChildScrollView(
                  child: filter.isEmpty
                      ? const EmptyView(
                          title: 'No venues yet',
                          message: 'Venues appear here once they are listed.',
                        )
                      : EmptyView(
                          title: 'No matches',
                          message: 'Try another search or fewer filters.',
                          actionLabel: 'Clear filters',
                          onAction: _clearAll,
                        ),
                ),
              ),
              VenuesLoaded(:final venues) => ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: venues.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                                itemBuilder: (_, i) => VenueCard(
                  venue: venues[i],
                  sportNames: names,
                  sportIcons: icons,
                  onTap: () => Navigator.of(
                    context,
                  ).push(VenueDetailPage.route(venues[i].id)),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}
