import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fit_time/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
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
    expect(find.text('Session 0%'), findsOneWidget);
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

    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('GET READY'), findsOneWidget);
    expect(find.text('00:05'), findsOneWidget);
    expect(find.text('Sound settings'), findsOneWidget);
    expect(find.text('Timer sounds'), findsOneWidget);
    expect(find.text('Voice announcements'), findsOneWidget);
    expect(find.text('00:05'), findsOneWidget);
    expect(find.text('My workouts'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('Workout screen shows exercise categories', (tester) async {
    await tester.pumpWidget(const FitTimeApp());

    await tester.tap(find.text('Workouts'));
    await tester.pump();

    expect(find.text('Exercise categories'), findsOneWidget);
    expect(find.text('Cardio'), findsOneWidget);
    expect(find.text('Yoga'), findsOneWidget);
    expect(find.text('Running'), findsOneWidget);
    expect(find.text('Strength Training'), findsOneWidget);
    expect(find.text('Cycling'), findsOneWidget);
    expect(find.text('Home Workout'), findsOneWidget);
    expect(find.text('Choose exercises'), findsOneWidget);
    expect(find.text('Jumping Jacks'), findsOneWidget);
    expect(find.text('Squats'), findsOneWidget);
    expect(find.text('Push Ups'), findsOneWidget);
    expect(find.text('Lunges'), findsOneWidget);
    expect(find.text('Planks'), findsOneWidget);
    expect(find.text('Stretching'), findsOneWidget);
  });

  testWidgets('Workout history shows saved completed sessions', (tester) async {
    SharedPreferences.setMockInitialValues({
      'fit_time_workout_history': [
        '{"date":"2026-12-31T12:00:00.000","durationSeconds":150,"completedRounds":4,"totalRounds":4,"title":"Custom Workout"}',
      ],
    });
    await tester.pumpWidget(const FitTimeApp());

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    expect(find.text('Recent sessions'), findsOneWidget);
    expect(find.text('Custom Workout'), findsOneWidget);
    expect(find.textContaining('4/4 rounds'), findsOneWidget);
    expect(find.text('Daily activity'), findsOneWidget);
    expect(find.textContaining('1 workout'), findsOneWidget);
  });

  testWidgets('Profile includes light and dark appearance settings', (tester) async {
    await tester.pumpWidget(const FitTimeApp());

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
  });

  testWidgets('Profile includes optional daily reminder settings', (tester) async {
    await tester.pumpWidget(const FitTimeApp());

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Daily workout reminder'), findsOneWidget);
    expect(find.text('Daily reminder'), findsOneWidget);
  });

  testWidgets('Settings menu opens the settings page', (tester) async {
    await tester.pumpWidget(const FitTimeApp());

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('App adapts to phone and desktop widths', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const FitTimeApp());
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(1200, 800));
    await tester.pumpWidget(const FitTimeApp());
    await tester.pump();
    expect(find.byType(NavigationRail), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('Timer preset pause resume reset and interval controls work', (tester) async {
    await tester.pumpWidget(const FitTimeApp());

    await tester.tap(find.text('Timer'));
    await tester.pump();
    await tester.tap(find.text('20 sec workout'));
    await tester.pump();

    expect(find.text('00:20'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('GET READY'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('PREPARATION PAUSED'), findsOneWidget);

    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.text('GET READY'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump();
    expect(find.text('00:20'), findsOneWidget);
    expect(find.text('READY'), findsOneWidget);
  });
}
