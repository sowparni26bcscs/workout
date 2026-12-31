import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:fit_time/app.dart';

void main() {
  testWidgets('Fit time app renders navigation', (tester) async {
    await tester.pumpWidget(const FitTimeApp());
    expect(find.text('Fit time'), findsOneWidget);
    expect(find.text('Good morning, Alex'), findsOneWidget);
    expect(find.text('Start workout'), findsOneWidget);
    expect(find.text('Workout categories'), findsOneWidget);
    expect(find.text('Today’s summary'), findsOneWidget);
    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('Workouts'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });

  testWidgets('Workout timer shows countdown controls', (tester) async {
    await tester.pumpWidget(const FitTimeApp());

    await tester.tap(find.text('Timer'));
    await tester.pump();

    expect(find.text('Workout timer'), findsOneWidget);
    expect(find.text('01:00'), findsOneWidget);
    expect(find.text('30 sec'), findsOneWidget);
    expect(find.text('45 sec'), findsOneWidget);
    expect(find.text('1 min'), findsOneWidget);
    expect(find.text('Rest interval'), findsOneWidget);
    expect(find.text('15 sec'), findsOneWidget);
    expect(find.text('Round 1 of 4'), findsOneWidget);
    expect(find.text('4 rounds'), findsOneWidget);
    expect(find.text('Custom work'), findsOneWidget);
    expect(find.text('Custom rest'), findsOneWidget);
    expect(find.text('Custom rounds'), findsOneWidget);
    expect(find.text('Preset timers'), findsOneWidget);
    expect(find.text('20 sec workout'), findsOneWidget);
    expect(find.text('10 sec rest'), findsOneWidget);
    expect(find.text('30 sec workout'), findsOneWidget);
    expect(find.text('30 sec rest'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });
}
