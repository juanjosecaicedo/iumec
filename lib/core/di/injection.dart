import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../../data/repositories/church_repository_impl.dart';
import '../../data/repositories/member_repository_impl.dart';
import '../../data/sources/remote/church_remote_data_source.dart';
import '../../data/sources/remote/member_remote_data_source.dart';
import '../../domain/repositories/church_repository.dart';
import '../../domain/repositories/member_repository.dart';
import '../../domain/usecases/get_churches_usecase.dart';
import '../../domain/usecases/register_member_usecase.dart';
import '../../presentation/providers/churches_provider.dart';
import '../../presentation/providers/registration_provider.dart';

final sl = GetIt.instance;

void setupDependencies() {
  // HTTP client
  sl.registerLazySingleton<http.Client>(() => http.Client());

  // Remote data sources
  sl.registerLazySingleton(() => ChurchRemoteDataSource(sl()));
  sl.registerLazySingleton(() => MemberRemoteDataSource(sl()));

  // Repository implementations
  sl.registerLazySingleton<ChurchRepository>(() => ChurchRepositoryImpl(sl()));
  sl.registerLazySingleton<MemberRepository>(() => MemberRepositoryImpl(sl()));

  // Use cases
  sl.registerLazySingleton(() => GetChurchesUseCase(sl()));
  sl.registerLazySingleton(() => RegisterMemberUseCase(sl()));

  // ChurchesProvider: singleton so churches are loaded once across all screens
  sl.registerLazySingleton(() => ChurchesProvider(sl()));

  // RegistrationProvider: factory for per-screen registration state
  sl.registerFactory(() => RegistrationProvider(sl()));
}
