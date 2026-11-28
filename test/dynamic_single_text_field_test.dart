import 'package:dynamic_single_text_field/dynamic_single_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Wraps the widget in a minimal app so it can be shown in a test.
Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

/// Creates [count] empty boxes.
List<SingleTextModel> _models(int count) =>
    List.generate(count, (_) => SingleTextModel());

/// Finds every box (each box is one TextField).
Finder get _fields => find.byType(TextField);

/// Returns the TextField of box number [index], to read its text or focus.
TextField _field(WidgetTester tester, int index) =>
    tester.widget<TextField>(_fields.at(index));

void main() {
  // Point 1: singleTextHeight and singleTextWidth set the box size.
  testWidgets('box size follows singleTextHeight and singleTextWidth',
          (tester) async {
        await tester.pumpWidget(_app(DynamicSingleTextField(
          singleTextModelList: _models(4),
          singleTextHeight: 56,
          singleTextWidth: 44,
        )));

        expect(tester.getSize(_fields.first), const Size(44, 56));
      });

  // Point 2: adding boxes to the same list must not crash.
  testWidgets('changing the number of boxes does not throw', (tester) async {
    final models = _models(4);
    // StatefulBuilder lets the test call setState, like a real app would.
    late StateSetter setOuterState;
    await tester.pumpWidget(_app(StatefulBuilder(builder: (context, setState) {
      setOuterState = setState;
      return DynamicSingleTextField(singleTextModelList: models);
    })));

    // Add 2 boxes to the SAME list, then rebuild.
    setOuterState(() => models.addAll(_models(2)));
    await tester.pump();

    // No crash, and 6 boxes are shown.
    expect(tester.takeException(), isNull);
    expect(_fields, findsNWidgets(6));
  });

  // Point 4: typing in box 3 moves to box 4, even though box 1 is empty.
  testWidgets('typing moves to the next box', (tester) async {
    await tester.pumpWidget(_app(DynamicSingleTextField(
      singleTextModelList: _models(4),
    )));

    // Type "5" in box 3 (index 2).
    await tester.enterText(_fields.at(2), '5');
    // _moveFocusTo waits for the next frame, so pump twice.
    await tester.pump();
    await tester.pump();

    // Box 4 (index 3) now has the focus.
    expect(_field(tester, 3).focusNode!.hasFocus, isTrue);
  });

  // Point 6: pasting "1234" into box 1 fills all 4 boxes.
  testWidgets('pasting a code fills every box', (tester) async {
    await tester.pumpWidget(_app(DynamicSingleTextField(
      singleTextModelList: _models(4),
    )));

    // enterText puts the whole "1234" into box 1, like a paste would.
    await tester.enterText(_fields.first, '1234');
    await tester.pump();

    // Box 1 has "1", box 2 has "2", and so on.
    for (var i = 0; i < 4; i++) {
      expect(_field(tester, i).controller!.text, '${i + 1}');
    }
  });

  // Point 6: the full last box ignores extra typing.
  testWidgets('the last box keeps its character', (tester) async {
    await tester.pumpWidget(_app(DynamicSingleTextField(
      singleTextModelList: _models(4),
    )));

    // Put "5" in the last box, then type "7" after it.
    await tester.enterText(_fields.at(3), '5');
    await tester.enterText(_fields.at(3), '57');
    await tester.pump();

    // The "7" is ignored, the box still shows "5".
    expect(_field(tester, 3).controller!.text, '5');
  });

  // Point 6: the "all filled" callback is called once, not on every change.
  testWidgets('onValidationBaseOnLength is called once', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_app(DynamicSingleTextField(
      singleTextModelList: _models(4),
      onValidationBaseOnLength: () => calls++,
    )));

    // Paste a full code: the code becomes complete -> 1 call.
    await tester.enterText(_fields.first, '1234');
    // Type over box 2 while the code is still complete -> no new call.
    await tester.enterText(_fields.at(1), '29');
    await tester.pump();

    expect(calls, 1);
  });

  // Point 11: each box has a screen reader label.
  testWidgets('each box has a screen reader label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(DynamicSingleTextField(
      singleTextModelList: _models(4),
    )));

    expect(find.bySemanticsLabel(RegExp('Character 2 of 4')), findsWidgets);
    semantics.dispose();
  });
}