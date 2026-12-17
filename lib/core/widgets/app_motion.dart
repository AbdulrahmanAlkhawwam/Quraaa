import 'package:flutter/material.dart';

/// Entrance motion: the child fades in and rises a little, once, when it is
/// first built. In lists, pass [index] so items arrive one after another;
/// the stagger is capped so long lists never feel slow.
class AppEntrance extends StatefulWidget {
  const AppEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 24,
    this.axis = Axis.vertical,
  });

  final Widget child;

  /// Position in a list; each step delays the start by 45 ms (up to 8 steps).
  final int index;

  /// How far, in logical pixels, the child travels while fading in.
  final double offset;
  final Axis axis;

  @override
  State<AppEntrance> createState() => _AppEntranceState();
}

class _AppEntranceState extends State<AppEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    final int step = widget.index.clamp(0, 8);
    if (step == 0) {
      _controller.forward();
    } else {
      Future<void>.delayed(Duration(milliseconds: 45 * step), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respect the system "remove animations" setting.
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double t = _curve.value;
        final double shift = (1 - t) * widget.offset;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: widget.axis == Axis.vertical
                ? Offset(0, shift)
                : Offset(
                    Directionality.of(context) == TextDirection.rtl
                        ? -shift
                        : shift,
                    0,
                  ),
            child: child,
          ),
        );
      },
    );
  }
}

/// Press feedback for cards and tiles: the child shrinks slightly while a
/// finger is down and springs back on release. Taps still reach the child.
class AppPressable extends StatefulWidget {
  const AppPressable({super.key, required this.child, this.scale = 0.97});

  final Widget child;
  final double scale;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: Duration(milliseconds: _down ? 90 : 220),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
