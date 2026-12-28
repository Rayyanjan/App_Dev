import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/seed/seed_data.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../sports/presentation/bloc/sports_cubit.dart';
import '../../../venues/presentation/bloc/venues_bloc.dart';
import '../../../venues/presentation/bloc/venues_event.dart';
import '../../../venues/presentation/pages/venues_page.dart';

import '../../../venues/presentation/bloc/my_venues_cubit.dart';
import '../../../venues/presentation/pages/my_venues_page.dart';

import '../../../teams/presentation/bloc/teams_cubit.dart';
import '../../../teams/presentation/pages/teams_page.dart';

import '../../../players/presentation/bloc/players_cubit.dart';
import '../../../players/presentation/pages/players_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final user = auth is Authenticated ? auth.user : null;
    final ownerId = user != null && user.isOwner ? user.id : null;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<VenuesBloc>()..add(const VenuesSubscribed()),
        ),
        BlocProvider(create: (_) => sl<SportsCubit>()..load()),
        if (ownerId != null)
          BlocProvider(create: (_) => sl<MyVenuesCubit>()..load(ownerId)),
        if (user != null)
          BlocProvider(create: (_) => sl<TeamsCubit>()..load(user.id)),

                  if (user != null)
          BlocProvider(create: (_) => sl<PlayersCubit>()..load(user.id)),
      ],
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            const VenuesPage(),
                        if (user != null)
              TeamsPage(userId: user.id, userName: user.name)
            else
              const LoadingView(),
                        if (user != null)
              PlayersPage(userId: user.id, userName: user.name)
            else
              const LoadingView(),
            if (ownerId != null) MyVenuesPage(ownerId: ownerId),
            const _ProfileTab(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.stadium_rounded),
              label: 'Venues',
            ),
            const NavigationDestination(
              icon: Icon(Icons.groups_rounded),
              label: 'Teams',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_search_rounded),
              label: 'Players',
            ),
            if (ownerId != null)
              const NavigationDestination(
                icon: Icon(Icons.storefront_rounded),
                label: 'My venues',
              ),
            const NavigationDestination(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final user = state is Authenticated ? state.user : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (kDebugMode)
            IconButton(
              tooltip: 'Seed demo data',
              icon: const Icon(Icons.cloud_upload_rounded),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                var message = 'Venues seeded';
                try {
                  await SeedData.seedVenues(FirebaseFirestore.instance);
                } on FirebaseException catch (e) {
                  message = 'Seeding failed: ${e.code}';
                }
                messenger.showSnackBar(SnackBar(content: Text(message)));
              },
            ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthCubit>().logOut(),
          ),
        ],
      ),
      body: Center(
        child: Text(
          user == null ? '' : '${user.name}\n${user.role.name}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
