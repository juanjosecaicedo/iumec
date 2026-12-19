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
- **Límite de líneas en presentación**: Los archivos de presentación (como `lib/presentation/screens/`, `lib/presentation/daily_verse`  y `lib/presentation/widgets/`, incluyendo sus subcarpetas) deben tener un **máximo de 100 líneas** por archivo. Si un archivo supera este límite, debe dividirse en widgets o componentes más pequeños y reutilizables.
- **Internacionalización obligatoria**: Todos los textos visibles en la UI deben ser traducibles mediante `context.tr('...')` o `AppStrings.of(context)` (nunca dejar textos quemados directamente en pantallas o widgets) y contar con su respectiva traducción en `lib/core/l10n/translations_en.dart`.
- **Diseño responsive obligatorio**: toda pantalla debe poder **completarse en teléfono, tablet y PC**: lo que la pantalla sirve para hacer (jugar un nivel, llenar un formulario, leer un resultado) debe funcionar de principio a fin en cualquier tamaño, con toque, mouse y teclado. Antes de terminar, revísala en ancho de teléfono, tablet vertical, tablet horizontal y PC.
  - Tamaños: compacto `< 600` (teléfono), mediano `600–839` (tablet vertical), expandido `≥ 840` (tablet horizontal), grande `≥ 1200` (PC). Usa `LuminaFaithDesignSystem.compactBreakpoint`/`expandedBreakpoint` y `ChallengeBreakpoints` (`lib/presentation/widgets/daily_challenge/adaptive/`), nunca números sueltos.
  - Nada estirado: desde mediano, el contenido va centrado a un ancho de lectura (`ChallengeReadable`, máximo 640–760) o en dos paneles (`ChallengeSplitLayout`, máximo 1200). Las barras inferiores y los botones principales siguen ese mismo ancho.
  - El layout se decide con el espacio disponible (`LayoutBuilder`/`MediaQuery.sizeOf`), nunca asumiendo el tamaño de un teléfono. Lo que puede no caber en alto va en un scroll.
  - Gestos: un widget que se arrastra (cuadrículas, deslizadores, lienzos) nunca va dentro de un scroll, porque el scroll se queda con los arrastres verticales y diagonales. Todo debe funcionar también con mouse (con un cursor adecuado), y los objetivos táctiles miden al menos 44 px.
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

## Versionado (obligatorio)

**Todo cambio en la aplicación debe incrementar `version:` en `pubspec.yaml`** antes de dar la tarea por terminada.

```yaml
# Mayor . Menor . Parche + Build
version: 1.23.0+53
```

El nivel se elige según los cambios realmente realizados:

| Cambio | Incremento | Ejemplo desde `1.23.0+53` |
| --- | --- | --- |
| **Mayor**: cambios que rompen compatibilidad (API o datos locales incompatibles, funcionalidades eliminadas, rediseño o reescritura completa) | Mayor +1, Menor y Parche a 0 | `2.0.0+54` |
| **Menor**: funcionalidad nueva compatible (pantalla, flujo o capacidad nueva, mejora notable de una existente) | Menor +1, Parche a 0 | `1.24.0+54` |
| **Parche**: corrección de errores, ajustes visuales o de textos, traducciones, rendimiento, refactorizaciones y actualización de dependencias sin funcionalidad nueva | Parche +1 | `1.23.1+54` |

- El **Build** siempre sube en 1 con cada incremento; nunca se reinicia ni se reutiliza.
- Si en una misma entrega hay cambios de varios tipos, se aplica solo el nivel más alto.
- **Un solo incremento por entrega** (rama/PR): compara con el `version:` de `main`. Si la rama ya lo incrementó, no vuelvas a subirlo; solo sube de nivel si los nuevos cambios lo exigen, conservando el mismo Build.
- **No se incrementa** si solo cambian documentación, instrucciones para agentes (`CLAUDE.md`, `AGENTS.md`), pruebas o herramientas de desarrollo.
- En el resumen final indica la versión anterior, la nueva y por qué se eligió ese nivel.

---

## Lo que NO está permitido

- Terminar una tarea que modifica la aplicación sin actualizar `version:` en `pubspec.yaml`.

- `http.get(...)` o `Dio().get(...)` dentro de un widget o pantalla.
- Lógica de negocio dentro de un `StatefulWidget`.
- Archivos de presentación (como en `lib/presentation/screens/` o `lib/presentation/widgets/`) que superen las 100 líneas.
- Parsear JSON directamente en un usecase o repository.
- Instanciar `Dio` o cualquier cliente HTTP fuera de la capa de inyección de dependencias.
- Registro manual implícito en `GetIt` que ignore las anotaciones de `injectable`.
- Textos visibles en la interfaz quemados sin traducir mediante `context.tr('...')` o `AppStrings`.
