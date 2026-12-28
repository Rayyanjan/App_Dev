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

import '../../features/bookings/data/datasources/booking_remote_data_source.dart';
import '../../features/bookings/data/repositories/booking_repository_impl.dart';
import '../../features/bookings/domain/repositories/booking_repository.dart';
import '../../features/bookings/domain/usecases/book_slot.dart';
import '../../features/bookings/domain/usecases/cancel_booking.dart';
import '../../features/bookings/domain/usecases/watch_my_bookings.dart';
import '../../features/bookings/domain/usecases/watch_slots_for_day.dart';

import '../../features/bookings/presentation/bloc/booking_cubit.dart';
import '../../features/bookings/presentation/bloc/slots_cubit.dart';

import '../../features/bookings/presentation/bloc/my_bookings_cubit.dart';

import '../../features/venues/domain/usecases/save_unit.dart';
import '../../features/venues/domain/usecases/save_venue.dart';
import '../../features/venues/domain/usecases/set_unit_active.dart';
import '../../features/venues/domain/usecases/set_venue_active.dart';
import '../../features/venues/domain/usecases/watch_all_units.dart';
import '../../features/venues/domain/usecases/watch_owner_venues.dart';

import '../../features/venues/presentation/bloc/my_venues_cubit.dart';

import '../../features/venues/presentation/bloc/venue_form_cubit.dart';

import '../../features/venues/presentation/bloc/units_cubit.dart';

import '../../features/bookings/domain/usecases/watch_venue_bookings.dart';
import '../../features/bookings/domain/usecases/cancel_venue_booking.dart';

import '../../features/teams/data/datasources/team_remote_data_source.dart';
import '../../features/teams/data/repositories/team_repository_impl.dart';
import '../../features/teams/domain/repositories/team_repository.dart';
import '../../features/teams/domain/usecases/accept_applicant.dart';
import '../../features/teams/domain/usecases/apply_to_listing.dart';

import '../../features/teams/domain/usecases/team_usecases.dart';
import '../../features/teams/presentation/bloc/teams_cubit.dart';

import '../../features/teams/presentation/bloc/applications_cubit.dart';


import '../../features/players/data/repositories/player_repository_impl.dart';
import '../../features/players/domain/repositories/player_repository.dart';
import '../../features/players/domain/usecases/accept_invite.dart';
import '../../features/players/domain/usecases/player_usecases.dart';
import '../../features/players/presentation/bloc/players_cubit.dart';

import '../../features/bookings/presentation/bloc/venue_bookings_cubit.dart';


final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  _initAuth();
  _initSports();
  _initVenues();
  _initBookings();
  _initTeams();
  _initPlayers();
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

  sl.registerLazySingleton(() => WatchOwnerVenues(sl()));
  sl.registerLazySingleton(() => WatchAllUnits(sl()));
  sl.registerLazySingleton(() => SaveVenue(sl()));
  sl.registerLazySingleton(() => SaveUnit(sl()));
  sl.registerLazySingleton(() => SetVenueActive(sl()));
  sl.registerLazySingleton(() => SetUnitActive(sl()));

  sl.registerFactory(
    () => VenueDetailCubit(getVenueById: sl(), watchUnits: sl()),
  );

    sl.registerFactory(
    () => MyVenuesCubit(watchOwnerVenues: sl(), setVenueActive: sl()),
  );

    sl.registerFactory(() => VenueFormCubit(saveVenue: sl()));

      sl.registerFactory(
    () => UnitsCubit(
        watchAllUnits: sl(), saveUnit: sl(), setUnitActive: sl()),
  );
}

void _initBookings() {
  sl.registerLazySingleton<BookingRemoteDataSource>(
    () => BookingRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => BookSlot(sl()));
  sl.registerLazySingleton(() => CancelBooking(sl()));
  sl.registerLazySingleton(() => WatchMyBookings(sl()));
  sl.registerLazySingleton(() => WatchSlotsForDay(sl()));

  sl.registerFactory(() => SlotsCubit(watchSlotsForDay: sl()));
  sl.registerFactory(() => BookingCubit(bookSlot: sl()));

    sl.registerFactory(
    () => MyBookingsCubit(watchMyBookings: sl(), cancelBooking: sl()),
  );

    sl.registerLazySingleton(() => WatchVenueBookings(sl()));
  sl.registerLazySingleton(() => CancelVenueBooking(sl()));

    sl.registerFactory(() => VenueBookingsCubit(
      watchVenueBookings: sl(), cancelVenueBooking: sl()));
  
}

void _initTeams() {
  sl.registerLazySingleton(() => TeamRemoteDataSource(sl()));
  sl.registerLazySingleton<TeamRepository>(() => TeamRepositoryImpl(sl()));
  sl.registerLazySingleton(() => AcceptApplicant(sl()));
  sl.registerLazySingleton(() => ApplyToListing(sl()));

  sl.registerLazySingleton(() => WatchOpenListings(sl()));
  sl.registerLazySingleton(() => WatchMyTeams(sl()));
  sl.registerLazySingleton(() => CreateTeam(sl()));
  sl.registerLazySingleton(() => CreateListing(sl()));
  sl.registerFactory(() => TeamsCubit(
        watchOpenListings: sl(),
        watchMyTeams: sl(),
        watchMyApplications: sl(),
        createTeam: sl(),
        createListing: sl(),
        applyToListing: sl(),
      ));

  sl.registerLazySingleton(() => WatchApplicants(sl()));
  sl.registerLazySingleton(() => WatchMyApplications(sl()));
  sl.registerLazySingleton(() => RejectApplicant(sl()));
  sl.registerFactory(() => ApplicationsCubit(
        watchApplicants: sl(),
        watchMyApplications: sl(),
        acceptApplicant: sl(),
        rejectApplicant: sl(),
      ));
}

void _initPlayers() {
  sl.registerLazySingleton<PlayerRepository>(() => PlayerRepositoryImpl(sl()));
  sl.registerLazySingleton(() => SaveProfile(sl()));
  sl.registerLazySingleton(() => AcceptInvite(sl()));
  sl.registerFactory(() => PlayersCubit(
      repository: sl(), saveProfile: sl(), acceptInvite: sl()));
}