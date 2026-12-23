import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:veiled_history/main.dart';

void main() {
  testWidgets('Solve the chapter and revisit the report after restart',
      (t) async {
    t.view.physicalSize = const Size(360, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    progress = await SharedPreferences.getInstance();
    final app = Archive((await t.runAsync(load))!);
    await t.pumpWidget(app);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> hit(String s) => tap(find.text(s));
    await hit('Begin investigation');
    await hit('Show hint');
    await hit('Reset puzzle');
    for (final i in [1, 0, 3, 4, 7, 8]) {
      await tap(find.byKey(ValueKey('tile$i')));
    }
    await hit('Next puzzle');
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(app);
    await hit('Continue investigation');
    for (final i in [4, 0, 2, 6, 5, 1, 3]) {
      await tap(find.byKey(ValueKey('letter$i')));
    }
    await hit('Next puzzle');
    await tap(find.textContaining('Vulture'));
    await tap(find.textContaining('Architecture'));
    expect(find.textContaining('doesn’t fit'), findsOneWidget);
    for (final entry in {
      'Vulture': 'Animals',
      'Pillar': 'Architecture',
      'Soil': 'Fill samples',
      'Rubble': 'Fill samples',
      'Fox': 'Animals',
      'Wall': 'Architecture',
      'Bench': 'Architecture',
      'Bones': 'Fill samples',
      'Scorpion': 'Animals'
    }.entries) {
      await tap(find.textContaining(entry.key));
      await tap(find.textContaining(entry.value));
    }
    await hit('Next puzzle');
    await hit('Check evidence');
    expect(find.textContaining('Choose two things'), findsOneWidget);
    await tap(find.textContaining('Stone fragments'));
    await tap(find.textContaining('Layers of sediment'));
    await hit('Check evidence');
    await hit('Reveal the history');
    await hit('Return to camp');
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(app);
    await hit('Read the discovery');
    expect(find.textContaining('CONCEALMENT UNPROVEN'), findsOneWidget);
    await hit('Return to camp');
    await hit('The broken relief');
    expect(find.byKey(const ValueKey('tile1')), findsOneWidget);
  });
}
