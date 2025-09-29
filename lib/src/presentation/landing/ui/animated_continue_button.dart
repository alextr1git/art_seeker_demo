import 'package:flutter/material.dart';

import '../const/landing_animations_const.dart';

/// Controller value maps to scale delta: scale = 1.0 + value
/// lowerBound allows press sink; upperBound allows hover growth

class AnimatedContinueButton extends StatefulWidget {
  const AnimatedContinueButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<AnimatedContinueButton> createState() => _AnimatedContinueButtonState();
}

class _AnimatedContinueButtonState extends State<AnimatedContinueButton>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _glowController;
  bool _hovering = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: kLandingAnimDurationMs),
      reverseDuration:
          const Duration(milliseconds: kLandingAnimReverseDurationMs),
      lowerBound: kLandingAnimLowerBound,
      upperBound: kLandingAnimUpperBound,
      value: kLandingAnimZero,
    );

    // Continuous rotation for the gradient "light" behind/border
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _animateTo(double target) async {
    try {
      await _controller.animateTo(
        target,
        curve: Curves.easeOutCubic,
      );
    } catch (_) {}
  }

  void _onHover(bool hovering) {
    _hovering = hovering;
    _animateTo(hovering ? kLandingHoverDelta : kLandingAnimZero);
  }

  void _onTapDown(TapDownDetails details) {
    _animateTo(kLandingPressDelta);
  }

  void _onTapUp(TapUpDetails details) {
    _animateTo(_hovering ? kLandingHoverDelta : kLandingAnimZero);
  }

  void _onTapCancel() {
    _animateTo(_hovering ? kLandingHoverDelta : kLandingAnimZero);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color surface = theme.colorScheme.surface;

    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable?>[_controller, _glowController]),
          builder: (BuildContext context, Widget? _) {
            final double scale = kLandingAnimDefaultScale + _controller.value;

            // Hover/press modulation 0..1 across controller bounds
            final double mod = landingAnimMod(_controller.value);

            // Rotate gradient; speed up subtly on hover
            final double speed = landingSpinSpeed(mod); // 1x..3x
            final double spin =
                landingSpinRadians(_glowController, cyclesPerPeriod: speed);
            final double rotation =
                landingGradientRotation(spin, mod); // subtle sway

            // Stronger glow on hover
            final double glowOpacity = landingGlowOpacity(mod); // 0.25..1.0

            // Animate border thickness a bit on hover
            final double borderPad = landingBorderPad(mod);

            return Transform.scale(
              scale: scale,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(kLandingBorderRadius),
                  gradient: SweepGradient(
                    colors: kLandingGradientColors,
                    stops: kLandingGradientStops,
                    transform: GradientRotation(rotation),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: kLandingGradientColors[1]
                          .withValues(alpha: 0.20 + 0.30 * mod),
                      blurRadius: 12.0 + 16.0 * mod,
                      spreadRadius: 1.0 + 2.0 * mod,
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(borderPad),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: <Widget>[
                      // Soft glow behind the button, matching the gradient border
                      Opacity(
                        opacity: glowOpacity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(kLandingBorderRadius - 1),
                            gradient: RadialGradient(
                              colors: <Color>[
                                kLandingGradientColors[1].withAlpha(155),
                                kLandingGradientColors[3].withAlpha(100),
                                Colors.transparent,
                              ],
                              stops: const <double>[0.2, 0.6, 1.0],
                            ),
                          ),
                          child: const SizedBox(),
                        ),
                      ),
                      // Card-like surface under the FilledButton so the border reads clearly
                      Container(
                        height: 250,
                        width: 250,
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius:
                              BorderRadius.circular(kLandingBorderRadius - 2),
                        ),
                        child: FilledButton.tonal(
                          onPressed: widget.onTap,
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  kLandingBorderRadius - 4),
                            ),
                          ),
                          child: const Text('Continue'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
