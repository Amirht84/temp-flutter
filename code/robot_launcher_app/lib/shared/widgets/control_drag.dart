import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Accept only downs on the control. Once accepted, keep the drag even
/// when the pointer leaves the painted area.
class _ControlPan extends PanGestureRecognizer {
  late bool Function(Offset) contains;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      super.isPointerAllowed(event) && contains(event.localPosition);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolvePointer(event.pointer, GestureDisposition.accepted);
  }
}

class ControlDrag extends StatelessWidget {
  const ControlDrag({
    super.key,
    required this.contains,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.onCancel,
    required this.child,
  });

  final bool Function(Size, Offset) contains;
  final GestureDragStartCallback onStart;
  final GestureDragUpdateCallback onUpdate;
  final VoidCallback onEnd;
  final VoidCallback onCancel;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    gestures: {
      _ControlPan: GestureRecognizerFactoryWithHandlers<_ControlPan>(
        _ControlPan.new,
        (pan) {
          pan
            ..contains = ((point) => contains(context.size!, point))
            ..onStart = onStart
            ..onUpdate = onUpdate
            ..onEnd = ((_) => onEnd())
            ..onCancel = onCancel;
        },
      ),
    },
    child: child,
  );
}
