import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overflow_view/overflow_view.dart';

void main() {
  for (final bool flexible in <bool>[false, true]) {
    final String name = flexible ? 'flexible' : 'fixed';

    Widget build(double width, List<FocusNode> nodes) {
      final List<Widget> children = <Widget>[
        for (final FocusNode node in nodes)
          Focus(
            key: ValueKey<FocusNode>(node),
            focusNode: node,
            child: const SizedBox(width: 50, height: 50),
          ),
      ];
      Widget builder(BuildContext context, int count) =>
          const SizedBox(width: 50, height: 50);
      return MaterialApp(
        home: Align(
          child: SizedBox(
            width: width,
            child: flexible
                ? OverflowView.flexible(builder: builder, children: children)
                : OverflowView(builder: builder, children: children),
          ),
        ),
      );
    }

    testWidgets('skips the children never displayed ($name)', (tester) async {
      final List<FocusNode> nodes = _createNodes();
      await tester.pumpWidget(build(150, nodes));

      expect(await _tabThrough(tester, nodes), <int>{0, 1});
    });

    testWidgets('follows the displayed children ($name)', (tester) async {
      final List<FocusNode> nodes = _createNodes();
      await tester.pumpWidget(build(300, nodes));
      expect(await _tabThrough(tester, nodes), <int>{0, 1, 2, 3, 4, 5});

      await tester.pumpWidget(build(150, nodes));
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(await _tabThrough(tester, nodes), <int>{0, 1});

      await tester.pumpWidget(build(300, nodes));
      expect(await _tabThrough(tester, nodes), <int>{0, 1, 2, 3, 4, 5});
    });
  }

  testWidgets('a displayed child can have the autofocus', (tester) async {
    final FocusNode node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: OverflowView(
          builder: (context, count) => const SizedBox(),
          children: <Widget>[
            Focus(
              focusNode: node,
              autofocus: true,
              child: const SizedBox(width: 50, height: 50),
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(node.hasPrimaryFocus, isTrue);
  });

  testWidgets('children keep their state when they are reordered',
      (tester) async {
    Widget build(List<int> ids) => MaterialApp(
          home: OverflowView(
            builder: (context, count) => const SizedBox(),
            children: <Widget>[
              for (final int id in ids) _Stateful(key: ValueKey<int>(id)),
            ],
          ),
        );
    State stateOf(int id) => tester.state(find.byKey(ValueKey<int>(id)));
    await tester.pumpWidget(build(<int>[0, 1, 2]));
    final State first = stateOf(0);

    await tester.pumpWidget(build(<int>[2, 1, 0]));

    expect(stateOf(0), same(first));
  });
}

List<FocusNode> _createNodes() {
  final List<FocusNode> nodes = List<FocusNode>.generate(
    6,
    (int i) => FocusNode(debugLabel: '$i'),
  );
  addTearDown(() {
    for (final FocusNode node in nodes) {
      node.dispose();
    }
  });
  return nodes;
}

/// Presses Tab until every child had its turn, and returns the ones which got
/// the focus.
Future<Set<int>> _tabThrough(WidgetTester tester, List<FocusNode> nodes) async {
  final Set<int> focused = <int>{};
  for (int i = 0; i < nodes.length + 2; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tester.takeException(), isNull);
    final int index = nodes.indexWhere((node) => node.hasPrimaryFocus);
    if (index != -1) {
      focused.add(index);
    }
  }
  return focused;
}

class _Stateful extends StatefulWidget {
  const _Stateful({Key? key}) : super(key: key);

  @override
  State<_Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<_Stateful> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 50, height: 50);
}
