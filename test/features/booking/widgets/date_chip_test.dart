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
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    await tester.tap(find.byType(DateChip));
    expect(tapped, isTrue);
    handle.dispose();
  });
}
