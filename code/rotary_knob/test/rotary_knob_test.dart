import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rotary_knob/rotary_knob.dart';

void main() {
  testWidgets('a vertical drag belongs to the knob only when it starts there', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final changes = <double>[];
    final ends = <double>[];
    Future<void> render(bool enabled) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: [
              SizedBox.square(
                dimension: 200,
                child: RotaryKnob(
                  enabled: enabled,
                  value: 50,
                  minValue: 0,
                  maxValue: 100,
                  startAngle: -145,
                  sweepAngle: 110,
                  onChanged: changes.add,
                  onChangedEnd: ends.add,
                ),
              ),
              const SizedBox(height: 1500),
            ],
          ),
        ),
      ),
    );
    await render(true);
    final knob = find.byType(RotaryKnob);
    await tester.tap(knob);
    expect(ends, isEmpty);
    final drag = await tester.startGesture(
      tester.getCenter(knob) + const Offset(70, 0),
    );
    await drag.moveBy(const Offset(0, -25));
    await drag.moveBy(const Offset(0, -40));
    await drag.up();
    await tester.pump();
    expect(scroll.offset, 0);
    expect(changes, isNotEmpty);
    expect(ends, [changes.last]);
    for (final offset in [const Offset(85, 85), const Offset(0, 90)]) {
      await tester.dragFrom(
        tester.getCenter(knob) + offset,
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));
      expect(ends, hasLength(1));
      scroll.jumpTo(0);
      await tester.pump();
    }
    await tester.dragFrom(const Offset(400, 350), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
    expect(ends, hasLength(1));
    scroll.jumpTo(0);
    await render(false);
    await tester.drag(knob, const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
    expect(ends, hasLength(1));
  });
}
