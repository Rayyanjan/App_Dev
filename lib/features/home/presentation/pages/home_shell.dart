import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import 'profile_page.dart';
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
            const ProfilePage(),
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

