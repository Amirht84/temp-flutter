import 'package:flutter/material.dart';
import 'package:flutter_joystick/flutter_joystick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robot_launcher_app/shared/widgets/joystick.dart';
import 'package:robot_launcher_app/shared/widgets/sliders.dart';

void main() {
  for (final kind in ['horizontal', 'vertical', 'joystick']) {
    testWidgets('$kind captures only drags starting on the control', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final changes = <double>[];
      var ends = 0;
      final joystick = kind == 'joystick';
      final vertical = kind == 'vertical';
      Future<void> render(bool disabled) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              controller: scroll,
              child: Column(
                children: [
                  SizedBox(
                    width: 300,
                    height: 300,
                    child: joystick
                        ? JoystickCard(
                            title: kind,
                            isDisabled: disabled,
                            onChanged: (x, y) => changes.add(y),
                            onChangedEnd: (x, y) => ends++,
                          )
                        : FlexibleSlider(
                            title: kind,
                            isDisabled: disabled,
                            minValue: 0,
                            maxValue: 100,
                            value: 50,
                            isVertical: vertical,
                            onChanged: changes.add,
                            onChangedEnd: (_) => ends++,
                          ),
                  ),
                  const SizedBox(height: 1500),
                ],
              ),
            ),
          ),
        ),
      );
      await render(false);
      final control = find.byType(joystick ? Joystick : Slider);
      final center = tester.getCenter(control);
      final start = joystick ? center + const Offset(45, 0) : center;
      final drag = await tester.startGesture(start);
      await drag.moveBy(const Offset(0, -25));
      await drag.moveBy(const Offset(75, -90));
      await tester.pump(const Duration(milliseconds: 150));
      await drag.up();
      await tester.pumpAndSettle();
      expect(scroll.offset, 0);
      expect(changes.any((v) => joystick ? v != 0 : v > 50), isTrue);
      expect(ends, 1);
      final count = changes.length;
      Future<void> checkScroll(Offset point) async {
        await tester.dragFrom(point, const Offset(0, -150));
        await tester.pumpAndSettle();
        expect(scroll.offset, greaterThan(0));
        expect(changes, hasLength(count));
        expect(ends, 1);
        scroll.jumpTo(0);
        await tester.pump();
      }

      await checkScroll(
        joystick
            ? tester.getBottomRight(control) - const Offset(10, 10)
            : center + (vertical ? const Offset(35, 0) : const Offset(0, 35)),
      );
      await checkScroll(tester.getCenter(find.text(kind)));
      await render(true);
      await checkScroll(center);
      if (!joystick) {
        await render(false);
        final width = tester.getSize(control).width;
        await tester.tapAt(
          center + (vertical ? Offset(0, width / 4) : Offset(-width / 4, 0)),
        );
        await tester.pumpAndSettle();
        expect(changes.last, closeTo(25, 0.1));
        expect(ends, 2);
      }
    });
  }
}
