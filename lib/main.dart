import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth/data/auth_repository_impl.dart';
import 'auth/domain/auth_domain.dart';
import 'auth/presentation/auth_cubit.dart';
import 'auth/presentation/login_page.dart';
import 'firebase_options.dart';
import 'posts/data/post_repository_impl.dart';
import 'posts/domain/post_repository.dart';
import 'posts/presentation/posts_page.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
            create: (_) => AuthRepositoryImpl(FirebaseAuth.instance)),
        RepositoryProvider<PostRepository>(
            create: (_) => PostRepositoryImpl(FirebaseFirestore.instance)),
      ],
      child: BlocProvider(
        create: (ctx) => AuthCubit(ctx.read<AuthRepository>()),
        child: MaterialApp(
          title: 'Campus Lost & Found',
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          home: BlocBuilder<AuthCubit, AuthState>(
            builder: (_, state) => switch (state) {
              Authenticated s => PostsPage(uid: s.uid),
              AuthLoading() => const Scaffold(
                  body: Center(child: CircularProgressIndicator())),
              _ => const LoginPage(),
            },
          ),
        ),
      ),
    );
  }
}