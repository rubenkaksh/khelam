# Khelam polish tasks (executable brief)

Source: [`AUDIT.md`](AUDIT.md) (2026-11-02). Each task runs cold: one agent, one file (or the named file + its test), no design judgement needed.

---

## Shared preamble (applies to every task; include it verbatim in each dispatch)

**Repo root:** `/Users/rubenk/projects/sandbox/workspaces/khel-service/khelam`

**Precondition (blocker, 2026-11-02):** `rtk proxy flutter pub get` must succeed. On this branch it fails (`intl ^0.19.0` in khelam vs `intl ^0.20.2` required by `commons` → `material_ui`). If it still fails, **STOP and report it. Do not edit `pubspec.yaml`/`pubspec.lock`.** Fixing that is a separate, owner-decided task.

**Design tokens to use (after T01–T03 land):**
- Colours: only `Theme.of(context).colorScheme.<role>`. Roles in play: `primary`, `onPrimary`, `surface`, `onSurface`, `onSurfaceVariant`, `secondaryContainer`, `onSecondaryContainer`, `surfaceContainerHighest`, `outline` (control borders, ≥3:1), `outlineVariant` (decorative borders), `error`.
- Spacing: `AppSpacing.xs 4 · sm 8 · md 12 · lg 16 · xl 24` from `package:khelam/ui/core/theme/app_tokens.dart`.
- Radii: `AppRadii.sm 8 · md 12 · lg 16 · xl 24 · pill 100` (same file).
- Text: `Theme.of(context).textTheme.<role>`, never a raw `TextStyle(fontSize: …)`.

**Do**
- Change only the file(s) named in your task.
- Keep strict null-safety style: explicit types on locals (`final ColorScheme colors = …`), `case final T x` patterns as already used, no `!` on nullable values.
- Keep public class names, constructor parameters and their order exactly as they are.
- Keep every user-visible string unless the task says to change it (tests assert them).

**Don't**
- No hardcoded colours: no `Color(0x…)`, `Colors.*` or `AppPalette.*` in widget files. Only `app_palette.dart`/`app_theme.dart` may hold hex.
- Don't branch on `Brightness`/`isDark` in widgets.
- Don't touch other files, rename public APIs, add packages, or edit `commons`.
- Don't write `docs/sessions/` files (subagents are forbidden to); report back instead.

**Verification (every task)**
1. `rtk proxy flutter analyze <each touched file>`: no new issues.
2. `rtk proxy flutter test`: the full suite passes. If a test you were not told to edit fails, **stop and report the failing test name. Do not edit it.**
3. Run the task's own acceptance check.

**Engine tiers:** `junior` = hunter/Haiku-class (snippet-driven, mechanical). `sonnet` = needs state/flow judgement.

---

## Dependency waves

| Wave | Tasks (parallel within a wave) | Needs |
|---|---|---|
| A | T01, T03, T14, T15 | precondition only |
| B | T02 | T01 |
| C | T04, T05, T06, T07, T08, T09, T10, T11, T13, T16 (junior) · T12 (sonnet) | T02 + T03 |

After wave C: capture fresh adb screenshots (light/dark × font scale 1.0/1.3) into `docs/screenshots/booking-calendar/`, then run a Sonnet review against AUDIT.md.

---

## T01: Fix palette roles (contrast)

- **Tier:** junior · **Wave:** A · **Fixes:** P0-1, P1-1
- **File:** `lib/ui/core/theme/app_palette.dart`
- **Change:** replace these constant values exactly, and add the three new constants after `outline`:

| Constant | Old | New |
|---|---|---|
| `secondary` | `Color(0xFFFFFFFF)` | `Color(0xFF506352)` |
| `onSecondary` | `Color(0xFF1A1A1A)` | `Color(0xFFFFFFFF)` |
| `onSurfaceVariant` | `Color(0xFF6B7280)` | `Color(0xFF4B5563)` |
| `error` | `Color(0xFFD9534F)` | `Color(0xFFB42318)` |
| `onErrorContainer` | `Color(0xFFD9534F)` | `Color(0xFF8C1D18)` |
| `outline` | `Color(0xFFE5E7EB)` | `Color(0xFF737A84)` |

```dart
  // Contrast audit 2026-11-02 (docs/design/AUDIT.md): explicit slots so the
  // booked-card tint and decorative borders stop drifting with the seed.
  static const Color outlineVariant = Color(0xFFE5E7EB);
  static const Color secondaryContainer = Color(0xFFD3E8D2);
  static const Color onSecondaryContainer = Color(0xFF394B3B);
```
- Leave `cardBackground` in place (T06 removes its last use; deleting it is a later cleanup).
- **Acceptance:** `rtk grep -n "0xFF506352\|0xFF4B5563\|0xFFB42318\|0xFF8C1D18\|0xFF737A84\|outlineVariant\|secondaryContainer" lib/ui/core/theme/app_palette.dart` shows all 8 values. Analyze is clean.

## T02: Wire the new roles into the theme, and fix button sizing and labelLarge

- **Tier:** junior · **Wave:** B (after T01) · **Fixes:** P1-1, P2-3, P2-4
- **File:** `lib/ui/core/app_theme.dart`
- **Changes:**
  1. In `lightColorScheme`, after `outline: AppPalette.outline,` add:
     ```dart
         outlineVariant: AppPalette.outlineVariant,
         secondaryContainer: AppPalette.secondaryContainer,
         onSecondaryContainer: AppPalette.onSecondaryContainer,
     ```
  2. In `_configTextTheme`, `labelLarge`: change `color: c.onPrimary,` → `color: c.onSurface,`.
  3. In each of `_configFilledButton`, `_configElevatedButton` and `_configOutlinedButton`, replace:
     - `minimumSize: Size(0, 0),` → `minimumSize: const Size(64, 40),`
     - `padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),` → `padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),`
     - `textStyle: t.bodyMedium?.copyWith(textBaseline: TextBaseline.alphabetic,),` → `textStyle: t.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),`
  4. Fix the doc comment above `_configFilledButton`: `/// Elevated button:` → `/// Filled button:`.
- **Do not** touch the dark path, `forBrightness`, or the `seed*` getters.
- **Acceptance:** analyze clean, full test suite passes. `rtk grep -n "Size(0, 0)\|c.onPrimary,$" lib/ui/core/app_theme.dart` returns no `Size(0, 0)` and no `labelLarge` line using `onPrimary`.

## T03: Add spacing and radius tokens

- **Tier:** junior · **Wave:** A · **Fixes:** P3-2
- **File (new):** `lib/ui/core/theme/app_tokens.dart`
- **Content (exactly):**
```dart
/// Spacing and shape tokens for khelam (design audit 2026-11-02).
///
/// Use these instead of numeric literals for padding, gaps and corner radii.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 100;
}
```
- **Acceptance:** `rtk proxy flutter analyze lib/ui/core/theme/app_tokens.dart` is clean.

## T04: DateChip semantics, ripple and reduce-motion

- **Tier:** junior · **Wave:** C · **Fixes:** P1-2, P3-3
- **Files:** `lib/features/booking/widgets/date_chip.dart` + new test `test/features/booking/widgets/date_chip_test.dart`
- **Change:** add `import 'package:khelam/ui/core/theme/app_tokens.dart';`. Replace the whole `build` method with the code below (keep the constructor, fields and `_isSameDay`):
```dart
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isToday = _isSameDay(date, DateTime.now());
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final String fullDate = DateFormat('EEEE d MMMM').format(date);

    return Semantics(
      button: true,
      selected: selected,
      label: isToday ? 'Today, $fullDate' : fullDate,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.primary : colors.surfaceContainerHighest,
        animationDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          side: isToday && !selected
              ? BorderSide(color: colors.primary, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  DateFormat('EEE').format(date),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected ? colors.onPrimary : colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  date.day.toString(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: selected ? colors.onPrimary : colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
```
- **New test file content:**
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khelam/features/booking/widgets/date_chip.dart';

void main() {
  testWidgets('DateChip is a selected button labelled with the full date', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    bool tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              height: 84,
              child: DateChip(
                date: DateTime(2030, 1, 7),
                selected: true,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Monday 7 January')),
      containsSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    await tester.tap(find.byType(DateChip));
    expect(tapped, isTrue);
    handle.dispose();
  });
}
```
- **Acceptance:** the new test passes. `rtk grep -n GestureDetector lib/features/booking/widgets/date_chip.dart` returns nothing.

## T05: DateStrip height follows the font scale

- **Tier:** junior · **Wave:** C · **Fixes:** P1-3
- **File:** `lib/features/booking/widgets/date_strip.dart`
- **Change:** `height: 84,` → `height: 44 + MediaQuery.textScalerOf(context).scale(40),` (this is 84 at scale 1.0, so the default look is unchanged). Also `separatorBuilder: (_, __) => const SizedBox(width: 8),`: leave the value as 8 (it already matches `AppSpacing.sm`; no import needed).
- **Acceptance:** analyze clean, suite passes. Optionally pump `DateStrip` inside `MediaQuery(data: const MediaQueryData(textScaler: TextScaler.linear(2.0)), …)` and check that `tester.takeException()` is `null`.

## T06: AvailableSlotCard: role colours, one semantics node, no overflow

- **Tier:** junior · **Wave:** C · **Fixes:** P1-4, P1-8, P2-1, P2-2
- **File:** `lib/features/booking/widgets/available_slot_card.dart` (its test `test/features/booking/widgets/available_slot_card_test.dart` must still pass **unchanged**)
- **Change:** replace the imports and `build` with the code below (keep the class, constructor and fields):
```dart
import 'package:commons/commons.dart';
import 'package:flutter/material.dart';
import 'package:khelam/ui/core/theme/app_tokens.dart';

import '../models/slot.dart';
import 'slot_time_range.dart';
```
```dart
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String range = slotTimeRange(slot);
    return Semantics(
      button: onTap != null,
      label: 'Available, $range',
      hint: onTap == null ? null : 'Book this slot',
      onTap: onTap,
      excludeSemantics: true,
      child: Card(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: BorderSide(
            color: colors.outlineVariant,
            width: 1,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.event_available_outlined,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    range,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.onSurface,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                AppOutlinedButton(text: 'Book Now', onPressed: onTap),
              ],
            ),
          ),
        ),
      ),
    );
  }
```
- **Acceptance:** `rtk grep -n "AppPalette\|isDark\|Spacer" lib/features/booking/widgets/available_slot_card.dart` returns nothing. The existing available_slot_card tests pass unchanged.

## T07: BookedSlotCard: filled card, call affordance, semantics, no "N/A"

- **Tier:** junior · **Wave:** C · **Fixes:** P1-4, P1-7, P1-8, P2-1, P2-2, P2-10
- **Files:** `lib/features/booking/widgets/booked_slot_card.dart` + `test/features/booking/widgets/booked_slot_card_test.dart`
- **Change (widget):** add `import 'package:khelam/ui/core/theme/app_tokens.dart';`. Keep `_callBooker()` as is. Replace `build` with the code below and add the two helpers:
```dart
  /// First word of the customer name, or null when no usable name exists.
  static String? _firstName(String? name) {
    final String trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed.split(' ').first;
  }

  bool get _canCall {
    final String? contact = item.bookedByContact;
    return contact != null && contact.isNotEmpty;
  }

  void _handleTap() {
    // Contact wins (C20 tap-to-call); otherwise the card-level tap.
    if (_canCall) {
      _callBooker();
    } else {
      onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String? firstName = _firstName(item.customerName);
    final String range = slotTimeRange(item.slot);
    final bool canCall = _canCall;
    final bool tappable = canCall || onTap != null;
    return Semantics(
      button: tappable,
      label: firstName == null ? 'Booked, $range' : 'Booked, $range, by $firstName',
      hint: canCall ? 'Call ${firstName ?? 'the booker'}' : null,
      onTap: tappable ? _handleTap : null,
      excludeSemantics: true,
      child: Card(
        elevation: 0,
        color: colors.secondaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: InkWell(
          onTap: _handleTap,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.event_busy,
                  size: 20,
                  color: colors.onSecondaryContainer,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    range,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.onSecondaryContainer,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        'Booked',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.primary,
                        ),
                      ),
                      if (firstName case final String name) ...<Widget>[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'by $name',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (canCall) ...<Widget>[
                  const SizedBox(width: AppSpacing.md),
                  Icon(Icons.call, size: 20, color: colors.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
```
- **Change (test):** in the test `'BookedSlotCard shows N/A when no customer name'`, rename it to `'BookedSlotCard omits the booker line when no customer name'` and replace `expect(find.text('by N/A'), findsOneWidget);` with:
```dart
    expect(find.textContaining('by '), findsNothing);
    expect(find.text('Booked'), findsOneWidget);
```
- **Acceptance:** `rtk grep -n "isDark\|N/A\|Spacer" lib/features/booking/widgets/booked_slot_card.dart` returns nothing. All booked_slot_card tests pass, including the `by Team` and `by United` taps.

## T08: DayStatsSection: readable revenue, honest title, merged semantics

- **Tier:** junior · **Wave:** C · **Fixes:** P0-1, P1-6 (title part)
- **File:** `lib/features/booking/widgets/day_stats_section.dart`
- **Changes:**
  1. Add `import 'package:khelam/ui/core/theme/app_tokens.dart';`.
  2. `const SectionHeader(title: "Today's Stats"),` → `const SectionHeader(title: 'Day summary'),`
  3. Revenue `valueColor: colors.secondary,` → `valueColor: colors.onSurface,`
  4. Wrap each `StatCard` (inside its `Expanded`) in a `Semantics`:
     ```dart
     Expanded(
       child: Semantics(
         label: 'Bookings: ${stats.bookingCount}',
         excludeSemantics: true,
         child: StatCard(/* unchanged */),
       ),
     ),
     ```
     and for revenue `label: 'Revenue: ${stats.revenue.toStringAsFixed(0)} rupees'`.
  5. Literals → tokens: `EdgeInsets.all(16)` → `EdgeInsets.all(AppSpacing.lg)`; both `SizedBox(height: 12)`/`SizedBox(width: 12)` → `AppSpacing.md`.
- **Acceptance:** `rtk grep -n "colors.secondary\|Today's Stats" lib/features/booking/widgets/day_stats_section.dart` returns nothing. Suite passes.

## T09: TurfHeader: drop the fake chip, constrain text

- **Tier:** junior · **Wave:** C · **Fixes:** P2-5, P1-4 (header)
- **File:** `lib/features/booking/widgets/turf_header.dart`
- **Changes:**
  1. Replace the trailing `Container(... child: Text('All Day', ...))` (lines 71-81) with:
     ```dart
               Text(
                 'All day',
                 style: Theme.of(context).textTheme.labelMedium?.copyWith(
                   color: colors.onSurfaceVariant,
                 ),
               ),
     ```
  2. CircleAvatar child text style: `TextStyle(color: colors.onPrimaryContainer)` → `Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.onPrimaryContainer)`, and wrap the whole `CircleAvatar` in `ExcludeSemantics(child: …)`.
  3. Turf name `Text`: add `maxLines: 1, overflow: TextOverflow.ellipsis,`. Address `Text`: add `maxLines: 2, overflow: TextOverflow.ellipsis,`.
  4. The star `Icon(Icons.star_rounded, …)`: add `semanticLabel: 'Rating',`.
  5. The padding `EdgeInsets.symmetric(horizontal: 16, vertical: 8)`: import app_tokens and use `AppSpacing.lg` / `AppSpacing.sm`. `SizedBox(width: 12)` → `AppSpacing.md`, `SizedBox(height: 4)` → `AppSpacing.xs`, `SizedBox(width: 8)` → `AppSpacing.sm`.
- **Acceptance:** `rtk grep -n "All Day\|TextStyle(" lib/features/booking/widgets/turf_header.dart` returns nothing. Suite passes.

## T10: Timeline and skeleton use tokens and match the new cards

- **Tier:** junior · **Wave:** C · **Fixes:** P3-2, P2-2
- **File:** `lib/features/booking/widgets/booking_timeline.dart`
- **Changes:** add `import 'package:khelam/ui/core/theme/app_tokens.dart';`, then:
  - every `EdgeInsets.symmetric(horizontal: 16)` → `EdgeInsets.symmetric(horizontal: AppSpacing.lg)` (2 places)
  - every `SizedBox(height: 8)` → `SizedBox(height: AppSpacing.sm)` (2 places)
  - `_SkeletonSlotCard`: `BorderRadius.circular(12)` → `BorderRadius.circular(AppRadii.md)`; `color: theme.colorScheme.outline,` → `color: theme.colorScheme.outlineVariant,`; `EdgeInsets.symmetric(horizontal: 24, vertical: 12)` → `EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md)`.
  - Do **not** change the placeholder strings `'10:00 AM'` / `'Book Now'` (a test counts them).
- **Acceptance:** analyze clean, `schedule_view_test.dart` passes.

## T11: Confirmation sheet time format matches the cards

- **Tier:** junior · **Wave:** C · **Fixes:** P3-1
- **File:** `lib/features/booking/widgets/booking_confirmation_sheet.dart`
- **Changes:** add `import 'slot_time_range.dart';`. In `build`, delete the three lines that create `timeFormat`, `startTime` and `endTime`, and set `subtitle: slotTimeRange(widget.slot),`. Remove `import 'package:intl/intl.dart';` if analyze reports it unused. Keep `title: 'Confirm Booking'`.
- **Acceptance:** analyze clean (no unused import), `booking_confirmation_sheet_test.dart` passes.

## T12: ScheduleView: stats on top, booking feedback, refresh, no layout jump

- **Tier:** **sonnet** (state and flow wiring) · **Wave:** C · **Fixes:** P1-5, P1-6, P2-6, P2-7
- **File:** `lib/features/booking/views/schedule_view.dart` (do **not** change `schedule_cubit.dart`)
- **Changes:**
  1. `BlocBuilder<ScheduleCubit, ScheduleState>` → `BlocConsumer<ScheduleCubit, ScheduleState>` with:
     ```dart
     listenWhen: (ScheduleState previous, ScheduleState current) =>
         current.errorMessage != null &&
         current.errorMessage != previous.errorMessage &&
         current.slots.isNotEmpty,
     listener: (BuildContext context, ScheduleState state) {
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text(state.errorMessage ?? 'Something went wrong.')),
       );
     },
     ```
     (Errors with an empty list keep using the in-slot `ErrorView`.)
  2. In `onAvailableSlotTap`, `await` the `cubit.bookSlot(...)` call, then:
     ```dart
     if (context.mounted && cubit.state.errorMessage == null) {
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text('Slot booked')),
       );
     }
     ```
  3. Wrap the body `ListView` in a `RefreshIndicator` whose `onRefresh` re-fetches the **current** date and turf:
     ```dart
     onRefresh: () {
       final ScheduleCubit cubit = context.read<ScheduleCubit>();
       final DateTime? date = cubit.state.selectedDate;
       return date == null ? cubit.load(turfId: cubit.state.turf?.id) : cubit.selectDate(date);
     },
     ```
     and give the `ListView` `physics: const AlwaysScrollableScrollPhysics()`.
  4. Delete the in-list refresh skeleton (`if (state.isLoading && state.slots.isNotEmpty) const Padding(... BookingTimelineSkeleton(cardCount: 1))`). Directly after `DateStrip(...)`, add an always-reserved 4dp slot:
     ```dart
     SizedBox(
       height: 4,
       child: state.isLoading && state.slots.isNotEmpty
           ? const LinearProgressIndicator()
           : null,
     ),
     ```
  5. Move `if (state.slots.isNotEmpty) DayStatsSection(stats: state.dayStats),` from after `BookingTimeline` to the start of the `else ...[` list (above `BookingTimeline`). Add `const SizedBox(height: AppSpacing.xl)` after `BookingTimeline` (import app_tokens). `SizedBox(height: 10)` at the top → `SizedBox(height: AppSpacing.sm)`.
- **Acceptance:** analyze clean. `schedule_view_test.dart` and `widget_test.dart` pass, including the initial-load skeleton test (the `isLoading && slots.isEmpty` branch must be untouched). Manual check: with the mock service, the stats card is visible without scrolling on a 360×780dp emulator.

## T13: TurfSelectionView: inset Continue, announce selection, thumbnail decode

- **Tier:** junior · **Wave:** C · **Fixes:** P1-10, P2-8
- **File:** `lib/features/booking/views/turf_selection_view.dart`
- **Changes:**
  1. Wrap the bottom `Padding(padding: const EdgeInsets.all(16), child: AppFilledButton(...))` in `SafeArea(top: false, child: …)`.
  2. In `_TurfCard.build`, wrap the returned `Card` in:
     ```dart
     Semantics(
       selected: selected,
       inMutuallyExclusiveGroup: true,
       button: true,
       child: /* existing Card */,
     )
     ```
     and wrap the trailing radio `Icon(...)` in `ExcludeSemantics(child: …)`.
  3. In `_TurfCoverImage.build`, add to `Image.network(...)`: `cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),`.
  4. Keep `'Select Turf'` and `'Continue'` strings (tests assert them).
- **Acceptance:** `turf_selection_view_test.dart` and `widget_test.dart` pass. `rtk grep -n "SafeArea\|cacheWidth\|inMutuallyExclusiveGroup" lib/features/booking/views/turf_selection_view.dart` shows 3 hits.

## T14: Hide the HTTP inspector bubble outside debug builds

- **Tier:** junior · **Wave:** A · **Fixes:** P1-9
- **File:** `lib/main.dart`
- **Change:** `configuration: const SamseerConfiguration(showFloatingBubble: true),` → `configuration: const SamseerConfiguration(showFloatingBubble: kDebugMode),`. Add `import 'package:flutter/foundation.dart';` if `kDebugMode` is not already in scope (it is exported by `material.dart`; add the import only if analyze complains). If `SamseerConfiguration` is not a `const` constructor with that parameter, drop the `const` and keep the change.
- **Acceptance:** analyze clean, suite passes.

## T15: Home copy names the real user

- **Tier:** junior · **Wave:** A · **Fixes:** P2-10
- **File:** `lib/features/home/views/home_view.dart`
- **Change:** `'Book turf slots for your team.'` → `"See today's bookings and open slots at a glance."`. Also wrap `const Icon(Icons.sports_soccer, size: 64)` in `const ExcludeSemantics(child: …)`.
- **Acceptance:** `rtk grep -rn "Book turf slots" lib test` returns nothing. Suite passes.

## T16: Register error is announced and themed

- **Tier:** junior · **Wave:** C · **Fixes:** P2-9
- **File:** `lib/features/auth/views/register_view.dart`
- **Change:** replace the error `Text(message, style: TextStyle(color: Theme.of(c).colorScheme.error))` with:
  ```dart
  Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: Theme.of(c).textTheme.bodyMedium?.copyWith(
        color: Theme.of(c).colorScheme.error,
      ),
    ),
  ),
  ```
- **Acceptance:** `rtk grep -n "TextStyle(" lib/features/auth/views/register_view.dart` returns nothing. Suite passes.

---

## Not tasked (needs a decision or another repo)

- The dependency blocker (intl 0.19 vs 0.20.2): owner decision.
- Dark-theme parity for the config component layers (`app_theme.dart:42-51`): needs a dark card elevation/tone decision. Opus/owner.
- Sentence-case copy sweep (P3-4): touches 6 test files. Batch it later as one Sonnet task.
- Logout placement and confirmation (P3-5): product decision.
- `commons` widget fixes (ErrorView, EmptyView, StatCard, SectionHeader): separate repo, then `flutter analyze` in khelam + forkable.
- Update PRODUCT.md ("Confirmed" badge, dashed cards, `lib/ui/common/`, `AppComponentThemes` do not exist): owner.
