# Guidelines & Architecture Rules - IUMEC

## Clean Architecture
- **core/**: constants, errors, utils, di (Injectable & GetIt).
- **data/**: models (fromJson/toJson), remote/local sources, repository implementations.
- **domain/**: entities (pure Dart business objects), repository interfaces, usecases.
- **presentation/**: providers (state management), screens, widgets.

## Presentation Rules
- **100-line maximum**: Presentation files (such as those in `lib/presentation/screens/` and `lib/presentation/widgets/`, including subdirectories) must have a **maximum of 100 lines**. If a file exceeds 100 lines, split it into smaller, focused, reusable widget files.

## Dependency Injection (Injectable + GetIt)
- Run code generation: `dart run build_runner build --delete-conflicting-outputs`
- Data Sources, Services & UseCases: `@lazySingleton`
- Repositories: `@LazySingleton(as: Interface)`
- External modules: `@module` (e.g. `http.Client`)
- Singletons Providers: `@lazySingleton`
- Factory Providers: `@injectable`

## Testing & Performance
- Run test suite: `flutter test`
- Performance benchmarks: `test/di_benchmark_test.dart`
