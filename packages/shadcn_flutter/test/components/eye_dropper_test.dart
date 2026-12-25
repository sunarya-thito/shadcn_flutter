import 'dart:async';
import 'dart:ui' show ViewFocusDirection, ViewFocusEvent, ViewFocusState;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../test_helper.dart';

void main() {
  group('EyeDropperLayer focus', () {
    testWidgets('cannot take focus and is not traversed while idle', (
      tester,
    ) async {
      await tester.pumpWidget(const SimpleApp(child: _TwoFields()));

      final node = _layerNode(tester);
      expect(node.canRequestFocus, isFalse);
      expect(node.enclosingScope!.traversalDescendants, isNot(contains(node)));

      node.requestFocus();
      await tester.pump();
      expect(node.hasPrimaryFocus, isFalse);
    });

    testWidgets('leaves keyboard focus inside the app working while idle', (
      tester,
    ) async {
      await tester.pumpWidget(const SimpleApp(child: _TwoFields()));

      await tester.tap(find.byKey(_firstKey));
      await tester.pump();
      expect(_fieldHasFocus(tester, _firstKey), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_fieldHasFocus(tester, _secondKey), isTrue);

      tester.testTextInput.enterText('typed');
      await tester.pump();
      expect(find.text('typed'), findsOneWidget);
    });

    testWidgets('view focus before the first layout does not throw', (
      tester,
    ) async {
      // On web the browser can report view focus before the first layout.
      // Sorting more than one traversal candidate then reads unlaid out boxes.
      await tester.pumpWidget(
        const SimpleApp(child: _TwoFields()),
        phase: EnginePhase.build,
      );
      tester.binding.handleViewFocusChanged(
        ViewFocusEvent(
          viewId: tester.view.viewId,
          state: ViewFocusState.focused,
          direction: ViewFocusDirection.forward,
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.pump();
    });

    testWidgets('takes focus for every session and gives it back on Escape', (
      tester,
    ) async {
      await tester.pumpWidget(const SimpleApp(child: _TwoFields()));
      await tester.tap(find.byKey(_firstKey));
      await tester.pump();

      final node = _layerNode(tester);
      for (var session = 0; session < 2; session++) {
        final result = await _startSession(tester);
        expect(node.canRequestFocus, isTrue);
        expect(node.hasPrimaryFocus, isTrue, reason: 'session $session');

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await _expectCancelled(tester, result);
        expect(node.canRequestFocus, isFalse);
        expect(_fieldHasFocus(tester, _firstKey), isTrue);
      }
    });

    testWidgets('Escape cancels a session when nothing in the app had focus', (
      tester,
    ) async {
      await tester.pumpWidget(const SimpleApp(child: _TwoFields()));
      FocusManager.instance.rootScope.requestScopeFocus();
      await tester.pump();

      final result = await _startSession(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await _expectCancelled(tester, result);
    });
  });
}

const _firstKey = Key('first');
const _secondKey = Key('second');

class _TwoFields extends StatelessWidget {
  const _TwoFields();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        TextField(key: _firstKey),
        TextField(key: _secondKey),
      ],
    );
  }
}

/// The focus node the layer itself puts around the app.
FocusNode _layerNode(WidgetTester tester) {
  final insideLayer = find.descendant(
    of: find.byType(EyeDropperLayer),
    matching: find.byType(MouseRegion),
  );
  return Focus.of(tester.element(insideLayer.first));
}

bool _fieldHasFocus(WidgetTester tester, Key key) {
  final editable = find.descendant(
    of: find.byKey(key),
    matching: find.byType(EditableText),
  );
  return tester.widget<EditableText>(editable).focusNode.hasPrimaryFocus;
}

/// Starts a session and returns a completer for the picked color.
Future<Completer<Color?>> _startSession(WidgetTester tester) async {
  final result = Completer<Color?>();
  final context = tester.element(find.byType(_TwoFields));
  // Capturing the screen is real async work, so it needs runAsync.
  await tester.runAsync(() async {
    unawaited(pickColorFromScreen(context).then(result.complete));
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pump();
  return result;
}

/// Checks that the session ended without a color.
///
/// The session was started in runAsync, so its future completes there too.
Future<void> _expectCancelled(
  WidgetTester tester,
  Completer<Color?> result,
) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 10)),
  );
  expect(result.isCompleted, isTrue);
  expect(await result.future, isNull);
}
