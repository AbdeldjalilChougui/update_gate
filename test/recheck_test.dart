import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:update_gate/update_gate.dart';

class _ChangingSource implements UpdatePolicySource {
  UpdatePolicy? policy;
  bool offline = false;
  int fetches = 0;

  @override
  Future<UpdatePolicy?> fetch() async {
    fetches++;
    if (offline) throw StateError('offline');
    return policy;
  }
}

const _forced = UpdatePolicy(forceUpdate: true);
const _optional = UpdatePolicy(latestVersion: '1.5.0');

void main() {
  group('recheckOnResume', () {
    late _ChangingSource source;
    late DateTime now;

    setUp(() {
      source = _ChangingSource();
      now = DateTime(2026, 12, 24, 12);
    });

    Future<void> pumpGate(WidgetTester tester, Duration? interval) async {
      await tester.pumpWidget(MaterialApp(
        home: UpdateGate(
          source: source,
          currentVersion: () => '1.2.0',
          onOpenStore: (_) {},
          clock: () => now,
          recheckOnResume: interval,
          child: const Scaffold(body: Text('HOME')),
        ),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> leaveAndReturn(WidgetTester tester) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    testWidgets('is off by default', (tester) async {
      await pumpGate(tester, null);
      now = now.add(const Duration(days: 30));
      await leaveAndReturn(tester);
      expect(source.fetches, 1);
    });

    testWidgets('waits for the interval, then forces', (tester) async {
      await pumpGate(tester, const Duration(hours: 1));
      source.policy = _forced;
      now = now.add(const Duration(minutes: 59));
      await leaveAndReturn(tester);
      expect(source.fetches, 1);
      now = now.add(const Duration(minutes: 1));
      await leaveAndReturn(tester);
      expect(source.fetches, 2);
      expect(find.byType(ForcedUpdatePage), findsOneWidget);
    });

    testWidgets('checks when the clock was set back', (tester) async {
      await pumpGate(tester, const Duration(hours: 1));
      now = now.subtract(const Duration(days: 1));
      await leaveAndReturn(tester);
      expect(source.fetches, 2);
    });

    testWidgets('lifts a forced update that no longer applies', (tester) async {
      source.policy = _forced;
      await pumpGate(tester, Duration.zero);
      expect(find.byType(ForcedUpdatePage), findsOneWidget);
      source.policy = null;
      await leaveAndReturn(tester);
      expect(find.byType(ForcedUpdatePage), findsNothing);
      expect(find.text('HOME'), findsOneWidget);
      source.policy = _forced;
      await leaveAndReturn(tester);
      expect(find.byType(ForcedUpdatePage), findsOneWidget);
    });

    testWidgets('a failed check does not lift a forced update', (tester) async {
      source.policy = _forced;
      await pumpGate(tester, Duration.zero);
      source.offline = true;
      await leaveAndReturn(tester);
      expect(source.fetches, 2);
      expect(find.byType(ForcedUpdatePage), findsOneWidget);
    });

    testWidgets('a forced update can become optional', (tester) async {
      source.policy = _forced;
      await pumpGate(tester, Duration.zero);
      source.policy = _optional;
      await leaveAndReturn(tester);
      expect(find.byType(ForcedUpdatePage), findsNothing);
      expect(find.byType(OptionalUpdateDialog), findsOneWidget);
    });
  });
}
