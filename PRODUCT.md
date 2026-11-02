# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users
Turf operators (owners and staff of sports turfs/facilities) running the day's schedule: checking which hourly slots are booked or open, who booked, and how the day is performing. Typically on a phone, on site, glancing between other tasks.

## Product Purpose
Khelam gives a turf operator a visual schedule of their facility: a 7-day date strip, an hourly timeline (07:00–22:00) of booked and available slots, and daily stats (booking count, revenue). It exists to prevent double-bookings and revenue leakage caused by manual or external tracking. Success: an operator reads the day at a glance and acts (e.g. tap-to-call a booker) without leaving the screen.

## Positioning
A purpose-built, fast schedule view for turf operators rather than a generic calendar: the hourly slot model, booked/available cards and revenue stats are the product's native vocabulary.

## Operating Context
Flutter app (Material 3, `flutter_bloc`, `go_router`) with a mock booking service by default and a live backend opt-in via `API_BASE_URL`. Demo seam: phone `9800000001`, default turf "Turf A". Guests can open `/schedule` without login; tapping a slot routes through login and back.

## Capabilities and Constraints
- Read-focused schedule screen, booked-slot cards (customer, "Confirmed" badge, tap-to-call), dashed "+ Available" cards, loading/error states, login, home, theme preview.
- Out of scope today: create/edit/cancel booking flows, payments, multi-turf switcher, bottom-nav shell, offline.
- Design system source of truth: `lib/ui/core/theme/` (`AppPalette`, `AppComponentThemes`, `AppTheme`) and shared widgets in `lib/ui/common/`. No hardcoded colours.
- Strict null safety conventions and clean-architecture layering must be preserved by any polish.

## Brand Commitments
No binding brand commitments; the existing theme tokens are the current identity and the palette is free to evolve where the audit finds weak contrast or hierarchy.

## Evidence on Hand
Screenshots in `docs/screenshots/`; feature doc `docs/features/booking-calendar/README.md`. No real customer testimonials, metrics or logos exist; do not fabricate.

## Product Principles
1. Glanceability over decoration: the operator should read the day's state in seconds.
2. Booked vs available must be unmistakable without relying on colour alone.
3. Every tappable thing is reachable one-handed and meets Android touch-target minimums.
4. Loading, empty and error states are first-class, never afterthoughts.
5. Polish lives in shared tokens and widgets, so one fix improves every screen.

## Accessibility & Inclusion
Android: 48dp minimum touch targets, WCAG AA contrast, support for large font scale and TalkBack semantics on cards and chips.
