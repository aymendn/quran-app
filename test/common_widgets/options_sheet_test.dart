import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/common_widgets/options_sheet.dart';

void main() {
  late ValueNotifier<int> selected;

  setUp(() => selected = ValueNotifier(1));

  Future<void> open(WidgetTester tester, {required bool closeOnSelect}) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showOptionsSheet(
            context,
            ValueListenableBuilder(
              valueListenable: selected,
              builder: (_, value, _) => OptionsSheet<int>(
                title: 'Title',
                selected: value,
                onSelected: (value) => selected.value = value,
                closeOnSelect: closeOnSelect,
                options: const [
                  SheetOption(value: 1, title: 'One'),
                  SheetOption(value: 2, title: 'Two'),
                ],
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('applies on the first tap, then closes', (tester) async {
    await open(tester, closeOnSelect: true);

    await tester.tap(find.text('Two'));
    expect(selected.value, 2);

    // Impatient taps must not close the screen below too
    await tester.tap(find.text('One'));
    await tester.pumpAndSettle();
    expect(selected.value, 2);
    expect(find.text('Title'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('dismissing it while it closes keeps the screen below',
      (tester) async {
    await open(tester, closeOnSelect: true);

    await tester.tap(find.text('Two'));
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('can stay open to try several options', (tester) async {
    await open(tester, closeOnSelect: false);

    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('One'));
    await tester.pumpAndSettle();
    expect(selected.value, 1);
    expect(find.text('Title'), findsOneWidget);
  });
}
