import 'package:flutter/material.dart';

import '../theme/aura_theme.dart';

/// Effet de pression subtil et réactif sur n'importe quel bouton ou carte.
class PressScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const PressScaleButton({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
  });

  @override
  State<PressScaleButton> createState() => _PressScaleButtonState();
}

class _PressScaleButtonState extends State<PressScaleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: widget.onTap != null
          ? (_) => setState(() => _pressed = true)
          : null,
      onTapUp: widget.onTap != null
          ? (_) => setState(() => _pressed = false)
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Apparition progressive (Fade + léger Slide) avec délai optionnel par index.
class StaggeredFadeSlide extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration baseDuration;

  const StaggeredFadeSlide({
    super.key,
    required this.child,
    this.index = 0,
    this.baseDuration = const Duration(milliseconds: 340),
  });

  @override
  Widget build(BuildContext context) {
    final disable = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disable) return child;

    final delayMs = (index * 45).clamp(0, 260);
    final totalDuration = Duration(
      milliseconds: baseDuration.inMilliseconds + delayMs,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: totalDuration,
      curve: Curves.easeOutCubic,
      builder: (context, value, widgetChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }
}

/// Effet Shimmer élégant pour les états de chargement (skeleton loading).
class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = -1.0 + 3.0 * _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(slide - 0.8, 0),
              end: Alignment(slide + 0.8, 0),
              colors: const [
                AuraColors.creamBeige,
                AuraColors.ivoryWhite,
                AuraColors.creamBeige,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Lance une miniature animée du produit qui vole vers l'icône du panier.
void launchFlyToCartAnimation({
  required BuildContext context,
  required Offset startOffset,
  required Offset endOffset,
  required String? imagePath,
  VoidCallback? onArrived,
}) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) {
    onArrived?.call();
    return;
  }

  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => _FlyToCartItem(
      start: startOffset,
      end: endOffset,
      imagePath: imagePath,
      onComplete: () {
        entry.remove();
        onArrived?.call();
      },
    ),
  );

  overlay.insert(entry);
}

class _FlyToCartItem extends StatefulWidget {
  final Offset start;
  final Offset end;
  final String? imagePath;
  final VoidCallback onComplete;

  const _FlyToCartItem({
    required this.start,
    required this.end,
    required this.imagePath,
    required this.onComplete,
  });

  @override
  State<_FlyToCartItem> createState() => _FlyToCartItemState();
}

class _FlyToCartItemState extends State<_FlyToCartItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 520),
          )
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              widget.onComplete();
            }
          })
          ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeInOutCubic.transform(_controller.value);
          // Trajectoire courbe élégante vers le haut
          final control = Offset(
            (widget.start.dx + widget.end.dx) / 2,
            (widget.start.dy < widget.end.dy
                    ? widget.start.dy
                    : widget.end.dy) -
                90,
          );
          final inv = 1.0 - t;
          final dx =
              inv * inv * widget.start.dx +
              2 * inv * t * control.dx +
              t * t * widget.end.dx;
          final dy =
              inv * inv * widget.start.dy +
              2 * inv * t * control.dy +
              t * t * widget.end.dy;
          final size = 46.0 * (1.0 - 0.55 * t);

          return Positioned(
            left: dx - size / 2,
            top: dy - size / 2,
            child: Opacity(
              opacity: (1.0 - 0.25 * t).clamp(0.0, 1.0),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AuraColors.champagneGold, width: 2),
                  boxShadow: AuraStyles.goldGlowShadow(0.45),
                  color: AuraColors.ivoryWhite,
                ),
                clipBehavior: Clip.antiAlias,
                child: widget.imagePath != null
                    ? Image.asset(
                        widget.imagePath!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.shopping_bag_rounded,
                          size: 18,
                          color: AuraColors.deepBurgundy,
                        ),
                      )
                    : const Icon(
                        Icons.card_giftcard_rounded,
                        size: 18,
                        color: AuraColors.deepBurgundy,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
