import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_exam/features/lockers/domain/presentation/lockers_cubit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/data/firebase_auth_repository.dart';
import 'features/auth/presentation/auth_cubit.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/lockers/data/firestore_locker_repository.dart';
import 'features/lockers/presentation/lockers_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform);

  runApp(BlocProvider(
    create: (_) => AuthCubit(FirebaseAuthRepository(FirebaseAuth.instance)),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final uid = state.uid;
          if (uid == null) return const LoginScreen();
          return BlocProvider(
            key: ValueKey(uid),
            create: (_) => LockersCubit(
                FirestoreLockerRepository(FirebaseFirestore.instance)),
            child: LockersScreen(
              uid: uid,
              onLogout: context.read<AuthCubit>().signOut,
            ),
          );
        },
      ),
    ),
  ));
}

