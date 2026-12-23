import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veiled_history/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import 'dart:io';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Every chapter has a complete, solvable puzzle plan', () async {
    final all = await load();
    expect(all.length, 350);
    expect(all.fold<int>(0, (n, c) => n + c.slots), 1575);
    final used = <Mode>{};
    for (final c in all.skip(1)) {
      expect(File(c.scene).existsSync(), isTrue);
      expect(c.words.toSet().length, 4, reason: c.id);
      expect(c.note.contains(c.focus), isTrue);
      expect(plan(c).toSet().length, c.slots);
      used.addAll(plan(c));
      expect(neighbors(c, all).map((f) => f.year).toSet().length, 3);
      for (final m in [Mode.letters, Mode.blocks, Mode.pieces]) {
        final target = parts(c, m);
        expect(target.length, greaterThan(1));
        expect(scrambled(target, c.seed).join(), isNot(target.join()),
            reason: c.id);
      }
      final tiles = List.generate(9, (i) => i), seq = scrambleMoves(c.seed);
      for (final i in seq.skip(1)) {
        slideTile(tiles, i);
      }
      expect(tiles.join(), isNot('012345678'), reason: c.id);
      for (final i in seq.reversed.skip(1)) {
        slideTile(tiles, i);
      }
      expect(tiles.join(), '012345678');
    }
    expect(used.length, Mode.values.length);
  });
  testWidgets('Play every reusable game at phone width', (t) async {
    t.view.physicalSize = const Size(360, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final all = (await t.runAsync(load))!;
    final c = all[1];
    for (final mode in Mode.values) {
      bool solved = false;
      await t.pumpWidget(MaterialApp(
          home: Scaffold(
              body: SingleChildScrollView(
                  child: Game(c, mode, all, () {
        solved = true;
      }, key: ValueKey(mode))))));
      Future<void> tap(String id) async {
        final f = find.byKey(ValueKey(id));
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await t.ensureVisible(find.text('Show hint'));
      await t.tap(find.text('Show hint'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Reset puzzle'));
      await t.tap(find.text('Reset puzzle'));
      await t.pumpAndSettle();
      switch (mode) {
        case Mode.relief:
          for (final i in scrambleMoves(c.seed).reversed.skip(1)) {
            await tap('square$i');
          }
        case Mode.memory:
          final deck = scrambled([...c.words, ...c.words], c.seed);
          for (final s in c.words) {
            await tap('pair${deck.indexOf(s)}');
            await tap('pair${deck.lastIndexOf(s)}');
          }
        case Mode.files:
          for (int i = 0; i < 3; i++) {
            final stack = [i, (i + 1) % 3, (i + 2) % 3]
              ..shuffle(math.Random(c.seed + i));
            for (final tray in stack) {
              await tap('stack$i');
              await tap('tray$tray');
            }
          }
        case Mode.timeline:
          for (int i = 0; i < 3; i++) {
            await tap('option$i');
          }
        case Mode.evidence:
          await tap('option${neighbors(c, all).indexOf(c)}');
        default:
          final target = parts(c, mode), bits = scrambled(target, c.seed);
          for (final b in target) {
            final i = bits.indexOf(b);
            await tap('piece$i');
            bits[i] = '';
          }
      }
      expect(solved, isTrue, reason: mode.name);
    }
  });
  testWidgets('Jump to a chapter and resume it', (t) async {
    SharedPreferences.setMockInitialValues({});
    progress = await SharedPreferences.getInstance();
    final all = (await t.runAsync(load))!;
    await t.pumpWidget(Archive(all));
    await t.tap(find.byTooltip('Expedition map'));
    await t.pumpAndSettle();
    await t.tap(find.text('Antiquity'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Next case'));
    await t.pumpAndSettle();
    expect(find.text(all[1].title), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(Archive(all));
    expect(find.text(all[1].title), findsOneWidget);
    await t.tap(find.text('Begin investigation'));
    await t.pumpAndSettle();
    expect(find.byType(Game), findsOneWidget);
  });
}
