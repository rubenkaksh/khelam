import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khelam/features/booking/models/booking.dart';
import 'package:khelam/features/booking/models/booking_status.dart';
import 'package:khelam/features/booking/models/schedule_slot_item.dart';
import 'package:khelam/features/booking/models/slot.dart';
import 'package:khelam/features/booking/models/slot_status.dart';
import 'package:khelam/features/booking/widgets/booked_slot_card.dart';

Slot _slot(int hour) => Slot(
  id: 's$hour',
  turfId: 'turf-a',
  slotDate: DateTime.now(),
  startTime: DateTime(2026, 7, 27, hour),
  endTime: DateTime(2026, 7, 27, hour + 1),
  status: SlotStatus.booked,
);

Booking _booking(int hour) => Booking(
  id: 'b$hour',
  bookingCode: 'BK-00$hour',
  userId: 'u1',
  turfId: 'turf-a',
  slotId: 's$hour',
  totalAmount: 100.0,
  advanceAmount: 50.0,
  remainingAmount: 50.0,
  status: BookingStatus.confirmed,
);

void main() {
  testWidgets('BookedSlotCard shows the customer first name when provided', (
    WidgetTester tester,
  ) async {
    final ScheduleSlotItem item = ScheduleSlotItem(
      slot: _slot(10),
      booking: _booking(10),
      customerName: 'Team Alpha',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BookedSlotCard(item: item)),
      ),
    );

    expect(find.text('by Team'), findsOneWidget);
  });

  testWidgets('BookedSlotCard omits the booker line when no customer name', (
    WidgetTester tester,
  ) async {
    final ScheduleSlotItem item = ScheduleSlotItem(
      slot: _slot(11),
      booking: _booking(11),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BookedSlotCard(item: item)),
      ),
    );

    expect(find.textContaining('by '), findsNothing);
    expect(find.text('Booked'), findsOneWidget);
  });

  testWidgets('BookedSlotCard shows time range and Booked label', (
    WidgetTester tester,
  ) async {
    final ScheduleSlotItem item = ScheduleSlotItem(
      slot: _slot(9),
      booking: _booking(9),
      customerName: 'FC Rovers',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BookedSlotCard(item: item)),
      ),
    );

    expect(find.text('9:00 AM – 10:00 AM'), findsOneWidget);
    expect(find.text('Booked'), findsOneWidget);
  });

  testWidgets('BookedSlotCard fires onTap when tapped', (
    WidgetTester tester,
  ) async {
    bool tapped = false;
    final ScheduleSlotItem item = ScheduleSlotItem(
      slot: _slot(14),
      booking: _booking(14),
      customerName: 'United Stars',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BookedSlotCard(item: item, onTap: () => tapped = true),
        ),
      ),
    );

    await tester.tap(find.text('by United'));
    expect(tapped, isTrue);
  });
}
