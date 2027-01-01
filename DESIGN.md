---
name: Lumina Faith
colors:
  surface: '#ffffff'
  surface-dim: '#dbdbdb'
  surface-bright: '#ffffff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#fafafa'
  surface-container: '#f5f5f5'
  surface-container-high: '#efefef'
  surface-container-highest: '#ebebeb'
  on-surface: '#262626'
  on-surface-variant: '#737373'
  inverse-surface: '#262626'
  inverse-on-surface: '#f0f1f2'
  outline: '#dbdbdb'
  outline-variant: '#efefef'
  surface-tint: 'transparent'
  primary: '#2a6c00'
  on-primary: '#ffffff'
  primary-container: '#eaf6e1'
  on-primary-container: '#2a6c00'
  inverse-primary: '#72df39'
  secondary: '#404040'
  on-secondary: '#ffffff'
  secondary-container: '#f5f5f5'
  on-secondary-container: '#262626'
  tertiary: '#5e5e5e'
  on-tertiary: '#ffffff'
  tertiary-container: '#a2a1a1'
  on-tertiary-container: '#373838'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#8dfd54'
  primary-fixed-dim: '#72df39'
  on-primary-fixed: '#082100'
  on-primary-fixed-variant: '#1e5200'
  secondary-fixed: '#e4e2e1'
  secondary-fixed-dim: '#c8c6c6'
  on-secondary-fixed: '#1b1c1c'
  on-secondary-fixed-variant: '#474747'
  tertiary-fixed: '#e3e2e2'
  tertiary-fixed-dim: '#c7c6c6'
  on-tertiary-fixed: '#1b1c1c'
  on-tertiary-fixed-variant: '#464747'
  background: '#ffffff'
  on-background: '#262626'
  surface-variant: '#ebebeb'
  text-primary: '#262626'
  text-secondary: '#737373'
  surface-muted: '#f5f5f5'
  border: '#efefef'
  divider: '#dbdbdb'
  active-fill: '#eaf6e1'
  error-fill: '#ffdad6'
  brand-green: '#4db806'
typography:
  headline-xl:
    fontFamily: Plus Jakarta Sans
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 8px
  sm: 16px
  md: 24px
  lg: 40px
  xl: 64px
  gutter: 24px
  margin-mobile: 16px
  margin-desktop: 80px
---

## Brand & Style
The brand personality is rooted in hope, unity, and community service. It balances the energetic vitality of the mission (represented by the vibrant green) with the grounded stability of the church’s heritage (represented by professional dark grays).

The design style is **Corporate / Modern** with a **Minimalist** focus on clarity. It prioritizes legibility and whitespace to create a "breathable," peaceful interface. The goal is to evoke a sense of welcome and transparency, moving away from heavy ornamentation toward a functional, community-driven digital space that feels both institutional and accessible.

## Colors
The interface is **monochrome** (white surfaces, black and gray text and icons), in the spirit of Instagram. Green is reserved exclusively for **active / selected** states so the eye always knows where it is.

- **Text Primary (#262626):** Headings, body text, inactive icons.
- **Text Secondary (#737373):** Metadata, subtitles, placeholders, dates.
- **Surface (#FFFFFF) & Surface Muted (#F5F5F5):** Screens, cards and app bars are white; inputs, chips and neutral badges use Surface Muted.
- **Border (#EFEFEF) & Divider (#DBDBDB):** 1px card borders and separators; Divider for the bottom bar edge and outlined buttons.
- **Primary Green (#2A6C00) + Active Fill (#EAF6E1):** Every active/selected element (bottom tab, top tab, selected chip/filter/segment, main CTA, positive status badge) uses Active Fill as background and Primary Green for its text and icon. Nothing else is green.
- **Error (#BA1A1A) + Error Fill (#FFDAD6):** Errors, cancelled states and destructive actions only.
- **Brand Green (#4DB806):** Kept only for statistics/charts and tiny live indicators (status dots).

- **Chart palette (`chartColor`)**: in a song chart the member picks the color of the chords and of the section notes among `green` (primary), `blue` (#1D4ED8), `ink` (onSurface), `amber` (#B45309), `purple` (#7C3AED) and `gray` (onSurfaceVariant). Use `LuminaFaithDesignSystem.chartColor(context, name)`; it adapts the values to dark mode. These colors only paint chord and note text, never surfaces.

Dynamic colors coming from the backend (category, church, verse theme) never paint surfaces: they appear only as an 8px dot, or inside the full-screen daily-verse story.

- **Joining in (`CheerButton`, `lib/presentation/widgets/cheer/`)**: "Estoy orando" 🙏 and "Gloria a Dios" 🙌 on the home carry an emoji. When the member joins, it jumps and throws confetti (`celebrationTones`) with copies of itself for a second and a half, over the whole screen; leaving is silent. These colors never paint a surface, and with reduced motion only the button changes.
- **Live totals (`RollingCounter`, `CountPulse`, `lib/presentation/widgets/rolling_counter/`)**: the likes, comments and shares of the daily verse roll digit by digit when they change (up when they grow, down when they drop; 420 ms, at most 750 ms for a big jump) and the icon beats once when they grow. Only the digits that change move, the color stays, and with reduced motion the number just changes.

- **The games**: the daily challenge and the Bible word search are the one place where the app is colorful: strong when playing, winning and in their stages, softer (`GamePalette.of`) in their panels, lists and texts. The rest of the app stays monochrome, and so do the parts of the games still to be redesigned (competitions between churches and cells). Tones are flat, no gradients, always with white text.
  - *Screens (`GameStageLayout`, `RankLayout`)*: a stage in the color of its part and, over its lower edge, a panel with 26 px corners; side by side from 840 px. Each part keeps its color in the hub card that opens it: streak night (`night` #1C2547) with a campfire, missions teal (`teal` #0B6D71) with the chest, badges blue (`blue` #2561BD), league amber (`amber` #965000) in the hub and the color of each division inside, points and ranking purple (`purple` #3B2A7A), friends rust (`rust` #A93A1A).
  - *Rankings (`RankView`)*: shared by both games, dressed by `RankSkin`: beams of light over purple, or the sky and hills of the word search. The podium comes up 3, 2, 1 and shows points or stars, never the church (it goes in the list). Then the member's row passes the others one by one. Going down is slower, silent and grey.
  - *A question looked back at and the earlier days (`daily_challenge/review/`, `daily_challenge/history/`)*: the sunrise of the question. The sun says how it went: whole when all was right, barely out when nothing was; each earlier day has a small one. They open in silence and touching the verdict plays it with one sound. One day is open at a time, and what is left to practice goes in a pale gold tag (`tag`, `onTag`).
  - *League (`daily_challenge/league/`)*: the divisions are a trail that climbs a hill, and the screen takes the color of the member's (`leagueScene`: earth, green, amber, olive, cedar and purple). Places that go up are green; the relegation line is grey, never red. Last week's result turns from the old color to the new one; only moving up has confetti and sound.
  - *Friend challenges (`daily_challenge/friends/`)*: `FriendLayout` paints every moment of a challenge in its cover (`friendCover`), with `GamePalette.cover` for its darker parts and its podium. While it is created the stage shows it taking shape; running, the teams are a race with flags (the member's lane is gold); players on their own get the podium of the rankings.
  - *Cells (`daily_challenge/cells/`)*: a house (`cell` #2C7F2A) with a window per member, lit for those who answered today; past 20 members, a bar.
  - *Badges (`BadgeMedal`, `BadgeLook`)*: a rosette in the badge's own color, grey until it is won. Colors and drawings go by the API key.
  - *Word search map*: the sky of the game, a white trail with green dots (`trail` #2C9A3A) as far as the member walked, each level in the tone of its number and the member's pin. After a level the map shows what was left and plays the journey.
  - *Drawings (`widgets/games/art/`)*: SVG paths taken from the design, painted with `GameSvg`. Moves are key frames in `GameMove`, played by `GameAnimated`.
  - *Word search (`wordSky`, `wordTones`)*: a light blue sky (#CFEAF7) with drifting clouds and two green hills (#A9D98A, #7FC160); night blue (#0F2230) in dark mode. Each word takes the next of six tones (#D2453A, #A85A00, #2C7F2A, #0B7C80, #2B6FD0, #7B4BC4) for its stroke, its chip and its progress dot, always with white letters. Hints are `starYellow`.
  - *Daily challenge (`dawn`, `optionTones`)*: a sunrise, amber (#FFB84D) with a pale sun; violet (#35214F) with an ember sun in dark mode. The sun climbs when the answer is right. Options A to D are blue, purple, teal and amber; the verdict is `answerRight` (#23813A) or `answerWrong` (#C93A33), always with a check or a cross besides the color. The streak flame is `flameOuter` and `flameInner`.
  - *Sound*: `GameSound` lists every effect (`assets/sounds/`, one marimba and bells family). Play them through `GameFeel`, which follows the member's settings: effects and vibration start on, music starts off. A sequence uses `GameFeel.solo`, so only one sound is heard at a time. A mistake sounds soft, never punishing.
  - *Motion*: letters jump, words fly to their chip, the grid ripples at the end. With reduced motion everything lands in place at once.
- **Word search stars (`starYellow`)**: #F2B705 for every star won in the word search (the star icons and the ★ inside texts), in light and dark mode. Stars not yet won stay `outline`.
- **Chat bubbles**: your own messages sit on `primaryContainer` (a soft green), others' on `surfaceContainer`; both use `onSurface` text, so formatting, polls and quotes read the same in either. This is the one place green fills a surface without being a selected state.
- **Chat avatars**: beside others' messages, and for the other person of a one-to-one chat in the chats list, the avatar is filled with the person's own color (from the API) and its initials are white or black, whichever contrasts better (`ThemeData.estimateBrightnessForColor`). It sits level with the bottom of the bubble; the name goes above and the time below, both aligned with the bubble. Everywhere else avatars stay neutral (`surfaceContainer` + `onSurface`).
- **Podium medals (`medalTone`)**: the daily challenge and word search rankings paint their first three places gold (ring `medalGold` #E0B23A, fill `medalGoldSoft` #FDF3D0, text `medalGoldInk` #7A5500), silver (#A8B0BB, #EEF0F3, #4B5563) and bronze (#C98A5A, #F8E6D8, #8A4B1F). Each podium avatar sits inside a painted laurel (`PodiumLaurelAvatar`): outer leaves in the ring tone, inner leaves lighter (#F0CF74, #CBD1D9, #E2B591), and 3, 2 or 1 stars of the same tone in the opening, which mark the place and not the stars won. The leaves grow and the stars pop once on opening; with reduced motion they show complete. An empty place has no laurel. These tones color only the podium avatars and laurels, and keep their light values on the painted stages (`onScene`); elsewhere in dark mode the fill is the ring at 18% alpha and the text is the ring. The member's own row is filled with the color of the game (`podiumViolet`, `podiumBlue`).
- **Friend challenge covers (`friendCover`)**: members pick one of six covers for a friend challenge (flame #1F4D2B, star #1D3F73, bible #7A3B0C, crown #4B2A7A, mountain #0F5560, leaf #3D3D3D). Like the verse themes they are user-chosen: they paint the stage of the challenge, its card in the list and its main button, always with white text.
- **League emblems (`leagueTone`, `leagueGold`)**: each weekly-league division has a painted emblem with its own tone, by position, not by name: 1 Semilla (seed, #8A5A2B), 2 Brote (sprout, #3F8F1F), 3 Espiga (wheat, #A8740C), 4 Olivo (olive branch, #5F7A1E), 5 Cedro (cedar, #1F5C3A), 6 Corona (crown, #6D3FC4 with gold #C99A1A). The shape grows with the rank: circle (1–2), shield (3–4), shield with laurel (5), gold laurel and star (6). Divisions not reached yet are drawn grey. Like the statistics charts they keep this palette; they only paint the emblem itself.

**Exception — Statistics:** `widgets/statistics/**`, `member_growth_chart.dart` and `attendance_summary_card.dart` keep their original colors and charts.

Light and dark modes share the same concept. Dark: background #000000, cards #121212, border #262626, text #F5F5F5 / #A8A8A8, active #72DF39 over a 16% tint (#122409).

## Typography
We use **Plus Jakarta Sans** for headings to introduce a modern, friendly geometric character that feels welcoming. Its slightly rounded terminals echo the approachable nature of the community.

**Inter** is utilized for all body copy and UI elements. Its neutral, systematic design ensures that long-form content—such as devotionals or mission reports—is easy to read across all devices. 

For mobile, headlines scale down slightly to prevent excessive line-breaking, while body text remains at 16px to ensure accessibility for all age groups within the congregation.

## Layout & Spacing
The layout follows a **Fluid Grid** philosophy based on an 8px stepping system. 
- **Desktop:** 12-column grid with a 1200px max-width container, 24px gutters, and 80px side margins.
- **Tablet:** 8-column grid with 24px gutters and 40px margins.
- **Mobile:** 4-column grid with 16px gutters and 16px margins.

Spacing should be generous between major sections (`lg` or `xl`) to create a sense of calm. Content blocks should use `md` (24px) for internal padding to maintain a structured, professional appearance.

## Elevation & Depth
Flat. No colored shadows and no gradients (except black scrims over photos for legibility, and the statistics exception).
1. **Level 0 (Base):** White (#FFFFFF).
2. **Level 1 (Cards/Containers):** White with a 1px #EFEFEF border, elevation 0.
3. **Floating actions:** Solid ink (#262626) with a white icon and a very soft neutral shadow.

## Shapes
The shape language is **Rounded**. This mirrors the friendly, inclusive nature of the church. 
- Standard UI components (Buttons, Inputs) use a **0.5rem (8px)** radius.
- Larger containers like Cards or Image Wrappers use **1rem (16px)** to soften the visual impact of the grid.
- Full pills are reserved for decorative tags or "Join Us" badges to create a distinct visual "pop" against the more structured grid.

## Components
- **Bottom navigation:** White, 0.5px #DBDBDB top border, no shadow. Inactive tab: outline icon + label in Text Primary. Active tab: filled icon + label in Primary Green over an Active Fill pill. Center "Registro" action: solid ink circle with an inverted icon.
- **Buttons (48px, 12px radius):** Primary = Active Fill background + Primary Green text. Secondary = transparent with 1px Divider border and Text Primary label. Destructive = Error text (Error Fill background only when it is the main action).
- **Cards:** White, 1px Border, 16px radius, 16–24px padding, no shadow.
- **App bar:** White, elevation 0, Text Primary title and icons, 1px Border bottom line.
- **Input fields:** Surface Muted fill, no border at rest, 1.5px Primary Green border on focus.
- **Tabs, chips, filters, segmented controls:** Inactive = Surface Muted / transparent with Text Primary; selected = Active Fill + Primary Green.
- **Status badges:** positive/completed = Active Fill + Primary Green; error/cancelled = Error Fill + Error; any other state = Surface Muted + Text Secondary.
- **Icons:** Outline style in Text Primary. Decorative per-feature colors are not used.
- **Lists:** Borderless rows with 1px Border separators, 16px vertical padding and chevrons for navigation.
- **Progress bars:** Primary Green track on a Surface Muted base.
