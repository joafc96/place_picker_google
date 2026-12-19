import 'package:material_ui/material_ui.dart';

import 'package:place_picker_google/src/widgets/skin/picker_motion.dart';
import 'package:place_picker_google/src/widgets/skin/picker_skin.dart';

/// Pulses its [child], a layout of [SkeletonBar]s and [SkeletonDot]s, while
/// something loads. A screen reader announces [label] once.
///
/// Holds still under Reduce Motion.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.label, required this.child});

  /// What a screen reader announces while loading.
  final String label;

  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: PickerMotion.pulse,
    lowerBound: .45,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (PickerMotion.reduced(context)) {
      _pulse
        ..stop()
        ..value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(opacity: _pulse, child: widget.child),
      ),
    );
  }
}

/// A rounded bar standing in for a line of text.
class SkeletonBar extends StatelessWidget {
  const SkeletonBar({super.key, required this.widthFactor, this.height = 14});

  /// Share of the available width the bar takes.
  final double widthFactor;

  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: PickerSkin.of(context).skeletonColor(context),
          borderRadius: BorderRadius.circular(height / 2),
        ),
      ),
    );
  }
}

/// A circle standing in for an icon.
class SkeletonDot extends StatelessWidget {
  const SkeletonDot({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: PickerSkin.of(context).skeletonColor(context),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Two bars where the place name and address will appear.
class AddressSkeleton extends StatelessWidget {
  const AddressSkeleton({super.key, required this.label});

  /// What a screen reader announces while loading.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: label,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 4),
          SkeletonBar(widthFactor: .6, height: 18),
          SizedBox(height: 10),
          SkeletonBar(widthFactor: .85),
          SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// [count] list rows, an icon and two lines each, where search results or
/// nearby places will appear.
class RowsSkeleton extends StatelessWidget {
  const RowsSkeleton({
    super.key,
    required this.label,
    this.count = 3,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  });

  /// What a screen reader announces while loading.
  final String label;

  final int count;

  /// Padding of each row, to line up with the rows that replace it.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // Bar widths vary per row so the placeholder doesn't look like a grid.
    const widths = [.7, .5, .62];
    return Skeleton(
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: padding,
              child: Row(
                children: [
                  const SkeletonDot(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBar(widthFactor: widths[i % widths.length]),
                        const SizedBox(height: 8),
                        SkeletonBar(
                          widthFactor: widths[(i + 1) % widths.length] + .2,
                          height: 11,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
