import 'package:material_ui/material_ui.dart';

import '../motion.dart';

/// Fait apparaître son enfant en fondu, avec un léger glissement vers le haut
/// décalé selon sa position dans la liste.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.slide = 14,
    this.enabled = true,
  });

  final Widget child;
  final int index;
  final double slide;
  final bool enabled;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  static const int _maxStagger = 8;

  late final int _slot = widget.index.clamp(0, _maxStagger);
  late final Duration _duration = Motion.base + Motion.stagger * _slot;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      Motion.stagger.inMilliseconds * _slot / _duration.inMilliseconds,
      1,
      curve: Motion.curve,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.enabled) {
      _controller.value = 1;
      return;
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, child) {
        final value = _progress.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, widget.slide * (1 - value)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
