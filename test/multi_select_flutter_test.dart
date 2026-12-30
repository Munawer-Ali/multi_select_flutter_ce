import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_select_flutter_ce/multi_select_flutter.dart';

final _items = ['Apple', 'Banana', 'Cherry', 'Date']
    .map((e) => MultiSelectItem<String>(e, e))
    .toList();

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('dialog field selects items and confirms', (tester) async {
    List<String>? confirmed;
    await tester.pumpWidget(_app(MultiSelectDialogField<String>(
      items: _items,
      onConfirm: (v) => confirmed = v,
    )));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apple'));
    await tester.tap(find.text('Cherry'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(confirmed, ['Apple', 'Cherry']);
  });

  testWidgets('maxSelection limits the dialog', (tester) async {
    List<String>? confirmed;
    await tester.pumpWidget(_app(MultiSelectDialogField<String>(
      items: _items,
      maxSelection: 2,
      onConfirm: (v) => confirmed = v,
    )));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    for (final name in ['Apple', 'Banana', 'Cherry']) {
      await tester.tap(find.text(name));
      await tester.pump();
    }
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(confirmed, ['Apple', 'Banana']);
  });

  testWidgets('maxSelection limits the bottom sheet', (tester) async {
    List<String>? confirmed;
    await tester.pumpWidget(_app(MultiSelectBottomSheetField<String>(
      items: _items,
      maxSelection: 1,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      onConfirm: (v) => confirmed = v,
    )));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Banana'));
    await tester.pump();
    await tester.tap(find.text('Date'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(confirmed, ['Banana']);
  });

  test('checking an already selected value does not duplicate it', () {
    final actions = MultiSelectActions<String>();
    final result = actions.onItemCheckedChange(['Apple'], 'Apple', true);
    expect(result, ['Apple']);
  });

  testWidgets('new initialValue updates the selection', (tester) async {
    var value = <String>['Apple'];
    late StateSetter setOuter;
    await tester.pumpWidget(_app(StatefulBuilder(builder: (context, setState) {
      setOuter = setState;
      return MultiSelectDialogField<String>(
        items: _items,
        initialValue: value,
        onConfirm: (_) {},
      );
    })));
    expect(find.text('Apple'), findsOneWidget);
    setOuter(() => value = ['Date']);
    await tester.pump();
    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('works without a Material ancestor (#218)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: MultiSelectDialogField<String>(items: _items, onConfirm: (_) {}),
      ),
    ));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: MultiSelectBottomSheetField<String>(
            items: _items, onConfirm: (_) {}),
      ),
    ));
    expect(tester.takeException(), isNull);
  });

  bool chipSelected(WidgetTester tester, String label) => tester
      .widget<ChoiceChip>(find.ancestor(
          of: find.text(label), matching: find.byType(ChoiceChip)))
      .selected;

  testWidgets('chip field follows Form reset and didChange', (tester) async {
    final formKey = GlobalKey<FormState>();
    final fieldKey = GlobalKey<FormFieldState<List<String>>>();
    await tester.pumpWidget(_app(Form(
      key: formKey,
      child: MultiSelectChipField<String>(key: fieldKey, items: _items),
    )));
    await tester.tap(find.text('Apple'));
    await tester.pump();
    expect(chipSelected(tester, 'Apple'), isTrue);

    formKey.currentState!.reset();
    await tester.pump();
    expect(chipSelected(tester, 'Apple'), isFalse);

    fieldKey.currentState!.didChange(['Cherry']);
    await tester.pump();
    expect(chipSelected(tester, 'Cherry'), isTrue);
    expect(fieldKey.currentState!.value, ['Cherry']);
  });

  testWidgets('dialog field opens with a value set by didChange',
      (tester) async {
    final fieldKey = GlobalKey<FormFieldState<List<String>>>();
    List<String>? confirmed;
    await tester.pumpWidget(_app(MultiSelectDialogField<String>(
      key: fieldKey,
      items: _items,
      onConfirm: (v) => confirmed = v,
    )));
    fieldKey.currentState!.didChange(['Banana']);
    await tester.pump();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(confirmed, ['Banana']);
  });

  testWidgets('bottom sheet field clears on Form reset', (tester) async {
    final formKey = GlobalKey<FormState>();
    List<String>? confirmed;
    await tester.pumpWidget(_app(Form(
      key: formKey,
      child: MultiSelectBottomSheetField<String>(
        items: _items,
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        onConfirm: (v) => confirmed = v,
      ),
    )));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Date'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(confirmed, ['Date']);

    formKey.currentState!.reset();
    await tester.pump();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(confirmed, isEmpty);
  });
}
