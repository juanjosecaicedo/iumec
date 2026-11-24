# Flutter Architecture Rules

## Clean Architecture — Separación de responsabilidades

Todo código Flutter generado o refactorizado **debe seguir** esta arquitectura limpia sin excepción.

---

## Estructura de carpetas obligatoria

```
lib/
├── core/
│   ├── constants/
│   ├── errors/             # Clases de Failure tipadas
│   └── utils/
├── data/
│   ├── models/             # Solo fromJson / toJson
│   ├── repositories/       # Implementaciones concretas de domain/repositories
│   └── sources/
│       └── remote/         # Peticiones HTTP con cliente inyectado
├── domain/
│   ├── entities/           # Clases puras de negocio (sin dependencias)
│   ├── repositories/       # Interfaces/contratos abstractos
│   └── usecases/           # Un caso de uso por acción
└── presentation/
    ├── providers/           # State management (Riverpod / Bloc / Provider)
    ├── screens/
    └── widgets/             # Componentes reutilizables
```

---

## Reglas estrictas

- **Widgets** nunca llaman HTTP directamente; solo consumen providers/bloc/cubit.
- **Límite de líneas en presentación**: Los archivos de presentación (como `lib/presentation/screens/` y `lib/presentation/widgets/`, incluyendo sus subcarpetas) deben tener un **máximo de 100 líneas** por archivo. Si un archivo supera este límite, debe dividirse en widgets o componentes más pequeños y reutilizables.
- **Internacionalización obligatoria**: Todos los textos visibles en la UI deben ser traducibles mediante `context.tr('...')` o `AppStrings.of(context)` (nunca dejar textos quemados directamente en pantallas o widgets) y contar con su respectiva traducción en `lib/core/l10n/translations_en.dart`.
- **Sistema de diseño obligatorio**: Todo color debe venir de `Theme.of(context).colorScheme` (preferido, se adapta al modo oscuro) o de los tokens de `LuminaFaithDesignSystem` (`lib/design_system.dart`), siguiendo `DESIGN.md`. **Prohibido** en `lib/presentation/**` usar `Color(0x...)`, `Color.fromARGB/RGBO`, `Colors.blue/green/red/amber/grey...` o `Colors.x.shadeN`; solo se permiten `Colors.transparent` y `Colors.white`/`Colors.black` para scrims o contenido sobre fotos. Si falta un color, se agrega como token en `LuminaFaithDesignSystem` (y en el `ThemeData` claro/oscuro) y se documenta en `DESIGN.md`, nunca se define localmente.
- **Modo oscuro**: los tokens estáticos de `LuminaFaithDesignSystem` son valores del modo claro. Dentro de los widgets usa siempre `Theme.of(context).colorScheme` (`onSurface`, `onSurfaceVariant`, `surface`, `surfaceContainer`, `outline`, `outlineVariant`, `primary`, `primaryContainer`, `error`, `errorContainer`); los tokens estáticos solo donde no haya `BuildContext`, o mediante `adaptiveAccent`/`adaptiveTintedBg`. Nunca elijas colores con `isDark ? ... : ...`.
- **UI monocroma**: superficies blancas, texto `onSurface` y secundario `onSurfaceVariant`. El verde se usa **solo** en estados activos/seleccionados: relleno `primaryContainer` + texto/ícono `primary`. Sin gradientes ni sombras de color (salvo scrims negros sobre fotos). Los colores dinámicos de la API (categoría, sede, tema del versículo) solo se muestran como un punto pequeño. Excepciones: `widgets/statistics/**`, `member_growth_chart.dart`, `attendance_summary_card.dart` y la historia del versículo (`daily_verse_story_screen.dart` + `daily_verse_theme_helper.dart`, que pintan el tema elegido por el autor). Antes de terminar, este comando no debe devolver nada fuera de esas excepciones (salvo scrims negros sobre fotos): `grep -rnE "Color\(0x|Colors\.(red|green|blue|amber|orange|purple|grey|teal|indigo|pink|yellow|cyan|brown)|Gradient\(" lib/presentation`.
- **Models** (`data/models/`) contienen únicamente `fromJson` y `toJson`.
- **Entities** (`domain/entities/`) son clases puras de negocio, sin imports de Flutter ni de paquetes externos.
- **Remote sources** (`data/sources/remote/`) reciben el cliente HTTP (Dio/http) inyectado por constructor, nunca lo instancian internamente.
- **Repositories** en `domain/repositories/` son interfaces abstractas (`abstract class`).
- **Repositories** en `data/repositories/` son implementaciones concretas que extienden la interfaz del dominio.
- **UseCases** tienen un único método `call()` y dependen solo de la interfaz del repositorio (nunca de la implementación concreta).
- El manejo de errores usa excepciones tipadas o `Either<Failure, T>` (con `fpdart` o `dartz`).

---

## Convenciones de nombrado

| Elemento              | Ejemplo                     |
|-----------------------|-----------------------------|
| Model                 | `UserModel`                 |
| Entity                | `User`                      |
| Repository (interfaz) | `UserRepository`            |
| Repository (impl)     | `UserRepositoryImpl`        |
| Remote data source    | `UserRemoteDataSource`      |
| UseCase               | `GetUserUseCase`, `CreateOrderUseCase` |

---

## Ejemplo de dependencias entre capas

```
Widget
  └── Provider / Bloc
        └── UseCase (domain)
              └── Repository interface (domain)
                    └── Repository impl (data)
                          └── RemoteDataSource (data)
                                └── Dio / http (inyectado)
```

---

## Inyección de dependencias con Injectable

Registra todas las dependencias mediante anotaciones del paquete `injectable` (`@InjectableInit`, `@lazySingleton`, `@LazySingleton(as: ...)`, `@injectable`, `@module`).
- **Módulos externos** (`lib/core/di/register_module.dart`): `@module` para dependencias de terceros (`http.Client`).
- **Fuentes de datos y Servicios**: anotados con `@lazySingleton`.
- **Implementaciones de Repositorios**: anotadas con `@LazySingleton(as: InterfazRepository)`.
- **Casos de Uso**: anotados con `@lazySingleton`.
- **Providers / State Management**:
  - Singletons de la app: `@lazySingleton`.
  - Instancias por pantalla / efímeras: `@injectable`.
- **Generación de Código**: ejecutar `dart run build_runner build --delete-conflicting-outputs` para actualizar `lib/core/di/injection.config.dart`.

---

## Lo que NO está permitido

- `http.get(...)` o `Dio().get(...)` dentro de un widget o pantalla.
- Lógica de negocio dentro de un `StatefulWidget`.
- Archivos de presentación (como en `lib/presentation/screens/` o `lib/presentation/widgets/`) que superen las 100 líneas.
- Parsear JSON directamente en un usecase o repository.
- Instanciar `Dio` o cualquier cliente HTTP fuera de la capa de inyección de dependencias.
- Registro manual implícito en `GetIt` que ignore las anotaciones de `injectable`.
- Textos visibles en la interfaz quemados sin traducir mediante `context.tr('...')` o `AppStrings`.
