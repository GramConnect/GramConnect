---
name: "GramConnect Civic Design System"
description: "A calm, high-contrast Material 3-inspired design system for rural village-to-Panchayat communication, built for clarity, accessibility, and multi-language readiness."
---

## Overview

GramConnect is a verified Panchayat-to-community communication platform designed for rural residents and village administrators with varying levels of smartphone experience. The visual language is **calm, trustworthy, friendly, and official without feeling bureaucratic**.

We use a **Material 3-inspired light-first** approach built around a grounded civic forest green primary palette, generous whitespace, large touch targets (minimum `48px` height), and clear visual hierarchy. Every notice card, category shortcut, and action button prioritizes scannability, high contrast, and plain-language labels so users can find and act on essential village information—especially urgent health, water, electricity, or emergency alerts—with minimal cognitive load. The layout and typography are structured to accommodate longer regional-language strings (such as Hindi and other Indian languages) without clipping or wrapping awkwardly.

## Colors

The palette anchors on a deep Civic Forest Green (`#005235`) primary that conveys public-service trust, agricultural roots, and community stability, paired with soft botanical-tinted neutral surfaces (`#F7FAF5` background and `#FFFFFF` elevated cards) that reduce glare on budget smartphone screens.

- **Primary & Verified Trust:** Deep Civic Green (`primary`) signals official Panchayat actions, verified badges, and active navigation states.
- **Secondary:** Muted Sage (`secondary`) supports calm secondary actions, category chips, and neutral metadata.
- **Semantic Status & Priority:**
  - **Normal:** Uses `surface-container` and `on-surface-variant` for calm everyday notices.
  - **Important:** Uses warm Amber (`warning` / `warning-container`) to draw attention without causing panic.
  - **Emergency:** Uses high-contrast Crimson (`error` / `error-container`) paired with warning icons and clear labels.
  - **Verified / Published:** Uses `success` / `success-container` for Panchayat verification seals and delivery confirmations.

```yaml
colors:
  warning: "#B45309"
  on-warning: "#FFFFFF"
  warning-container: "#FEF3C7"
  on-warning-container: "#78350F"
  success: "#15803D"
  on-success: "#FFFFFF"
  success-container: "#DCFCE7"
  on-success-container: "#14532D"
  info: "#0369A1"
  on-info: "#FFFFFF"
  info-container: "#E0F2FE"
  on-info-container: "#0C4A6E"
  light:
    primary: "#005235"
    on-primary: "#FFFFFF"
    primary-container: "#1B6B4A"
    on-primary-container: "#9CE9BF"
    secondary: "#496455"
    on-secondary: "#FFFFFF"
    secondary-container: "#C8E7D3"
    on-secondary-container: "#1B3628"
    tertiary: "#753134"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#92484A"
    on-tertiary-container: "#FFCCCC"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F7FAF5"
    on-background: "#181D1A"
    surface: "#F7FAF5"
    surface-dim: "#D7DBD6"
    surface-bright: "#F7FAF5"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F1F5EF"
    surface-container: "#EBEFEA"
    surface-container-high: "#E6E9E4"
    surface-container-highest: "#E0E3DE"
    on-surface: "#181D1A"
    surface-variant: "#DBE5DC"
    on-surface-variant: "#3F4943"
    outline: "#6F7A72"
    outline-variant: "#BFC9C0"
    inverse-surface: "#2D312E"
    inverse-on-surface: "#EEF2ED"
    inverse-primary: "#8AD6AE"
  dark:
    primary: "#8AD6AE"
    on-primary: "#003823"
    primary-container: "#1B6B4A"
    on-primary-container: "#9CE9BF"
    secondary: "#AFCEBA"
    on-secondary: "#1B3628"
    secondary-container: "#344F40"
    on-secondary-container: "#CBEAD6"
    tertiary: "#FFB3B3"
    on-tertiary: "#581B1F"
    tertiary-container: "#92484A"
    on-tertiary-container: "#FFCCCC"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#101412"
    on-background: "#E0E3DE"
    surface: "#101412"
    surface-dim: "#101412"
    surface-bright: "#363A37"
    surface-container-lowest: "#0B0F0D"
    surface-container-low: "#181D1A"
    surface-container: "#1C211E"
    surface-container-high: "#272B28"
    surface-container-highest: "#323633"
    on-surface: "#E0E3DE"
    surface-variant: "#3F4943"
    on-surface-variant: "#BFC9C0"
    outline: "#89938B"
    outline-variant: "#3F4943"
    inverse-surface: "#E0E3DE"
    inverse-on-surface: "#2D312E"
    inverse-primary: "#1B6B4A"
```

## Typography

We pair **Afacad Flux** for headings and display titles with **Instrument Sans** for body copy, form labels, and navigation. Both typefaces feature open counters, generous x-height, and clear character differentiation—essential for readability in bright outdoor sunlight and on lower-DPI Android screens. **Spline Sans Mono** is reserved for OTP digits, notice reference numbers, and tabular timestamps.

Minimum readable body size is `15px` (`body-md`), and primary notice descriptions use `16px` (`body-lg`) with `24px` line height. All labels avoid tight uppercase tracking so regional-language translations (Devanagari and other scripts) remain crisp and legible.

```yaml
typography:
  display-lg:
    fontFamily: "Afacad Flux"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Afacad Flux"
    fontSize: 30px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Afacad Flux"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Afacad Flux"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Afacad Flux"
    fontSize: 19px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Instrument Sans"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
  mono-md:
    fontFamily: "Spline Sans Mono"
    fontSize: 15px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0.5px
```

## Layout & Spacing

The mobile layout follows a **single-column Fluid Grid** (`390px` reference viewport) with `16px` (`page-margin`) horizontal outer padding and generous vertical breathing room (`16px` to `24px` between sections). Multi-item shortcuts such as Category tiles use a `2-column` or `3-column` CSS Grid with `12px`–`16px` gutters so every tap target remains large (`>= 48px` height, `>= 100px` card width) and never crowds text.

Touch targets for all buttons, list rows, bottom navigation items, and toggle switches maintain at least `48px` height. Bottom navigation bars sit fixed at the bottom with `80px` height and matching `pb-24` clearance on `<main>` content.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy is conveyed primarily through **tonal surface layering** rather than heavy drop shadows:
- The page canvas sits on `surface` (`#F7FAF5`).
- Primary interactive cards (notices, dashboard stats, forms) sit on `surface-container-lowest` (`#FFFFFF`) with a subtle `1px` `outline-variant` border (`#BFC9C0`) and `shadow-sm` for crisp separation in bright outdoor conditions.
- Secondary groupings, search bars, and inactive category pills sit on `surface-container-low` (`#F1F5EF`) or `surface-container` (`#EBEFEA`).
- **Do not** use heavy ambient shadows, glassmorphism (`backdrop-blur`), or decorative gradients.

## Shapes

Cards, inputs, and buttons use friendly, approachable Material 3 rounded corners. Cards use `lg` (`16px`), input fields and buttons use `md` (`12px`), and status/priority chips use `full` (`9999px`) pill shapes so they are immediately distinguishable from clickable cards.

```yaml
rounded:
  sm: 6px
  DEFAULT: 10px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion is restrained, predictable, and accessible. Interactive controls provide immediate `100ms` color and scale feedback on press, while view transitions settle smoothly within `220ms`. Nothing loops, pulses decoratively, or animates layout geometry. All transitions respect `prefers-reduced-motion`.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Warm, clear, respectful, and plain-spoken. Write as a helpful Panchayat representative speaking directly to a neighbour (e.g., *"Water supply will be off tomorrow from 10 AM to 2 PM for tank cleaning"* rather than *"Municipal water distribution suspension notice"*).
- **Capitalisation:** Sentence case for headings, buttons, and form labels; Title Case only for official entity names (e.g., *GramConnect*, *Rampur Gram Panchayat*).
- **Terminology:** Use consistent terms across all screens: *Notice* (not *Post* or *Memo*), *Panchayat* (not *Admin Board*), *Village* (not *Zone*), *Verified by Panchayat* (for official seal).
- **Button labels:** Use clear verb phrases naming the outcome (*"Publish Notice"*, *"Verify & Continue"*, *"Save Preferences"*, *"View All Notices"*), never generic *"OK"* or *"Submit"*.
- **Dates & numbers:** Use clear local formats like `22 Nov 2026` and `10:30 AM` with `tabular-nums`.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html`: `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html`: `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html`: `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html`: `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html`: `typography-display`, `typography-body`, `typography-label`
