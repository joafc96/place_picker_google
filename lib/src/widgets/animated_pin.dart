import 'package:material_ui/material_ui.dart';

import 'package:place_picker_google/src/utils/enums.dart';
import 'package:place_picker_google/src/widgets/skin/picker_motion.dart';
import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

/// The pin at the centre of the map in pin pointing mode.
///
/// It lifts while the map is dragged, its shadow shrinking on the ground,
/// and drops back with a small bounce and a haptic tap when the map stops.
/// Under Reduce Motion it moves without animating.
class AnimatedPin extends StatefulWidget {
  const AnimatedPin({super.key, this.child, this.state = PinState.idle});

  /// The pin to draw. Defaults to the platform's pin.
  final Widget? child;
  final PinState state;

  @override
  State<AnimatedPin> createState() => _AnimatedPinState();
}

class _AnimatedPinState extends State<AnimatedPin>
    with SingleTickerProviderStateMixin {
  /// How high the pin floats while lifted.
  static const _liftHeight = 14.0;

  /// 0 resting on the map, 1 fully lifted.
  late final AnimationController _lift = AnimationController(
    vsync: this,
    value: widget.state == PinState.dragging ? 1 : 0,
  );

  @override
  void didUpdateWidget(AnimatedPin oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state == widget.state) return;
    switch (widget.state) {
      case PinState.dragging:
        _moveTo(1, PickerMotion.lift, Curves.easeOutCubic);
      case PinState.idle:
        if (_lift.value > 0) PickerSkin.of(context).pinDropFeedback();
        _moveTo(0, PickerMotion.drop, Curves.bounceOut);
      case PinState.preparing:
        _lift.value = 0;
    }
  }

  void _moveTo(double target, Duration duration, Curve curve) {
    if (PickerMotion.reduced(context)) {
      _lift.value = target;
    } else {
      _lift.animateTo(target, duration: duration, curve: curve);
    }
  }

  @override
  void dispose() {
    _lift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.state == PinState.preparing) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _lift,
      child: widget.child ?? PickerSkin.of(context).pinHead(context),
      builder: (context, pin) {
        final t = _lift.value;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              bottom: -3,
              child: Opacity(
                opacity: (1 - .5 * t).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 1 - .45 * t,
                  child: const _GroundShadow(),
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(0, -_liftHeight * t),
              child: pin,
            ),
          ],
        );
      },
    );
  }
}

/// The soft oval the pin casts on the map.
class _GroundShadow extends StatelessWidget {
  const _GroundShadow();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 6,
      decoration: const BoxDecoration(
        color: Color(0x47000000),
        borderRadius: BorderRadius.all(Radius.elliptical(8, 3)),
      ),
    );
  }
}
