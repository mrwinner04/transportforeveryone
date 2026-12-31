import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ridecard/app_state.dart';
import 'package:ridecard/main.dart';

void main() {
  testWidgets('full loop: send, driver confirms, passenger sees it', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final state = AppState();
    await tester.pumpWidget(RideCardApp(state: state));
    final page =
        find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;

    // Screen 1: profile with mock data.
    expect(find.text('Passenger profile'), findsOneWidget);
    expect(find.text('Sara'), findsOneWidget);

    // Driver has nothing yet.
    await tester.tap(find.text('Driver'));
    await tester.pumpAndSettle();
    expect(find.text('No card yet'), findsOneWidget);

    // Screen 2: send today's update.
    await tester.tap(find.text('Passenger'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    // Scroll so the last row of tiles sits well above the Send bar.
    await tester.scrollUntilVisible(find.text('Tired today'), 300, scrollable: page);
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tired today'));
    await tester.pumpAndSettle();

    // Note for the driver, typed.
    await tester.scrollUntilVisible(find.byType(TextField), 300, scrollable: page);
    await tester.enterText(find.byType(TextField), 'Waiting inside by the lift');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send to driver'));
    await tester.pumpAndSettle();

    // Screen 4: sent, waiting.
    expect(find.text('Sent'), findsOneWidget);
    expect(find.text('Waiting for driver'), findsOneWidget);

    // Screen 3: driver reads and confirms.
    await tester.tap(find.text('Driver'));
    await tester.pumpAndSettle();
    expect(find.text('Physical help'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Tired today'), 200, scrollable: page);
    expect(find.text('Tired today'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Waiting inside by the lift'), 200, scrollable: page);
    expect(find.text('Own words, not translated'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Confirmed at'), findsOneWidget);

    // Back to passenger status.
    await tester.tap(find.text('Passenger'));
    await tester.pumpAndSettle();
    expect(find.text('Driver saw it'), findsOneWidget);

    // Dutch labels.
    await tester.tap(find.bySemanticsLabel('Switch to Dutch'));
    await tester.pumpAndSettle();
    expect(find.text('Chauffeur heeft het gezien'), findsOneWidget);
  });

  testWidgets('editing after sending asks to send again', (tester) async {
    final state = AppState();
    state.sendCard();
    state.driverConfirm();
    state.toggleNeed(state.trip.needs.first);
    expect(state.hasUnsentChanges, isTrue);
    // The driver still sees the card as it was sent.
    expect(state.sentTrip!.needs.length, 4);
    state.sendCard();
    expect(state.hasUnsentChanges, isFalse);
    expect(state.seenAt, isNull);
  });

  testWidgets('layout survives 200% text size', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final state = AppState()..sendCard();
    await tester.pumpWidget(RideCardApp(state: state));
    for (final tab in ['Today', 'Status', 'Profile']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tab $tab');
    }
    state.setDriverMode(true);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
