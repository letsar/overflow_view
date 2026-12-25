import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overflow_view/overflow_view.dart';

void main() {
  Widget box(double width, double height) =>
      SizedBox(width: width, height: height);

  for (final bool flexible in <bool>[false, true]) {
    final String name = flexible ? 'flexible' : 'fixed';

    testWidgets('is visible in an IntrinsicHeight ($name)', (tester) async {
      await tester.pumpWidget(
        Center(
          child: SizedBox(
            width: 160,
            child: IntrinsicHeight(
              child: _view(
                flexible: flexible,
                children: List<Widget>.filled(6, box(50, 40)),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(OverflowView)), const Size(160, 40));
    });

    testWidgets('is as wide as its children in an IntrinsicWidth ($name)',
        (tester) async {
      await tester.pumpWidget(
        Center(
          child: IntrinsicWidth(
            child: _view(
              flexible: flexible,
              spacing: 10,
              children: List<Widget>.filled(3, box(50, 40)),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(OverflowView)), const Size(170, 40));
    });

    testWidgets('has the intrinsic height of all its runs ($name)',
        (tester) async {
      await tester.pumpWidget(
        Center(
          child: SizedBox(
            width: 100,
            child: IntrinsicHeight(
              child: _view(
                flexible: flexible,
                maxRuns: 3,
                runSpacing: 5,
                children: List<Widget>.filled(4, box(50, 40)),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(OverflowView)), const Size(100, 85));
    });

    testWidgets('is visible in a vertical IntrinsicWidth ($name)',
        (tester) async {
      await tester.pumpWidget(
        Center(
          child: SizedBox(
            height: 160,
            child: IntrinsicWidth(
              child: _view(
                flexible: flexible,
                direction: Axis.vertical,
                children: List<Widget>.filled(6, box(40, 50)),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(OverflowView)), const Size(40, 160));
    });

    testWidgets('has no intrinsic size without children ($name)',
        (tester) async {
      await tester.pumpWidget(
        Center(child: _view(flexible: flexible, children: const <Widget>[])),
      );
      final RenderBox view = tester.renderObject(find.byType(OverflowView));

      expect(view.getMinIntrinsicWidth(100), 0);
      expect(view.getMaxIntrinsicWidth(100), 0);
      expect(view.getMinIntrinsicHeight(100), 0);
      expect(view.getMaxIntrinsicHeight(100), 0);
      expect(view.getDryLayout(const BoxConstraints()), Size.zero);
    });
  }

  testWidgets('stretches a divider in a Row', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 170,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _view(
                      children: List<Widget>.filled(6, box(50, 40)),
                    ),
                  ),
                  const SizedBox(key: Key('divider'), width: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(OverflowView)), const Size(160, 40));
    expect(tester.getSize(find.byKey(const Key('divider'))).height, 40);
  });

  testWidgets('maxCount leaves room for the indicator (fixed)', (tester) async {
    await tester.pumpWidget(
      Center(
        child: IntrinsicWidth(
          child: _view(
            maxCount: 2,
            spacing: 10,
            children: List<Widget>.filled(6, box(50, 40)),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(OverflowView)), const Size(170, 40));
  });

  testWidgets('the minimum is the largest child (flexible)', (tester) async {
    await tester.pumpWidget(
      Center(
        child: _view(
          flexible: true,
          children: <Widget>[box(20, 10), box(70, 10), box(30, 10)],
        ),
      ),
    );
    final RenderBox view = tester.renderObject(find.byType(OverflowView));

    expect(view.getMinIntrinsicWidth(double.infinity), 70);
    expect(view.getMaxIntrinsicWidth(double.infinity), 120);
  });

  testWidgets('the dry layout needs the size of the indicator (flexible)',
      (tester) async {
    await tester.pumpWidget(
      Center(
        child: _view(
          flexible: true,
          children: List<Widget>.filled(3, box(50, 40)),
        ),
      ),
    );
    final RenderBox view = tester.renderObject(find.byType(OverflowView));

    expect(
      view.getDryLayout(const BoxConstraints(maxWidth: 200)),
      const Size(150, 40),
    );
    expect(
      () => view.getDryLayout(const BoxConstraints(maxWidth: 100)),
      throwsFlutterError,
    );
  });

  testWidgets('the dry layout is the same as the layout', (tester) async {
    final math.Random random = math.Random(1);
    double pick(List<double> values) => values[random.nextInt(values.length)];
    int compared = 0;

    for (int i = 0; i < 400; i++) {
      final bool flexible = random.nextBool();
      final BoxConstraints constraints = BoxConstraints(
        minWidth: pick(<double>[0, 0, 60]),
        maxWidth: pick(<double>[60, 130, 170, 400]),
        minHeight: pick(<double>[0, 0, 60]),
        maxHeight: pick(<double>[60, 130, 170, 400]),
      );
      final int count = random.nextInt(7);
      await tester.pumpWidget(
        Center(
          child: ConstrainedBox(
            constraints: constraints,
            child: _view(
              flexible: flexible,
              direction: random.nextBool() ? Axis.horizontal : Axis.vertical,
              spacing: pick(<double>[0, 8, -12]),
              runSpacing: pick(<double>[0, 5, -5]),
              maxRuns: 1 + random.nextInt(3),
              maxCount: random.nextBool() ? null : 1 + random.nextInt(4),
              children: <Widget>[
                for (int j = 0; j < count; j++)
                  box(pick(<double>[20, 50, 90]), pick(<double>[20, 50, 90])),
              ],
            ),
          ),
        ),
      );
      final RenderBox view = tester.renderObject(find.byType(OverflowView));
      if (flexible && find.byKey(_indicator).evaluate().isNotEmpty) {
        // The size of the indicator cannot be known.
        continue;
      }

      expect(view.getDryLayout(view.constraints), view.size, reason: 'case $i');
      compared++;
    }

    expect(compared, greaterThan(200));
  });
}

const Key _indicator = Key('indicator');

OverflowView _view({
  bool flexible = false,
  Axis direction = Axis.horizontal,
  double spacing = 0,
  double runSpacing = 0,
  int maxRuns = 1,
  int? maxCount,
  required List<Widget> children,
}) {
  Widget builder(BuildContext context, int count) =>
      const SizedBox(key: _indicator, width: 30, height: 30);
  return flexible
      ? OverflowView.flexible(
          builder: builder,
          direction: direction,
          textDirection: TextDirection.ltr,
          spacing: spacing,
          runSpacing: runSpacing,
          maxRuns: maxRuns,
          maxCount: maxCount,
          children: children,
        )
      : OverflowView(
          builder: builder,
          direction: direction,
          textDirection: TextDirection.ltr,
          spacing: spacing,
          runSpacing: runSpacing,
          maxRuns: maxRuns,
          maxCount: maxCount,
          children: children,
        );
}
