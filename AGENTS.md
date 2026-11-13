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
