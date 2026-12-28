import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../sports/domain/entities/sport.dart';
import '../../../sports/presentation/bloc/sports_cubit.dart';
import '../../domain/entities/team_entities.dart';
import '../bloc/teams_cubit.dart';

import '../../../../core/di/injection.dart';
import '../bloc/applications_cubit.dart';
import 'applications_page.dart';

import '../../../../core/utils/areas.dart';
import '../../../../core/utils/text_format.dart';

import '../../../../core/widgets/sport_avatar.dart';

void _snack(ScaffoldMessengerState messenger, String? error, String success) =>
    messenger.showSnackBar(SnackBar(content: Text(error ?? success)));

class TeamsPage extends StatelessWidget {
  final String userId;
  final String userName;
  const TeamsPage({super.key, required this.userId, required this.userName});

  Future<void> _newTeam(BuildContext context) async {
    final cubit = context.read<TeamsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final List<Sport> sports = context.read<SportsCubit>().state;
    final formKey = GlobalKey<FormState>();
    var name = '', area = '', sportId = '';

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('New team'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Team name'),
                  onChanged: (v) => name = v,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter a team name'
                      : null,
                ),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Area'),
                  items: [
                    for (final a in karachiAreas)
                      DropdownMenuItem(value: a, child: Text(a)),
                  ],
                  onChanged: (v) => area = v ?? '',
                  validator: (v) => v == null ? 'Pick an area' : null,
                ),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Sport'),
                  items: [
                    for (final s in sports)
                      DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (v) => sportId = v ?? '',
                  validator: (v) => v == null ? 'Pick a sport' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(dialog, true);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final error = await cubit.addTeam(Team(
      id: '',
      name: titleCase(name),
      sportId: sportId,
      area: area.trim(),
      captainId: userId,
      memberIds: [userId],
    ));
    _snack(messenger, error, 'Team created');
  }

  Future<void> _newListing(BuildContext context, Team team) async {
    final cubit = context.read<TeamsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final List<Sport> sports = context.read<SportsCubit>().state;
    final roles = [
      for (final s in sports)
        if (s.id == team.sportId) ...s.roles,
    ];
    final formKey = GlobalKey<FormState>();
    var role = '';
    var spots = 1;

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('${team.name} is looking for'),
        content: Form(
          key: formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Role'),
                items: [
                  for (final r in roles)
                    DropdownMenuItem(value: r, child: Text(r)),
                ],
                onChanged: (v) => role = v ?? '',
                validator: (v) => v == null ? 'Pick a role' : null,
              ),
              DropdownButtonFormField<int>(
                initialValue: spots,
                decoration: const InputDecoration(labelText: 'Open spots'),
                items: [
                  for (var i = 1; i <= 5; i++)
                    DropdownMenuItem(value: i, child: Text('$i')),
                ],
                onChanged: (v) => spots = v ?? 1,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(dialog, true);
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final error = await cubit.addListing(Listing(
      id: '',
      teamId: team.id,
      teamName: team.name,
      captainId: userId,
      sportId: team.sportId,
      role: role,
      openSpots: spots,
    ));
    _snack(messenger, error, 'Listing posted');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TeamsCubit>().state;
            final sports = context.watch<SportsCubit>().state;
    final sportNames = {for (final s in sports) s.id: s.name};
    final sportIcons = {for (final s in sports) s.id: s.iconName};
    final listings = state.listings;
    final teams = state.myTeams;
        final applied = {
      for (final a in state.myApplications) a.listingId: a.status,
    };

    Widget body(Widget Function() loaded, bool ready) {
      if (state.error != null) {
        return ErrorView(
          message: state.error!,
          onRetry: () => context.read<TeamsCubit>().load(userId),
        );
      }
      return ready ? loaded() : const LoadingView();
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Teams'),
                    actions: [
            IconButton(
              tooltip: 'Applications',
              icon: const Icon(Icons.inbox_rounded),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (_) => sl<ApplicationsCubit>()..load(userId),
                    child: ApplicationsPage(userId: userId),
                  ),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            tabs: [Tab(text: 'Looking for'), Tab(text: 'My teams')],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _newTeam(context),
          icon: const Icon(Icons.add),
          label: const Text('New team'),
        ),
        body: TabBarView(
          children: [
            body(() {
              if (listings!.isEmpty) {
                return const EmptyView(
                  icon: Icons.groups_rounded,
                  title: 'No open listings',
                  message: 'Teams looking for players appear here.',
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                                    for (final l in listings)
                    Card(
                      child: ListTile(
                        leading: SportAvatar(
                          sportId: l.sportId,
                          iconName: sportIcons[l.sportId],
                        ),
                        title: Text('${l.teamName}: ${l.role}'),
                        subtitle: Text(
                            '${sportNames[l.sportId] ?? l.sportId} • ${l.openSpots} open'),
                                                trailing: l.captainId == userId
                            ? const Text('Yours')
                            : switch (applied[l.id]) {
                                null => TextButton(
                                    onPressed: () async {
                                      final messenger =
                                          ScaffoldMessenger.of(context);
                                      final error = await context
                                          .read<TeamsCubit>()
                                          .apply(l, userId, userName);
                                      _snack(messenger, error,
                                          'Application sent');
                                    },
                                    child: const Text('Apply'),
                                  ),
                                ApplicationStatus.pending =>
                                  const Text('Applied'),
                                ApplicationStatus.accepted =>
                                  const Text('Joined'),
                                ApplicationStatus.rejected =>
                                  const Text('Declined'),
                              },
                      ),
                    ),
                ],
              );
            }, listings != null),
            body(() {
              if (teams!.isEmpty) {
                return const EmptyView(
                  icon: Icons.shield_rounded,
                  title: 'No teams yet',
                  message: 'Create a team to become its captain.',
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                                    for (final t in teams)
                    Card(
                      child: ListTile(
                        leading: SportAvatar(
                          sportId: t.sportId,
                          iconName: sportIcons[t.sportId],
                        ),
                        title: Text(t.name),
                        subtitle: Text(
                            '${sportNames[t.sportId] ?? t.sportId} • ${t.area} • ${t.memberIds.length} member(s)'),
                        trailing: TextButton(
                          onPressed: () => _newListing(context, t),
                          child: const Text('Post listing'),
                        ),
                      ),
                    ),
                ],
              );
            }, teams != null),
          ],
        ),
      ),
    );
  }
}