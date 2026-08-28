import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final GetIt getIt = GetIt.instance;
final GetIt sl = getIt;

@InjectableInit(
  asExtension: true,
)
void setupDependencies() => getIt.init();
