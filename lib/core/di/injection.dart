import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import '../../features/venues/data/datasources/venue_remote_data_source.dart';
import '../../features/venues/data/repositories/venue_repository_impl.dart';
import '../../features/venues/domain/repositories/venue_repository.dart';
import '../../features/venues/domain/usecases/get_venue_by_id.dart';
import '../../features/venues/domain/usecases/watch_units.dart';
import '../../features/venues/domain/usecases/watch_venues.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/log_in.dart';
import '../../features/auth/domain/usecases/log_out.dart';
import '../../features/auth/domain/usecases/sign_up.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/sports/data/datasources/sport_remote_data_source.dart';
import '../../features/sports/data/repositories/sport_repository_impl.dart';
import '../../features/sports/domain/repositories/sport_repository.dart';
import '../../features/sports/domain/usecases/get_sport_by_id.dart';
import '../../features/sports/domain/usecases/get_sports.dart';

import '../../features/venues/presentation/bloc/venues_bloc.dart';
import '../../features/sports/presentation/bloc/sports_cubit.dart';
import '../../features/venues/presentation/bloc/venue_detail_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  _initAuth();
  _initSports();
  _initVenues();
}

void _initAuth() {
  // Data
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(auth: sl(), firestore: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  // Use cases
  sl.registerLazySingleton(() => SignUp(sl()));
  sl.registerLazySingleton(() => LogIn(sl()));
  sl.registerLazySingleton(() => LogOut(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => WatchAuthState(sl()));

  // Presentation: a single AuthCubit shared app-wide
  sl.registerLazySingleton(
    () => AuthCubit(
      signUpUseCase: sl(),
      logInUseCase: sl(),
      logOutUseCase: sl(),
      watchAuthStateUseCase: sl(),
    ),
  );
}

void _initSports() {
  sl.registerLazySingleton<SportRemoteDataSource>(
    () => SportRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<SportRepository>(() => SportRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetSports(sl()));
  sl.registerLazySingleton(() => GetSportById(sl()));
  sl.registerFactory(() => SportsCubit(getSports: sl()));
}

void _initVenues() {
  sl.registerLazySingleton<VenueRemoteDataSource>(
    () => VenueRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<VenueRepository>(() => VenueRepositoryImpl(sl()));
  sl.registerLazySingleton(() => WatchVenues(sl()));
  sl.registerLazySingleton(() => GetVenueById(sl()));
  sl.registerLazySingleton(() => WatchUnits(sl()));
  sl.registerFactory(() => VenuesBloc(watchVenues: sl()));
  sl.registerFactory(
    () => VenueDetailCubit(getVenueById: sl(), watchUnits: sl()),
  );
}