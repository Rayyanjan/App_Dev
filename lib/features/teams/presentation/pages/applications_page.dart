import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/team_entities.dart';
import '../bloc/applications_cubit.dart';

class ApplicationsPage extends StatelessWidget {
  final String userId;
  const ApplicationsPage({super.key, required this.userId});

  Future<void> _answer(
      BuildContext context, Application a, bool accept) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context
        .read<ApplicationsCubit>()
        .answer(a, userId, accept: accept);
    messenger.showSnackBar(SnackBar(
      content: Text(error ?? (accept ? 'Player added' : 'Request rejected')),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ApplicationsCubit>().state;

    Widget tab(List<Application>? list, String empty,
        Widget Function(Application) tile) {
      if (state.error != null) {
        return ErrorView(
          message: state.error!,
          onRetry: () => context.read<ApplicationsCubit>().load(userId),
        );
      }
      if (list == null) return const LoadingView();
      if (list.isEmpty) {
        return EmptyView(
          icon: Icons.inbox_rounded,
          title: empty,
          message: 'Updates appear here live.',
        );
      }
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final a in list) Card(child: tile(a))],
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Applications'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Requests'), Tab(text: 'My applications')],
          ),
        ),
        body: TabBarView(
          children: [
            tab(
              state.requests,
              'No requests yet',
              (a) => ListTile(
                title: Text(a.userName),
                subtitle: Text('${a.teamName} • ${a.status.name}'),
                trailing: a.status != ApplicationStatus.pending
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Accept',
                            icon: const Icon(Icons.check_rounded),
                            onPressed: () => _answer(context, a, true),
                          ),
                          IconButton(
                            tooltip: 'Reject',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => _answer(context, a, false),
                          ),
                        ],
                      ),
              ),
            ),
            tab(
              state.mine,
              'No applications yet',
              (a) => ListTile(
                title: Text(a.teamName),
                subtitle: Text(a.status.name),
              ),
            ),
          ],
        ),
      ),
    );
  }
}