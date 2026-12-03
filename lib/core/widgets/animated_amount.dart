import 'package:material_ui/material_ui.dart';

import '../format/money.dart';
import '../motion.dart';
import 'reveal.dart';

/// Montant animé : apparition en fondu puis décompte de 0 jusqu'à la valeur.
class AnimatedAmount extends StatelessWidget {
  const AnimatedAmount({
    super.key,
    required this.cents,
    this.style,
    this.prefix = '',
    this.count = true,
    this.duration = const Duration(milliseconds: 900),
    this.reveal = true,
  });

  final int cents;
  final TextStyle? style;

  /// Préfixe affiché devant le montant (par exemple « + »).
  final String prefix;

  /// Décompte de 0 à la valeur.
  final bool count;
  final Duration duration;

  /// Désactivable quand le montant est déjà porté par un autre [Reveal].
  final bool reveal;

  @override
  Widget build(BuildContext context) {
    final Widget text = count
        ? TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: cents),
            duration: duration,
            curve: Motion.curve,
            builder: (context, value, _) =>
                Text('$prefix${formatCents(value)}', style: style),
          )
        : Text('$prefix${formatCents(cents)}', style: style);
    if (!reveal) return text;
    return Reveal(slide: 10, child: text);
  }
}

/// Barre de progression animée : remplissage progressif et reflet qui balaye
/// la barre à l'apparition puis à chaque changement de valeur.
class AnimatedProgress extends StatefulWidget {
  const AnimatedProgress({
    super.key,
    required this.value,
    required this.color,
    this.height = 8,
    this.background,
  });

  final double value;
  final Color color;
  final double height;
  final Color? background;

  @override
  State<AnimatedProgress> createState() => _AnimatedProgressState();
}

class _AnimatedProgressState extends State<AnimatedProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: Motion.slow + Motion.fast,
  );

  @override
  void initState() {
    super.initState();
    _sheen.forward();
  }

  @override
  void didUpdateWidget(covariant AnimatedProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _sheen.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.height),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: widget.value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 1000),
        curve: Motion.curve,
        builder: (context, animated, _) {
          return Stack(
            children: [
              LinearProgressIndicator(
                value: animated,
                minHeight: widget.height,
                color: widget.color,
                backgroundColor:
                    widget.background ?? scheme.surfaceContainerHighest,
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _sheen,
                    builder: (context, _) {
                      final progress = _sheen.value;
                      if (progress <= 0 || progress >= 1) {
                        return const SizedBox.shrink();
                      }
                      return Align(
                        alignment: Alignment(-1.8 + 3.6 * progress, 0),
                        child: FractionallySizedBox(
                          widthFactor: 0.3,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: 0.55),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
