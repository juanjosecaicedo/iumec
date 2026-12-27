# Guidelines & Architecture Rules - IUMEC

## Clean Architecture
- **core/**: constants, errors, utils, di (Injectable & GetIt).
- **data/**: models (fromJson/toJson), remote/local sources, repository implementations.
- **domain/**: entities (pure Dart business objects), repository interfaces, usecases.
- **presentation/**: providers (state management), screens, widgets.

## Presentation Rules
- **100-line maximum**: Presentation files (such as those in `lib/presentation/screens/`, `lib/presentation/daily_verse` and `lib/presentation/widgets/`, including subdirectories) must have a **maximum of 100 lines**. If a file exceeds 100 lines, split it into smaller, focused, reusable widget files.
- **Mandatory i18n**: All user-facing UI strings must be translatable using `context.tr('...')` or `AppStrings.of(context)` (never hardcode raw UI strings in screens or widgets) and include their English translation in `lib/core/l10n/translations_en.dart`.

## Responsive Rules (mandatory)
- **Every screen must be completable on a phone, a tablet and a computer**: whatever a screen is for (play a level, fill in a form, read a result), it must work start to finish at every size, with touch, mouse and keyboard. Check it at phone, tablet portrait, tablet landscape and computer widths before finishing.
- **Window sizes**: compact `< 600` (phone), medium `600–839` (tablet portrait), expanded `≥ 840` (tablet landscape), large `≥ 1200` (computer); use `LuminaFaithDesignSystem.compactBreakpoint`/`expandedBreakpoint` and `ChallengeBreakpoints` (`lib/presentation/widgets/daily_challenge/adaptive/`), never ad-hoc numbers.
- **No stretched layouts**: on medium and larger, center the content at a reading width (`ChallengeReadable`, at most 640–760) or split it in two panes (`ChallengeSplitLayout`, at most 1200). Bottom bars and main buttons follow the same width.
- **Size from the space, not the device**: decide layouts with `LayoutBuilder`/`MediaQuery.sizeOf`; never assume a phone width or height. Content that may not fit vertically goes in a scroll view.
- **Gestures**: a widget that is dragged (grids, sliders, canvases) must never sit inside a scroll view, which takes vertical and diagonal drags; everything works with the mouse too (and gets a suitable cursor), and tap targets are at least 44 px.

## Design System Rules (mandatory)
- **Single source of truth**: Every color must come from `Theme.of(context).colorScheme` (preferred, adapts to dark mode) or the tokens in `LuminaFaithDesignSystem` (`lib/design_system.dart`). Follow `DESIGN.md`.
- **No hardcoded colors** in `lib/presentation/**`: never use `Color(0x...)`, `Color.fromARGB/RGBO`, `Colors.blue/green/red/amber/orange/purple/grey...` or `Colors.x.shadeN`. Only `Colors.transparent`, and `Colors.white`/`Colors.black` for scrims or content over photos, are allowed. If a color is missing, add a token to `LuminaFaithDesignSystem` (and the light/dark `ThemeData`) and update `DESIGN.md`; do not define it locally.
- **Dark mode**: the static color tokens in `LuminaFaithDesignSystem` are light-mode values. Inside widgets always use `Theme.of(context).colorScheme` (`onSurface`, `onSurfaceVariant`, `surface`, `surfaceContainer`, `outline`, `outlineVariant`, `primary`, `primaryContainer`, `error`, `errorContainer`); use static tokens only where no `BuildContext` exists, or through `LuminaFaithDesignSystem.adaptiveAccent`/`adaptiveTintedBg`. Never branch on `isDark` to pick colors.
- **Monochrome UI**: white surfaces, ink text (`onSurface`) and gray secondary text (`onSurfaceVariant`). Green is used **only** for active/selected states: `primaryContainer` fill + `primary` text/icon (active tab, selected chip/filter/segment, main CTA, positive status badge).
- **No gradients and no colored shadows**, except black scrims over photos. Cards: white surface, 1px `outlineVariant` border, `radiusLg`, elevation 0.
- **Prefer the theme over overrides**: do not pass `backgroundColor`/`foregroundColor` to buttons, FABs or SnackBars unless the state requires it (e.g. destructive = `error`).
- **Dynamic colors** from the API (category, church, verse theme) never paint surfaces; show them only as a small dot. The one exception: chat avatars (the sender's beside messages and the other person's in the chats list, `WorshipAvatar(color: …)`) are filled with the person's own color, with white or black initials, whichever contrasts. Also the initials color a member picks in "Cambiar avatar" (`MemberAvatarView(color: …)`, from `MemberAvatar.initialsColors`), painted as a light tint with a darker ink.
- **Exceptions** (keep their own palette): `lib/presentation/widgets/statistics/**`, the league emblems (`lib/presentation/widgets/daily_challenge/league/**`, colors from `leagueTone`), `member_growth_chart.dart`, `attendance_summary_card.dart`, and the full-screen daily verse story (`daily_verse_story_screen.dart` + `daily_verse_theme_helper.dart`, which render user-chosen verse themes).
- **The games** (daily challenge and Bible word search: hub, questions, passage, rankings, streak, missions, badges, celebrations, map, league, friend challenges and cells) use their own colors, from `GamePalette` (`lib/core/theme/game_palette.dart`, exported by the design system), `wordSky`, `wordTones`, `dawn`, `optionTones`, `answerRight` and `answerWrong`, with white text over the tones; panels and texts from `GamePalette.of(context)`. New screens use `GameStageLayout`. Sounds and haptics of both games go through `GameFeel` (`lib/presentation/widgets/games/`), never `HapticFeedback` directly; sequences of sounds use `GameFeel.solo`, one at a time.
- **Before finishing**, this must return nothing outside the exceptions (black photo scrims are the only allowed `Gradient(`):
  `grep -rnE "Color\(0x|Colors\.(red|green|blue|amber|orange|purple|grey|teal|indigo|pink|yellow|cyan|brown)|Gradient\(" lib/presentation`

## Dependency Injection (Injectable + GetIt)
- Run code generation: `dart run build_runner build --delete-conflicting-outputs`
- Data Sources, Services & UseCases: `@lazySingleton`
- Repositories: `@LazySingleton(as: Interface)`
- External modules: `@module` (e.g. `http.Client`)
- Singletons Providers: `@lazySingleton`
- Factory Providers: `@injectable`

## Versioning (mandatory)
- **Every change to the app must bump `version:` in `pubspec.yaml`** before finishing the task. Format: `MAJOR.MINOR.PATCH+BUILD` (e.g. `1.23.0+53`).
- Pick the level from what actually changed:

| Change | Bump | Example from `1.23.0+53` |
|---|---|---|
| **MAJOR**: breaking changes (incompatible API or local data, removed features, full redesign or rewrite) | MAJOR +1, MINOR and PATCH to 0 | `2.0.0+54` |
| **MINOR**: new backward-compatible feature (new screen, flow or capability, notable improvement to an existing one) | MINOR +1, PATCH to 0 | `1.24.0+54` |
| **PATCH**: bug fixes, visual or text tweaks, translations, performance, refactors and dependency updates with no new features | PATCH +1 | `1.23.1+54` |

- **BUILD** always goes up by 1 with every bump and is never reset or reused.
- If several kinds of change are delivered together, apply only the highest level.
- **One bump per delivery** (branch/PR): compare with `version:` in `main`. If the branch already bumped it, do not bump again; only raise the level if the new changes require it, keeping the same BUILD.
- **No bump** when only documentation, agent instructions (`CLAUDE.md`, `AGENTS.md`), tests or development tooling change.
- State the old and new version, and why that level was chosen, in the final summary.

## Testing & Performance
- Run test suite: `flutter test`
- Performance benchmarks: `test/di_benchmark_test.dart`
