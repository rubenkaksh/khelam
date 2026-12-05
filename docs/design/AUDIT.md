# Khelam UI audit (Android, Material 3)

Date: 2026-11-02 · Method: `impeccable` audit.native.md, scored against android.md + craft-floor.md, judged by PRODUCT.md principles.
Executable fixes: [`POLISH-TASKS.md`](POLISH-TASKS.md).

## How this audit was done (read first)

- **I audited the source code, not screenshots.** The only screenshots (`docs/screenshots/booking-calendar/*.png`, 2026-08-07 to 08-12) come from the **iOS simulator** and show an **older UI**: a dropdown turf picker with a RIGHT OVERFLOW stripe, and a timeline rail with "+ Available" cards on a blue seed palette. None of that is in the code now. Fresh `adb` captures are needed (android.md, "Verifying the build"). Do them in light and dark, at font scale 1.0 and 1.3.
- **I computed contrast with the WCAG 2.x relative-luminance formula.** Light-scheme slots that the theme does not set explicitly (`secondaryContainer`, `surfaceContainer*`, `outlineVariant`, `tertiary`) and the whole dark scheme are **tone-generated from seed `#097339`** (Material Color Utilities, tonal-spot, 2021 spec, the same algorithm as Flutter's `ColorScheme.fromSeed`). Flutter's output can differ from these values by ±1 tone.
- **Blocker:** `flutter pub get` fails on this branch: `khelam` pins `intl ^0.19.0`, while `commons` (path) → `material_ui ^1.8.0` needs `intl ^0.20.2`. Until that is fixed, `flutter analyze` and `flutter test` cannot run, and no polish task can be verified.
- **PRODUCT.md has drifted from the code.** It describes a "Confirmed" badge, dashed "+ Available" cards, `lib/ui/common/` and `AppComponentThemes`. None of these exist. Shared widgets live in the `commons` package (`~/projects/infra/commons`), and component themes come from `commons` `ComponentThemes`.

## Audit health score

| # | Dimension | Score | Key finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 1 | Date chips have no semantics. Secondary text fails AA (3.74:1). Revenue is invisible (1.00:1). The date strip clips at large font. |
| 2 | Performance | 3 | Fine for 16 slots. The turf cover image is decoded at full size for a 96dp thumbnail. |
| 3 | Appearance & theming | 2 | Tokens exist but `secondary = #FFFFFF`. Widgets branch on `isDark` and read `AppPalette` directly. Dark mode skips the config layers. |
| 4 | Platform conformance | 3 | Mostly Material. Exceptions: a GestureDetector chip with no ripple, a pseudo-chip label, and the HTTP inspector bubble showing in every build. |
| 5 | Adaptivity | 2 | The fixed-height strip (above 1.3×) and `Row`+`Spacer` cards (at large scale) overflow. Continue sits under the gesture bar. No tablet layout. |
| **Total** | | **11/20** | **Acceptable: significant work needed** |

**Platform conformance verdict: pass, with defects.** A fluent Android user would recognise this as a Material 3 app: Material buttons, cards, bottom sheet, app bar and system Back. Three things break that trust: the date chips give no ripple or TalkBack feedback, a static "All Day" pill looks tappable, and an HTTP-inspector bubble floats over the schedule in every build.

## Executive summary

- Findings: **P0: 1 · P1: 10 · P2: 10 · P3: 5** (26)
- Top issues:
  1. Revenue, the day's key money figure, renders white on white.
  2. Secondary text, error text and control borders fail WCAG AA across the palette.
  3. Date chips and slot cards are hard or impossible to use with TalkBack and at large font sizes.
  4. A failed booking is silent, so the operator gets no feedback on the one write action.
  5. Day stats sit below 16 cards, under a "Today's Stats" title that is wrong for any other date.
- Next: fix the dependency blocker, run the token and theme tasks (T01–T03), then the widget tasks in parallel (POLISH-TASKS.md).

## Contrast table (computed)

| Pair (fg on bg) | Where | Now | Needs | Proposed | New |
|---|---|---|---|---|---|
| `secondary #FFFFFF` on card `#FFFFFF` | Revenue value | **1.00** | 3.0 (large) | value → `onSurface #1A1A1A`; `secondary` → `#506352` | 17.40 / 6.47 |
| `onSurfaceVariant #6B7280` on `secondaryContainer #D3E8D2` | Booked card time | **3.74** | 4.5 | `onSurfaceVariant` → `#4B5563` (booked time uses `onSecondaryContainer #394B3B`) | 5.85 / 7.24 |
| `#6B7280` on chip `surfaceContainerHighest #DFE4DC` | Weekday label (11sp) | **3.75** | 4.5 | `#4B5563` | 5.85 |
| `#6B7280` on available fill `#EDEEEE` (0x6DDEDEDE over #F9FAFA) | (any secondary text on the available card) | **4.16** | 4.5 | card → `surface`; text `#4B5563` | 7.56 |
| `#6B7280` on `#FFFFFF` / `#F9FAFA` | Addresses, body text | 4.83 / 4.62 | 4.5 | `#4B5563` | 7.56 / 7.2 |
| `error #D9534F` on `#F9FAFA` | Register error text | **3.79** | 4.5 | `error` → `#B42318` | 6.57 (on white) |
| `onError #FFFFFF` on `error #D9534F` | Error buttons/badges | **3.96** | 4.5 | `#B42318` | 6.57 |
| `onErrorContainer #D9534F` on `#FDEAEA` | Error containers | **3.42** | 4.5 | `#8C1D18` | 7.87 |
| `outline #E5E7EB` on `#FFFFFF` | OutlinedButton border, unchecked radio, input borders | **1.24** | 3.0 (non-text) | `outline` → `#737A84`; keep `#E5E7EB` as explicit `outlineVariant` (decorative) | 4.33 |
| `outline #E5E7EB` on `surfaceContainerLow #F1F5ED` | Unchecked turf radio icon | **1.12** | 3.0 | `#737A84` | 3.93 |
| `primary #097339` on `#D3E8D2` | "Booked" / "by Name" | 4.61 | 4.5 | keep | 4.61 |
| `onPrimary #FFFFFF` on `primary #097339` | Filled buttons, selected chip | 5.96 | 4.5 | keep | 5.96 |
| dark `primary #99D4A3` on `secondaryContainer #394B3B` | Booked card (dark, after fix) | n/a | 4.5 | n/a | 5.48 |
| dark `onSurfaceVariant #C1C9BF` on `surfaceContainerHighest #313631` | Dark chips/cards | 7.27 | 4.5 | keep | 7.27 |

## Detailed findings

### P0: blocking

**[P0-1] Revenue value is invisible (white on white)**
- Location: `lib/features/booking/widgets/day_stats_section.dart:37`; root cause `lib/ui/core/theme/app_palette.dart:24` (`secondary = 0xFFFFFFFF`)
- Category: accessibility/theming. Impact: an operator cannot read the day's revenue, which is one of the two headline numbers the product exists to show. The 1.00:1 contrast holds in light mode for every user, not only those with low vision. `secondary` being white also corrupts any Material component that uses the `secondary` role.
- Fix: StatCard `valueColor: colors.onSurface`. Set palette `secondary #506352` / `onSecondary #FFFFFF` (the seed's generated tone-40 secondary, 6.47:1 on white). Tasks T01, T08.

### P1: major

**[P1-1] Palette fails WCAG AA for secondary text, error text and control boundaries.** `app_palette.dart:31,32,35,36`. See the contrast table. `onSurfaceVariant` is used by date-chip weekdays, booked-card times and addresses. `outline` is the border of every OutlinedButton ("Book Now") and of the unchecked radio. Fix: new hex values; add explicit `outlineVariant`, `secondaryContainer` and `onSecondaryContainer` so they stop drifting with the seed. T01, T02.

**[P1-2] Date chips are invisible to TalkBack and have no touch feedback.** `date_chip.dart:21-53`: a `GestureDetector` with no `Semantics`, no ripple and no focus highlight. TalkBack reads "Mon", "10" as two separate items with no button role, no selected state and no "today" cue. Fix: `Semantics(button, selected, label: "Today, Monday 2 November")` + `Material`/`InkWell`. T04.

**[P1-3] The date strip clips at large font sizes.** `date_strip.dart:20` uses a fixed `height: 84`. Required height = 40 × scale (labelSmall 16 + titleMedium 24 line heights) + 4 gap + 20 chip padding + 8 list padding = 40s + 32, which exceeds 84 above scale 1.3. Android allows up to 2.0, which needs 112dp. Fix: `height: 44 + textScaler.scale(40)` (84 at 1.0, unchanged). T05.

**[P1-4] Slot card rows overflow at large font or with long names.** `available_slot_card.dart:38-49` and `booked_slot_card.dart:56-85` use `Row` + `Spacer` with unconstrained `Text`s and a titleLarge (22sp) name. At 2.0 scale on a 360dp phone this gives a RenderFlex overflow. Fix: `Expanded`/`Flexible` with wrap/ellipsis. T06, T07.

**[P1-5] A failed booking is silent.** `schedule_cubit.dart:176-189` sets `errorMessage`, but `schedule_view.dart:90-91` renders errors only when `slots.isEmpty`, so after Confirm nothing visibly happens. There is also no success confirmation. Fix: `BlocListener` → SnackBar for errors with slots on screen, plus a "Slot booked" SnackBar. T12.

**[P1-6] Day stats are below the fold and mislabelled.** `schedule_view.dart:139` renders stats after up to 16 cards (07:00–22:00). `day_stats_section.dart:19` always says "Today's Stats", even when Thursday is selected. This violates Principle 1 (glanceability) and misleads about state. Fix: move stats under the turf header and retitle them "Day summary". T08, T12.

**[P1-7] Tap-to-call has no visible affordance.** `booked_slot_card.dart:42-52`: tapping a booked card launches the phone dialer, but nothing (no icon, no hint, no semantics) tells the operator this will happen. Fix: trailing `Icons.call` when a contact exists, plus a semantic hint "Call <name>". T07.

**[P1-8] Slot cards are not one TalkBack unit.** `available_slot_card.dart:33-48`: both the card `InkWell` and the nested "Book Now" button fire the same action, so TalkBack stops twice and the slot status is never announced as one phrase. Same for the booked card. Fix: an outer `Semantics(excludeSemantics, label: "Available, 7:00 AM – 8:00 AM", onTap)`. T06, T07.

**[P1-9] The HTTP inspector bubble shows in every build.** `main.dart:19-21` sets `showFloatingBubble: true` unconditionally. The bubble covers slot cards (visible in the 08-07 screenshot) and exposes network logs in release builds. Fix: `showFloatingBubble: kDebugMode`. T14.

**[P1-10] The Continue button sits under the gesture navigation bar.** `turf_selection_view.dart:88-96`: the bottom `Padding` has no bottom inset. On Flutter 3.47 / targetSdk 35+, edge-to-edge is enforced, so the button sits behind the gesture handle. Fix: wrap it in `SafeArea(top: false)`. T13.

### P2: minor

**[P2-1] Widgets bypass tokens.** `available_slot_card.dart:17,30-32` reads `AppPalette.cardBackground` (a translucent `0x6DDEDEDE`) and branches on `isDark`. `booked_slot_card.dart:31,41` branches on `isDark` too. Fix: use role colours only (`surface`/`outlineVariant` for available, `secondaryContainer` for booked). T06, T07.

**[P2-2] Booked vs available relies on colour and text weight only, with uneven rhythm.** Booked cards use `vertical: 24` padding (≈96dp) and available cards use `vertical: 8` (≈64dp). Times use `onSurfaceVariant` in one card and `onSurface` in the other, so the column the eye scans changes colour. Fix: identical 12dp padding; the same time style with tabular figures; a leading status icon (`event_available_outlined` / `event_busy`); and an outlined-elevated vs filled-flat card shape. Status then reads from shape, icon and text, not colour (Principle 2). T06, T07.

**[P2-3] The global `labelLarge` colour is `onPrimary` (white).** `app_theme.dart:118-122`. Any `Text(style: labelLarge)` without its own colour renders white on white. It is latent today: `turf_selection_view.dart:170` overrides it, and the skeleton at `booking_timeline.dart:115` is never painted. Fix: `c.onSurface`, since buttons set their own foreground. T02.

**[P2-4] Buttons fall below the M3 size and use body text.** `app_theme.dart:144-197`: `minimumSize: Size(0,0)` with 8dp vertical padding gives ≈35dp visual height, under the M3 40dp minimum. The label is `bodyMedium` 13sp w400. The hit area is still padded to 48dp by `materialTapTargetSize.padded`. Fix: `Size(64, 40)`, padding 10/24, labelLarge 14sp w600. T02.

**[P2-5] "All Day" looks like a chip but does nothing.** `turf_header.dart:71-81` draws a pill container with no action. Fix: plain label text. T09.

**[P2-6] Booking in progress causes a layout jump.** `schedule_view.dart:104-108` inserts a skeleton card above the timeline while `isLoading && slots.isNotEmpty`, which pushes every card down. Fix: a 4dp `LinearProgressIndicator` slot that is always reserved under the date strip. T12.

**[P2-7] No pull-to-refresh on the schedule.** An operator on site cannot re-sync without changing dates. Fix: `RefreshIndicator`. T12.

**[P2-8] Turf card selection is not announced, and the image is decoded at full size.** `turf_selection_view.dart:118-208` has no `selected` semantics. `Image.network` at `:239` has no `cacheWidth`. Fix: T13.

**[P2-9] The register error is neither announced nor styled from the theme.** `register_view.dart:138-143` uses a raw `TextStyle(color: error)` and no `liveRegion`. Fix: T16.

**[P2-10] Copy talks to the wrong audience.** `home_view.dart:42` says "Book turf slots for your team.", but users are turf operators. `booked_slot_card.dart:30` shows "by N/A" when the name is missing. Fix: T15, T07.

### P3: polish

- **[P3-1]** The confirmation sheet shows `07:00 AM` (`hh:mm a`, `booking_confirmation_sheet.dart:76`) while cards show `7:00 AM`. Fix: reuse `slotTimeRange`. T11.
- **[P3-2]** There are no spacing or radius tokens: 4/8/10/12/16/20/24 and radii 12/16/24/100 are hard-coded across widgets. Fix: add `app_tokens.dart` (T03) and adopt it in each touched widget.
- **[P3-3]** The date chip animation ignores the system "Remove animations" setting and uses a linear curve. Fix: T04.
- **[P3-4]** Copy uses Title Case ("Book Now", "Select Turf", "Confirm Booking"), while Material uses sentence case. **Deferred:** the strings are asserted in 6 test files; batch it later with the tests.
- **[P3-5]** Logout is a one-tap app-bar action with no confirmation (`schedule_view.dart:52`, a "testing aid"). Move it to an overflow menu or add a confirm dialog before release. This is not tasked, because it needs a product decision.

## Patterns and systemic issues

- **Palette roles are misused at the source.** A white `secondary`, a near-invisible `outline` and a low-contrast `onSurfaceVariant` cause most of the contrast failures. Fixing `app_palette.dart` repairs about 8 call sites at once (Principle 5).
- **Widgets theme themselves.** Several widgets branch on `isDark` and read `AppPalette` directly instead of resolving roles, and dark mode skips the config component layers (`app_theme.dart:42-51`). Buttons and cards therefore differ in shape and size between themes. Dark parity is not tasked: it needs a decision on dark card elevation and tonal surfaces.
- **No semantics strategy.** Not one `Semantics` widget exists in `lib/`. Every custom tappable composite needs one merged node.
- **Fixed sizes vs font scale.** Fixed heights and `Row`+`Spacer` with no `Expanded` appear across the schedule.

## Out of scope here: `commons` follow-ups (separate repo, needs the consumer check in khelam + forkable)

- `ErrorView` (`commons/lib/src/widgets/feedback.dart:60-82`): uses `ElevatedButton` for Retry where M3 wants `FilledButton.tonal`; the icon has no colour role (should be `colorScheme.error`); the message has no `liveRegion`.
- `EmptyView`: the 48dp icon should be `ExcludeSemantics` and coloured `onSurfaceVariant`.
- `StatCard`: should merge label and value into one semantics node (khelam wraps it for now, T08).
- `SectionHeader`: the title should carry `Semantics(header: true)`.

## What is already good: keep it

- Loading renders a **content-shaped skeleton in the content slot**, so the date strip and header stay put (`schedule_view.dart:88-89`). No spinner swaps.
- Error and empty states exist in the same slot, and error has Retry.
- Booked vs available already differ by **text** ("Booked by X" vs a "Book Now" button), not colour alone. The tasks build on this; nothing needs to be invented.
- Typography goes through `textTheme` roles (sp units, so it follows the system font size). There are no hand-picked pixel fonts.
- Primary green `#097339` passes everywhere it is used (5.96:1 with white, 4.61:1 on the booked tint).
- The dark scheme is seeded from the same brand colour, so dark is first-class rather than an inversion.
- The guest → login → back-to-slot redirect keeps the operator's place.
- `ListView` with null padding picks up system insets on the schedule automatically.

## Recommended commands (priority order)

1. **[P0/P1] `/impeccable colorize`**: palette roles (T01–T02).
2. **[P1] `/impeccable harden`**: semantics, font-scale overflow, insets, silent errors (T04–T07, T12–T14).
3. **[P1] `/impeccable layout`**: move stats above the fold, unify card rhythm (T08, T12).
4. **[P2] `/impeccable clarify`**: copy fixes (T07, T09, T15, T16).
5. **[P3] `/impeccable animate`**: reduce-motion handling on chips (T04).
6. **`/impeccable polish`**: final pass with fresh adb screenshots (light/dark × font 1.0/1.3).
