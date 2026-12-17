import 'control_drag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_joystick/flutter_joystick.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';
import 'package:robot_launcher_app/shared/painters/joystick_paint.dart';
import 'package:robot_launcher_app/shared/widgets/texts.dart';

class JoystickCard extends StatefulWidget {
  const JoystickCard({
    super.key,
    required this.title,
    required this.onChanged,
    this.onChangedEnd,
    this.isDisabled = false,
    this.mode = JoystickMode.all,
  });

  final String title;
  final void Function(double x, double y) onChanged;
  final void Function(double x, double y)? onChangedEnd;
  final bool isDisabled;
  final JoystickMode mode;

  @override
  State<JoystickCard> createState() => _JoystickCardState();
}

class _JoystickCardState extends State<JoystickCard> {
  final _controller = JoystickController();
  Offset? _origin;
  bool _dragging = false;

  void _finish() {
    _origin = null;
    if (!_dragging) return;
    _dragging = false;
    _controller.end();
  }

  @override
  void didUpdateWidget(JoystickCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDisabled && !oldWidget.isDisabled) _finish();
  }

  double _x = 0;
  double _y = 0;

  void _handleJoystickChanged(double x, double y) {
    _x = x;
    _y = y;

    widget.onChanged(x, y);
  }

  void _handleJoystickEnd() {
    widget.onChangedEnd?.call(_x, _y);

    setState(() {
      _x = 0;
      _y = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        TitleText(widget.title),

        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: Dimensions.buttonPadding),
            child: FractionallySizedBox(
              widthFactor: Dimensions.valueControlFactor,
              child: AspectRatio(
                aspectRatio: 1,
                child: AbsorbPointer(
                  absorbing: widget.isDisabled,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final joystickSize = constraints.biggest.shortestSide;

                      return ControlDrag(
                        contains: (size, point) =>
                            (point - size.center(Offset.zero)).distance <=
                            JoystickPainter.faceRadius(size),
                        onStart: (details) => _origin = details.globalPosition,
                        onUpdate: (details) {
                          final origin = _origin;
                          if (origin == null || widget.isDisabled) return;
                          if (!_dragging) {
                            _dragging = true;
                            _controller.start(origin);
                          }
                          _controller.update(details.globalPosition);
                        },
                        onEnd: _finish,
                        onCancel: _finish,
                        child: IgnorePointer(
                          child: Joystick(
                            controller: _controller,
                            mode: widget.mode,
                            includeInitialAnimation: false,

                            listener: (details) {
                              _handleJoystickChanged(details.x, details.y);
                            },

                            onStickDragEnd: _handleJoystickEnd,

                            base: SizedBox.expand(
                              child: CustomPaint(
                                painter: JoystickPainter(
                                  appearance: JoystickAppearance(),
                                ),
                              ),
                            ),

                            stick: JoystickStick(
                              size: joystickSize * 0.22,
                              decoration: JoystickStickDecoration(
                                color: widget.isDisabled
                                    ? Palet.disabled
                                    : Palet.primaryAccent,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
