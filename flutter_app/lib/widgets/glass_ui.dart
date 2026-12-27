import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Ambient background canvas that lets crystal-clear Liquid Glass & Soft Gradient shine.
class AppBackdrop extends StatelessWidget {
  final Widget child;
  const AppBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    if (c.isSoftGradient) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE7F2EE),
              Color(0xFFECF1F7),
              Color(0xFFF4EFEA),
              Color(0xFFE8F3EF),
            ],
            stops: [0.0, 0.38, 0.72, 1.0],
          ),
        ),
        child: child,
      );
    }

    if (c.isGlass) {
      return Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF04060A),
                  Color(0xFF080B13),
                  Color(0xFF05070C),
                ],
              ),
            ),
          ),
          // Sculptural sleek dark light ribbons behind the crystal glass so clear refraction is visible
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _LiquidAmbientPainter()),
            ),
          ),
          child,
        ],
      );
    }

    return Container(color: c.bgPage, child: child);
  }
}

class _LiquidAmbientPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Sleek diagonal silver-ice refraction ribbon sweeping behind hero & top cards
    final ribbon1 = Path()
      ..moveTo(-size.width * 0.15, size.height * 0.24)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.04,
        size.width * 0.68,
        size.height * 0.30,
        size.width * 1.15,
        size.height * 0.10,
      );
    canvas.drawPath(
      ribbon1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.22
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 42)
        ..shader = const LinearGradient(
          colors: [
            Color(0x00000000),
            Color(0x3660A5FA),
            Color(0x42E2E8F0),
            Color(0x2838BDF8),
            Color(0x00000000),
          ],
          stops: [0.0, 0.25, 0.52, 0.78, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.42)),
    );

    // 2. Sculptural silk violet-rose curve sweeping across mid screen (gives clear glass rich refraction)
    final ribbon2 = Path()
      ..moveTo(-size.width * 0.1, size.height * 0.56)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.40,
        size.width * 0.58,
        size.height * 0.66,
        size.width * 1.12,
        size.height * 0.48,
      );
    canvas.drawPath(
      ribbon2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.20
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 46)
        ..shader = const LinearGradient(
          colors: [
            Color(0x00000000),
            Color(0x2E818CF8),
            Color(0x30C084FC),
            Color(0x24F472B6),
            Color(0x00000000),
          ],
          stops: [0.0, 0.24, 0.52, 0.76, 1.0],
        ).createShader(Rect.fromLTWH(0, size.height * 0.34, size.width, size.height * 0.42)),
    );

    // 3. Soft cool teal-silver horizon sheen behind bottom navigation bar
    final orbBottom = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0x3038BDF8),
          Color(0x1C34D399),
          Color(0x00000000),
        ],
        stops: [0.0, 0.48, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.52, size.height * 0.90),
        radius: size.width * 0.68,
      ));
    canvas.drawCircle(Offset(size.width * 0.52, size.height * 0.90), size.width * 0.68, orbBottom);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Specular directional glass bevel rim + whisper-thin top highlight curve
/// (creates the unmistakable crystal-clear iOS/macOS Liquid Glass edge without foggy fill).
class _LiquidGlassRimPainter extends CustomPainter {
  final double radius;
  final bool lit;
  final bool isCircle;

  const _LiquidGlassRimPainter({
    required this.radius,
    required this.lit,
    this.isCircle = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = isCircle
        ? RRect.fromRectAndRadius(rect.deflate(0.6), Radius.circular(size.shortestSide / 2))
        : RRect.fromRectAndRadius(rect.deflate(0.6), Radius.circular(radius));

    // 1. Directional specular glass edge (bright crystal corners top-left & bottom-right)
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = lit ? 1.2 : 1.0
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: lit
            ? const [
                Color(0xD9FFFFFF),
                Color(0x33FFFFFF),
                Color(0x1AE2E8F0),
                Color(0x99FFFFFF),
              ]
            : const [
                Color(0x75FFFFFF),
                Color(0x1CFFFFFF),
                Color(0x12FFFFFF),
                Color(0x47FFFFFF),
              ],
        stops: const [0.0, 0.34, 0.68, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, rimPaint);

    // 2. Whisper-thin specular top reflection glint (1px inner hairline catching overhead light)
    final innerRRect = isCircle
        ? RRect.fromRectAndRadius(rect.deflate(1.6), Radius.circular((size.shortestSide / 2) - 1))
        : RRect.fromRectAndRadius(rect.deflate(1.6), Radius.circular(math.max(0, radius - 1)));
    final topGlint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lit ? const Color(0x4AFFFFFF) : const Color(0x26FFFFFF),
          const Color(0x00FFFFFF),
        ],
        stops: const [0.0, 0.32],
      ).createShader(rect);
    canvas.drawRRect(innerRRect, topGlint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.lit != lit || oldDelegate.isCircle != isCircle;
}

/// Satisfying volume-preserving soft-jelly squash-and-stretch tap wrapper with haptic tick.
class JellyTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius? borderRadius;
  final bool enableHaptic;

  const JellyTap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius,
    this.enableHaptic = true,
  });

  @override
  State<JellyTap> createState() => _JellyTapState();
}

class _JellyTapState extends State<JellyTap> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleX;
  late final Animation<double> _scaleY;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 95),
      reverseDuration: const Duration(milliseconds: 480),
    );
    // True volume-preserving jelly squash: flattens Y while gently expanding X, then rebounds elastically!
    _scaleX = Tween<double>(begin: 1.0, end: 1.045).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic, reverseCurve: Curves.elasticOut),
    );
    _scaleY = Tween<double>(begin: 1.0, end: 0.915).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic, reverseCurve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onDown(TapDownDetails _) {
    if (widget.onTap == null && widget.onLongPress == null) return;
    _ctrl.forward();
  }

  void _onUp(TapUpDetails _) {
    _ctrl.reverse();
  }

  void _onCancel() {
    _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onDown,
      onTapUp: _onUp,
      onTapCancel: _onCancel,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.enableHaptic) HapticFeedback.selectionClick();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              if (widget.enableHaptic) HapticFeedback.mediumImpact();
              widget.onLongPress!();
            },
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (ctx, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(_scaleX.value, _scaleY.value, 1.0),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Crystal-clear Liquid Glass card in `modern_glass`, frosted veil in `soft_gradient`, clean surface in `light`/`dark`.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool glowing;
  final bool subtle;
  final double blurSigma;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.glowing = false,
    this.subtle = false,
    this.blurSigma = 7.0,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (c.isGlass) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: CustomPaint(
            foregroundPainter: _LiquidGlassRimPainter(radius: radius, lit: glowing),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                // Crystal-clear dark smoked glass base — ZERO milky white veil or inner box-shadow fog!
                gradient: glowing
                    ? const RadialGradient(
                        center: Alignment(0.0, -0.15),
                        radius: 1.15,
                        colors: [
                          Color(0x24FFFFFF),
                          Color(0x10E2EEFF),
                          Color(0x45090D16),
                        ],
                        stops: [0.0, 0.45, 1.0],
                      )
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: subtle
                            ? const [
                                Color(0x380B0F19),
                                Color(0x28070A12),
                              ]
                            : const [
                                Color(0x12FFFFFF),
                                Color(0x40090D16),
                                Color(0x52060910),
                              ],
                        stops: subtle ? const [0.0, 1.0] : const [0.0, 0.22, 1.0],
                      ),
              ),
              child: child,
            ),
          ),
        ),
      );
    }

    if (c.isSoftGradient) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: padding,
        decoration: BoxDecoration(
          color: subtle ? c.bgSubtle : c.bgCard,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: glowing ? c.brand : c.border, width: glowing ? 1.4 : 1),
          boxShadow: subtle
              ? null
              : const [
                  BoxShadow(color: Color(0x10142420), blurRadius: 14, offset: Offset(0, 4)),
                ],
        ),
        child: child,
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: padding,
      decoration: BoxDecoration(
        color: subtle ? c.bgSubtle : c.bgCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: glowing ? c.brand : c.border, width: glowing ? 1.4 : 1),
      ),
      child: child,
    );
  }
}

/// Crystal-clear circular Liquid Glass orb (used for FAB & circular send button).
class GlassOrbButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double size;

  const GlassOrbButton({
    super.key,
    required this.child,
    required this.onTap,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return JellyTap(
      onTap: onTap,
      child: c.isGlass
          ? ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                child: CustomPaint(
                  foregroundPainter: _LiquidGlassRimPainter(
                    radius: size / 2,
                    lit: true,
                    isCircle: true,
                  ),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: Alignment(-0.25, -0.30),
                        radius: 0.95,
                        colors: [
                          Color(0x28FFFFFF),
                          Color(0x5C0E1320),
                          Color(0x78070A12),
                        ],
                        stops: [0.0, 0.52, 1.0],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: child,
                  ),
                ),
              ),
            )
          : Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: c.brand,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(color: Color(0x380A5C44), blurRadius: 14, offset: Offset(0, 6)),
                ],
              ),
              alignment: Alignment.center,
              child: child,
            ),
    );
  }
}

/// Interactive chip/pill: crystal-clear dark smoked glass by default, and when selected
/// emits a silky-soft white neon glow that gently reflects across the clear liquid glass.
class GlassChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final VoidCallback? onClear;

  const GlassChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (c.isGlass) {
      final textColor = selected ? Colors.white : const Color(0xFF7D889C);
      final textShadows = selected ? c.activeNeonShadows : null;

      return JellyTap(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: CustomPaint(
              foregroundPainter: _LiquidGlassRimPainter(radius: 13, lit: selected),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.fromLTRB(12, 8, onClear != null ? 6 : 12, 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: selected
                      ? const RadialGradient(
                          center: Alignment.center,
                          radius: 1.1,
                          colors: [
                            Color(0x2BFFFFFF),
                            Color(0x12E2EEFF),
                            Color(0x380A0E18),
                          ],
                          stops: [0.0, 0.50, 1.0],
                        )
                      : const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0x0DFFFFFF), Color(0x45090C14)],
                          stops: [0.0, 0.35],
                        ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 14, color: textColor, shadows: textShadows),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: textColor,
                        shadows: textShadows,
                      ),
                    ),
                    if (onClear != null) ...[
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: onClear,
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(Icons.close, size: 14, color: textColor),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final textColor = selected ? Colors.white : c.inkSecondary;
    return JellyTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.fromLTRB(12, 8, onClear != null ? 6 : 12, 8),
        decoration: BoxDecoration(
          color: selected ? c.brand : c.bgSubtle,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? c.brand : c.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: textColor),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: textColor,
              ),
            ),
            if (onClear != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onClear,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(Icons.close, size: 14, color: textColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Directional soft-jelly page switcher when navigating between Beranda, Cicilan, Wishlist, AI, and Setelan.
class JellyTabSwitcher extends StatefulWidget {
  final int currentIndex;
  final Widget child;

  const JellyTabSwitcher({
    super.key,
    required this.currentIndex,
    required this.child,
  });

  @override
  State<JellyTabSwitcher> createState() => _JellyTabSwitcherState();
}

class _JellyTabSwitcherState extends State<JellyTabSwitcher> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant JellyTabSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _direction = widget.currentIndex > oldWidget.currentIndex ? 1 : -1;
      _ctrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = _ctrl.value;
        if (t >= 0.999) return child!;

        // Smooth glide with subtle overshoot
        final slideCurve = Curves.easeOutCubic.transform(t);
        final opacity = Curves.easeOut.transform((t * 2.6).clamp(0.0, 1.0));

        // Damped harmonic jelly squash-and-stretch settle (clearly felt & silky smooth!)
        final decay = math.exp(-5.0 * t);
        final wave = math.sin(t * math.pi * 2.5);
        final jellyDelta = decay * wave * 0.055;
        final scaleX = 1.0 + jellyDelta;
        final scaleY = 1.0 - (jellyDelta * 0.85);

        // Directional horizontal travel that springs slightly past center then settles
        final dx = _direction * (1.0 - slideCurve) * 28.0 - (_direction * decay * wave * 6.0);

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Crystal-clear Liquid Glass Bottom Navigation Bar with a real gliding, stretching & wobbling
/// liquid-jelly pill indicator across Beranda, Cicilan, Wishlist, AI, and Setelan.
class GlassBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const GlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  @override
  State<GlassBottomNav> createState() => _GlassBottomNavState();
}

class _GlassBottomNavState extends State<GlassBottomNav> with SingleTickerProviderStateMixin {
  late final AnimationController _glideCtrl;
  double _fromIndex = 0;
  double _toIndex = 0;

  static const _items = [
    (Icons.home_outlined, Icons.home, 'Beranda'),
    (Icons.credit_card_outlined, Icons.credit_card, 'Cicilan'),
    (Icons.card_giftcard_outlined, Icons.card_giftcard, 'Wishlist'),
    (Icons.auto_awesome_outlined, Icons.auto_awesome, 'AI'),
    (Icons.settings_outlined, Icons.settings, 'Setelan'),
  ];

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.currentIndex.toDouble();
    _toIndex = widget.currentIndex.toDouble();
    _glideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant GlassBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      final curPos = _lerpPos(_glideCtrl.value);
      _fromIndex = curPos;
      _toIndex = widget.currentIndex.toDouble();
      _glideCtrl.forward(from: 0.0);
    }
  }

  double _lerpPos(double t) {
    final eased = Curves.easeOutBack.transform(t.clamp(0.0, 1.0));
    return _fromIndex + (_toIndex - _fromIndex) * eased;
  }

  @override
  void dispose() {
    _glideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bottomPad = MediaQuery.of(context).padding.bottom;

    final innerRow = SizedBox(
      height: 54,
      child: LayoutBuilder(
        builder: (ctx, constraints) {
          final itemW = constraints.maxWidth / _items.length;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Gliding Liquid Jelly Capsule Indicator
              AnimatedBuilder(
                animation: _glideCtrl,
                builder: (ctx, _) {
                  final t = _glideCtrl.value;
                  final pos = _lerpPos(t);
                  final dist = (_toIndex - _fromIndex).abs().clamp(0.0, 4.0);

                  // Liquid droplet physics: stretches wide mid-glide, squishes tall & wobbles softly on landing!
                  double scaleX = 1.0;
                  double scaleY = 1.0;
                  if (t < 0.999 && dist > 0.01) {
                    // Mid-flight stretch bell (peaks around t = 0.26)
                    final stretch = math.sin(math.min(1.0, t / 0.55) * math.pi) * (0.14 + 0.05 * dist);
                    // Post-landing damped jelly wobble
                    final wobble = math.exp(-5.2 * t) * math.sin(t * math.pi * 3.0) * 0.11;
                    scaleX = (1.0 + stretch - wobble).clamp(0.84, 1.38);
                    scaleY = (1.0 - stretch * 0.55 + wobble * 0.90).clamp(0.78, 1.18);
                  }

                  final left = (pos * itemW).clamp(0.0, constraints.maxWidth - itemW);

                  return Positioned(
                    left: left + 2,
                    top: 1,
                    width: itemW - 4,
                    height: 52,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
                      child: c.isGlass
                          ? CustomPaint(
                              foregroundPainter: const _LiquidGlassRimPainter(radius: 17, lit: true),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(17),
                                  // Crystal-clear glass pill with silky radial white light reflection (ZERO grey fog!)
                                  gradient: const RadialGradient(
                                    center: Alignment.center,
                                    radius: 0.95,
                                    colors: [
                                      Color(0x2EFFFFFF),
                                      Color(0x14E2EEFF),
                                      Color(0x1F0C111E),
                                    ],
                                    stops: [0.0, 0.50, 1.0],
                                  ),
                                ),
                              ),
                            )
                          : DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                color: c.brandSoft,
                                border: Border.all(color: c.brandBorder),
                              ),
                            ),
                    ),
                  );
                },
              ),
              // 5 Interactive Nav Tabs
              Row(
                children: [
                  for (var i = 0; i < _items.length; i++)
                    Expanded(
                      child: _NavJellyItem(
                        icon: _items[i].$1,
                        selectedIcon: _items[i].$2,
                        label: _items[i].$3,
                        selected: widget.currentIndex == i,
                        onTap: () => widget.onSelect(i),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );

    if (c.isGlass) {
      return Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 8 + (bottomPad > 0 ? bottomPad * 0.45 : 0)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: CustomPaint(
              foregroundPainter: const _LiquidGlassRimPainter(radius: 24, lit: false),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x14FFFFFF),
                      Color(0x5C070A12),
                      Color(0x7505070D),
                    ],
                    stops: [0.0, 0.25, 1.0],
                  ),
                ),
                child: innerRow,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(8, 6, 8, 6 + bottomPad),
      decoration: BoxDecoration(
        color: c.isSoftGradient ? const Color(0xE0FFFFFF) : c.bgCard,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: innerRow,
    );
  }
}

class _NavJellyItem extends StatefulWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavJellyItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_NavJellyItem> createState() => _NavJellyItemState();
}

class _NavJellyItemState extends State<_NavJellyItem> with SingleTickerProviderStateMixin {
  late final AnimationController _popCtrl;

  @override
  void initState() {
    super.initState();
    _popCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant _NavJellyItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.selected && widget.selected) {
      _popCtrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _popCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isGlass = c.isGlass;
    final fg = isGlass
        ? (widget.selected ? Colors.white : const Color(0xFF7B869B))
        : (widget.selected ? c.brandInk : c.inkSecondary);
    final shadows = (isGlass && widget.selected) ? c.activeNeonShadows : null;

    return JellyTap(
      onTap: widget.onTap,
      child: Center(
        child: AnimatedBuilder(
          animation: _popCtrl,
          builder: (ctx, child) {
            final t = _popCtrl.value;
            double sx = 1.0;
            double sy = 1.0;
            if (widget.selected && t < 0.999) {
              final wobble = math.exp(-5.0 * t) * math.sin(t * math.pi * 3.0) * 0.16;
              sx = 1.0 - wobble;
              sy = 1.0 + wobble;
            }
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(sx, sy, 1.0),
              child: child,
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.selected ? widget.selectedIcon : widget.icon,
                size: widget.selected ? 21 : 20,
                color: fg,
                shadows: shadows,
              ),
              const SizedBox(height: 3),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
                  color: fg,
                  shadows: shadows,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
