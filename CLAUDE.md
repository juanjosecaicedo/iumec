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

## Inyección de dependencias

Registra todas las dependencias en un archivo central, por ejemplo `lib/core/di/injection.dart`, usando `get_it` o el sistema de providers del state management elegido.

---

## Lo que NO está permitido

- `http.get(...)` o `Dio().get(...)` dentro de un widget o pantalla.
- Lógica de negocio dentro de un `StatefulWidget`.
- Parsear JSON directamente en un usecase o repository.
- Instanciar `Dio` o cualquier cliente HTTP fuera de la capa de inyección de dependencias.
