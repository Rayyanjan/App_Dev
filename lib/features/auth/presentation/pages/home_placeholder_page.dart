import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/seed/seed_data.dart';

// Temporary: replaced by the real home shell in M2.
class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final user = state is Authenticated ? state.user : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Khelo'),
        actions: [
          if (kDebugMode)
            IconButton(
              tooltip: 'Seed demo data',
              icon: const Icon(Icons.cloud_upload_rounded),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await SeedData.seedSports(FirebaseFirestore.instance);
                messenger.showSnackBar(
                  const SnackBar(content: Text('Sports seeded')),
                );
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
          user == null ? '' : 'Hi ${user.name}\nRole: ${user.role.name}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
