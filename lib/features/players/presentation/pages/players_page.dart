import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../sports/presentation/bloc/sports_cubit.dart';
import '../../../teams/presentation/bloc/teams_cubit.dart';
import '../../domain/entities/player_entities.dart';
import '../bloc/players_cubit.dart';

import '../../../../core/utils/areas.dart';

void _snack(ScaffoldMessengerState m, String? error, String success) =>
    m.showSnackBar(SnackBar(content: Text(error ?? success)));

class PlayersPage extends StatelessWidget {
  final String userId;
  final String userName;
  const PlayersPage({super.key, required this.userId, required this.userName});

    Future<void> _editProfile(BuildContext context) async {
    final cubit = context.read<PlayersCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final sports = context.read<SportsCubit>().state;
    final formKey = GlobalKey<FormState>();
    var sportId = '', role = '', area = '';

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setState) => AlertDialog(
          title: const Text('My player profile'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Sport'),
                    items: [
                      for (final s in sports)
                        DropdownMenuItem(value: s.id, child: Text(s.name)),
                    ],
                    onChanged: (v) => setState(() {
                      sportId = v ?? '';
                      role = '';
                    }),
                    validator: (v) => v == null ? 'Pick a sport' : null,
                  ),
                  DropdownButtonFormField<String>(
                    key: ValueKey(sportId),
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: [
                      for (final s in sports)
                        if (s.id == sportId)
                          for (final r in s.roles)
                            DropdownMenuItem(value: r, child: Text(r)),
                    ],
                    onChanged: (v) => role = v ?? '',
                    validator: (v) => v == null ? 'Pick a role' : null,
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
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialog, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final error = await cubit.save(FreeAgent(
      userId: userId,
      userName: userName,
      sportId: sportId,
      role: role,
      area: area,
    ));
    _snack(messenger, error, 'Profile saved');
  }

  Future<void> _invite(BuildContext context, FreeAgent agent) async {
    final cubit = context.read<PlayersCubit>();
    final messenger = ScaffoldMessenger.of(context);
        final invited = {for (final i in cubit.state.sent) i.id};
    final teams = (context.read<TeamsCubit>().state.myTeams ?? [])
        .where((t) =>
            t.sportId == agent.sportId &&
            !t.memberIds.contains(agent.userId) &&
            !invited.contains('${t.id}_${agent.userId}'))
        .toList();
    if (teams.isEmpty) {
      _snack(messenger, 'You have no eligible team for this sport.', '');
      return;
    }
    final team = await showDialog(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: Text('Invite ${agent.userName} to'),
        children: [
          for (final t in teams)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialog, t),
              child: Text(t.name),
            ),
        ],
      ),
    );
    if (team == null) return;
    final error = await cubit.invite(Invite(
      teamId: team.id as String,
      teamName: team.name as String,
      captainId: userId,
      userId: agent.userId,
      userName: agent.userName,
    ));
    _snack(messenger, error, 'Invite sent');
  }

  Future<void> _answer(BuildContext context, Invite i, bool accept) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context
        .read<PlayersCubit>()
        .answer(i, userId, accept: accept);
    _snack(messenger, error, accept ? 'You joined the team' : 'Invite rejected');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlayersCubit>().state;
        final myTeams = context.watch<TeamsCubit>().state.myTeams ?? [];

    Widget inviteAction(FreeAgent a) {
      final sameSport = myTeams.where((t) => t.sportId == a.sportId).toList();
      final open = sameSport.where((t) => !t.memberIds.contains(a.userId));
      if (sameSport.isNotEmpty && open.isEmpty) {
        return const Text('In your team');
      }
      final statuses = {for (final i in state.sent) i.id: i.status};
      if (open.isNotEmpty &&
          open.every((t) => statuses.containsKey('${t.id}_${a.userId}'))) {
        final waiting =
            open.any((t) => statuses['${t.id}_${a.userId}'] == 'pending');
        return Text(waiting ? 'Invited' : 'Declined');
      }
      return TextButton(
        onPressed: () => _invite(context, a),
        child: const Text('Invite'),
      );
    }
        final sportNames = {
      for (final s in context.watch<SportsCubit>().state) s.id: s.name,
    };

    Widget tab<T>(List<T>? list, String empty, Widget Function(T) tile) {
      if (state.error != null) {
        return ErrorView(
          message: state.error!,
          onRetry: () => context.read<PlayersCubit>().load(userId),
        );
      }
      if (list == null) return const LoadingView();
      if (list.isEmpty) {
        return EmptyView(
          icon: Icons.person_search_rounded,
          title: empty,
          message: 'Updates appear here live.',
        );
      }
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [for (final item in list) Card(child: tile(item))],
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Players'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Free agents'), Tab(text: 'My invites')],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _editProfile(context),
          icon: const Icon(Icons.edit_rounded),
          label: const Text('My profile'),
        ),
        body: TabBarView(
          children: [
            tab<FreeAgent>(
              state.agents,
              'No free agents yet',
              (a) => ListTile(
                title: Text(a.userName),
                                subtitle: Text(
                    '${sportNames[a.sportId] ?? a.sportId} • ${a.role} • ${a.area}'),
                                trailing:
                    a.userId == userId ? const Text('You') : inviteAction(a),
              ),
            ),
            tab<Invite>(
              state.invites,
              'No invites yet',
              (i) => ListTile(
                title: Text(i.teamName),
                subtitle: Text(i.status),
                trailing: i.status != 'pending'
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Accept',
                            icon: const Icon(Icons.check_rounded),
                            onPressed: () => _answer(context, i, true),
                          ),
                          IconButton(
                            tooltip: 'Reject',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => _answer(context, i, false),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}