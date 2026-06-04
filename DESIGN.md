---
name: Lumina Faith
colors:
  surface: '#f8f9fa'
  surface-dim: '#d9dadb'
  surface-bright: '#f8f9fa'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f3f4f5'
  surface-container: '#edeeef'
  surface-container-high: '#e7e8e9'
  surface-container-highest: '#e1e3e4'
  on-surface: '#191c1d'
  on-surface-variant: '#3f4a37'
  inverse-surface: '#2e3132'
  inverse-on-surface: '#f0f1f2'
  outline: '#6f7b65'
  outline-variant: '#becbb2'
  surface-tint: '#2a6c00'
  primary: '#2a6c00'
  on-primary: '#ffffff'
  primary-container: '#4db806'
  on-primary-container: '#164100'
  inverse-primary: '#72df39'
  secondary: '#5f5e5e'
  on-secondary: '#ffffff'
  secondary-container: '#e4e2e1'
  on-secondary-container: '#656464'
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
  background: '#f8f9fa'
  on-background: '#191c1d'
  surface-variant: '#e1e3e4'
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
The palette is derived directly from the institutional identity.
- **Primary Green (#4DB806):** Used for calls to action, active states, and highlighting key spiritual messages. It represents life and growth.
- **Deep Charcoal (#333333):** Used for primary headings and body text to ensure maximum readability and a professional tone.
- **Muted Slate (#767676):** Used for secondary information, meta-data, and iconography.
- **Surface White (#FFFFFF) & Cloud (#F8F9FA):** These provide the foundation for a clean, light-filled layout.

The color mode is strictly **light** to maintain a sense of openness and "daylight," though the dark grays provide enough contrast for high-accessibility standards.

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
This design system uses **Tonal Layers** and **Low-Contrast Outlines** rather than heavy shadows. 

Hierarchy is established through subtle background shifts:
1. **Level 0 (Base):** Pure White (#FFFFFF).
2. **Level 1 (Cards/Containers):** Cloud (#F8F9FA) with a 1px border in #E0E0E0.
3. **Level 2 (Interactive):** When hovered, elements may gain a very soft, diffused ambient shadow (10% opacity of the secondary color) to indicate "lift."

This approach keeps the interface light and prevents it from feeling digitally "heavy," reflecting a spirit of simplicity.

## Shapes
The shape language is **Rounded**. This mirrors the friendly, inclusive nature of the church. 
- Standard UI components (Buttons, Inputs) use a **0.5rem (8px)** radius.
- Larger containers like Cards or Image Wrappers use **1rem (16px)** to soften the visual impact of the grid.
- Full pills are reserved for decorative tags or "Join Us" badges to create a distinct visual "pop" against the more structured grid.

## Components
- **Buttons:** Primary buttons use a solid Green (#4DB806) background with White text. Secondary buttons use a transparent background with a 2px Green border. All buttons have a height of 48px for touch-friendliness.
- **Cards:** Cards should have a 1px soft gray border and 24px internal padding. They are used for event listings, news, and ministry descriptions.
- **Input Fields:** Use a light gray background (#F8F9FA) with a 1px bottom-border that turns Primary Green on focus.
- **Chips/Tags:** Used for categorizing ministries (e.g., "Youth," "Missions"). These use the Primary Green at 10% opacity with Green text for a subtle, modern look.
- **Lists:** Clean, borderless lists with 16px vertical padding and chevron indicators for navigation items.
- **Ministry Progress Bars:** For mission-based fundraising or goal tracking, use a thick Green track on a light gray base to show "Action" in progress.