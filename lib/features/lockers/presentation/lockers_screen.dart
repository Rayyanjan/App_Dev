import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/entities/locker.dart';
import '../domain/presentation/lockers_cubit.dart';

class LockersScreen extends StatelessWidget {
  const LockersScreen({super.key, required this.uid, required this.onLogout});
  final String uid;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lockers'),
        actions: [
          IconButton(onPressed: onLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: BlocBuilder<LockersCubit, LockersState>(
        builder: (context, state) => switch (state) {
          LockersLoading() =>
            const Center(child: CircularProgressIndicator()),
          LockersEmpty() => const Center(child: Text('No lockers are available.')),
          LockersError() =>
            const Center(child: Text('Could not load lockers.')),
          LockersLoaded(:final lockers) => ListView(
              padding: const EdgeInsets.all(12),
              children: [for (final l in lockers) _tile(context, l)],
            ),
        },
      ),
    );
  }

  Widget _tile(BuildContext context, Locker locker) {
    final mine = locker.bookedBy == uid;
    final (label, color, icon) = locker.isAvailable
        ? ('Available', Colors.green, Icons.lock_open)
        : mine
            ? ('Already booked by you', Colors.blue, Icons.person)
            : ('Someone else has already booked it', Colors.grey, Icons.lock);

    Future<void> act(Future<String?> Function(String, String) action) async {
      final messenger = ScaffoldMessenger.of(context);
      final error = await action(locker.id, uid);
      if (error != null) {
        messenger.showSnackBar(SnackBar(content: Text(error)));
      }
    }

    final cubit = context.read<LockersCubit>();
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text('Locker ${locker.number}'),
        subtitle: Text(label),
        trailing: locker.isAvailable
            ? FilledButton(
                onPressed: () => act(cubit.book), child: const Text('Book'))
            : mine
                ? OutlinedButton(
                    onPressed: () => act(cubit.release),
                    child: const Text('Release'))
                : null,
      ),
    );
  }
}