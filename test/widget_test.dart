import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veiled_history/main.dart';

void main() {
  testWidgets('Validate catalog and browse Leonardo', (t) async {
    final cases = await t.runAsync(load);
    final chapters = cases!;
    expect(chapters.map((c) => c.id).toSet().length, chapters.length);
    int last = -9999;
    for (final c in chapters) {
      expect(c.year, greaterThanOrEqualTo(last));
      last = c.year;
      expect(kinds.skip(1), contains(c.category));
      expect([4, 5], contains(c.slots));
      expect([c.id, c.title, c.question, c.place].every((s) => s.isNotEmpty),
          true);
    }
    await t.pumpWidget(Archive(chapters));
    await t.tap(find.byIcon(Icons.menu_book_outlined));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Leonardo');
    await t.pumpAndSettle();
    expect(find.textContaining('2 of '), findsOneWidget);
    await t.tap(find.text('All eras'));
    await t.pumpAndSettle();
    await t.tap(find.text('500–1499').last);
    await t.pumpAndSettle();
    expect(find.textContaining('1 of '), findsOneWidget);
    await t.tap(find.textContaining('Last Supper'));
    await t.pumpAndSettle();
    expect(find.textContaining('Mary Magdalene'), findsOneWidget);
  });
}
