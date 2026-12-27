import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Ambient background canvas: pure OLED obsidian black in `modern_glass` wrapped in
/// RepaintBoundary so it rasterizes ONCE and costs 0ms during scrolling or tab switching.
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
          const RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF020305),
                    Color(0xFF04060A),
                    Color(0xFF020305),
                  ],
                ),
              ),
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
  const _LiquidAmbientPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x1494A3B8), Color(0x00000000)],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.85, size.height * 0.12),
        radius: size.width * 0.55,
      ));
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.12), size.width * 0.55, p1);

    final p2 = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x1264748B), Color(0x00000000)],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.18, size.height * 0.78),
        radius: size.width * 0.52,
      ));
    canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.78), size.width * 0.52, p2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Border-ONLY luminous crystal glass rim painter (GPU-optimized: single feathered stroke + crisp rim).
/// Leaves the entire center 100% pure crystal transparent — zero white fog in the middle.
class LiquidGlassRimPainter extends CustomPainter {
  final double radius;
  final bool lit;
  final bool softRim;
  final bool isCircle;
  final bool strongRing;

  const LiquidGlassRimPainter({
    required this.radius,
    required this.lit,
    this.softRim = false,
    this.isCircle = false,
    this.strongRing = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = isCircle ? size.shortestSide / 2 : radius;
    final rrect = RRect.fromRectAndRadius(rect.deflate(0.6), Radius.circular(r));

    if (lit || softRim) {
      // 1. Single GPU-efficient feathered neon halo strictly along the border stroke
      final outerGlow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strongRing ? 6.5 : (lit ? 4.8 : 3.2)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, strongRing ? 7.5 : (lit ? 5.5 : 4.0))
        ..color = strongRing
            ? const Color(0x66FFFFFF)
            : (lit ? const Color(0x4AFFFFFF) : const Color(0x28FFFFFF));
      canvas.drawRRect(rrect, outerGlow);

      // 2. Razor-sharp specular crystal glass border stroke
      final crispRim = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strongRing ? 1.6 : (lit ? 1.3 : 1.05)
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: strongRing
              ? const [
                  Color(0xFFFFFFFF),
                  Color(0xBFE6F2FF),
                  Color(0xA6FFFFFF),
                  Color(0xF5FFFFFF),
                ]
              : (lit
                  ? const [
                      Color(0xFAFFFFFF),
                      Color(0x8CE2EEFF),
                      Color(0x75FFFFFF),
                      Color(0xEBFFFFFF),
                    ]
                  : const [
                      Color(0x9EFFFFFF),
                      Color(0x3BFFFFFF),
                      Color(0x30FFFFFF),
                      Color(0x7AFFFFFF),
                    ]),
          stops: const [0.0, 0.35, 0.68, 1.0],
        ).createShader(rect);
      canvas.drawRRect(rrect, crispRim);
    } else {
      final mutedRim = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0x2EFFFFFF),
            Color(0x14FFFFFF),
            Color(0x10FFFFFF),
            Color(0x22FFFFFF),
          ],
          stops: [0.0, 0.35, 0.70, 1.0],
        ).createShader(rect);
      canvas.drawRRect(rrect, mutedRim);
    }
  }

  @override
  bool shouldRepaint(covariant LiquidGlassRimPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.lit != lit ||
      oldDelegate.softRim != softRim ||
      oldDelegate.isCircle != isCircle ||
      oldDelegate.strongRing != strongRing;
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
      duration: const Duration(milliseconds: 85),
      reverseDuration: const Duration(milliseconds: 440),
    );
    _scaleX = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic, reverseCurve: Curves.elasticOut),
    );
    _scaleY = Tween<double>(begin: 1.0, end: 0.92).animate(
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
        builder: (ctx, child) {
          if (_ctrl.value == 0.0) return child!;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(_scaleX.value, _scaleY.value, 1.0),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Crystal-clear 120fps Liquid Glass card (NO per-card BackdropFilter render-pass overhead!).
/// Center stays 100% crystal transparent over the obsidian canvas; glow lives strictly on the rim.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool glowing;
  final bool softRim;
  final bool subtle;
  final double blurSigma;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.glowing = false,
    this.softRim = true,
    this.subtle = false,
    this.blurSigma = 5.0,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (c.isGlass) {
      return CustomPaint(
        foregroundPainter: LiquidGlassRimPainter(
          radius: radius,
          lit: glowing,
          softRim: !glowing && softRim && !subtle,
        ),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: subtle ? const Color(0x3604060A) : const Color(0x2104060B),
          ),
          child: child,
        ),
      );
    }

    if (c.isSoftGradient) {
      return Container(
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

    return Container(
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

/// Crystal-clear circular Liquid Glass orb (isolated in RepaintBoundary so its small BackdropFilter is ultra-cheap).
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
          ? RepaintBoundary(
              child: CustomPaint(
                foregroundPainter: LiquidGlassRimPainter(
                  radius: size / 2,
                  lit: true,
                  isCircle: true,
                  strongRing: true,
                ),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: Container(
                      width: size,
                      height: size,
                      color: const Color(0x5205070C),
                      alignment: Alignment.center,
                      child: child,
                    ),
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

/// Interactive chip/pill (120fps GPU-friendly: zero per-chip BackdropFilter overhead!):
/// - Unselected in `modern_glass`: pure dark transparent glass, muted dark grey text, subtle dark rim.
/// - Selected in `modern_glass`: 100% transparent center, luminous white border-ONLY rim, neon white text!
class GlassChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final VoidCallback? onClear;
  final bool alwaysLit;

  const GlassChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.onClear,
    this.alwaysLit = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (c.isGlass) {
      final isLit = selected || alwaysLit;
      final textColor = isLit ? Colors.white : c.inkInactive;
      final textShadows = isLit ? c.activeNeonShadows : null;

      return JellyTap(
        onTap: onTap,
        child: CustomPaint(
          foregroundPainter: LiquidGlassRimPainter(
            radius: 13,
            lit: selected,
            softRim: !selected && alwaysLit,
          ),
          child: Container(
            padding: EdgeInsets.fromLTRB(12, 8, onClear != null ? 6 : 12, 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: isLit ? const Color(0x1404060B) : const Color(0x3804060A),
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
                    fontWeight: isLit ? FontWeight.w600 : FontWeight.w500,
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
                      child: Icon(Icons.close, size: 14, color: textColor, shadows: textShadows),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    final textColor = selected ? Colors.white : c.inkSecondary;
    return JellyTap(
      onTap: onTap,
      child: Container(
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

/// 120 FPS kept-alive tab host with silky GPU-only directional jelly bounce!
/// Keeps all 5 tabs mounted in RepaintBoundary layers so switching back to Beranda
/// NEVER rebuilds the widget tree and NEVER flashes a black frame.
class JellyIndexedTabs extends StatefulWidget {
  final int currentIndex;
  final List<Widget> children;

  const JellyIndexedTabs({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  @override
  State<JellyIndexedTabs> createState() => _JellyIndexedTabsState();
}

class _JellyIndexedTabsState extends State<JellyIndexedTabs> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant JellyIndexedTabs oldWidget) {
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
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          _buildSlot(i, widget.children[i]),
      ],
    );
  }

  Widget _buildSlot(int index, Widget page) {
    final active = index == widget.currentIndex;
    return Offstage(
      offstage: !active,
      child: TickerMode(
        enabled: active,
        child: active
            ? AnimatedBuilder(
                animation: _ctrl,
                builder: (ctx, child) {
                  final t = _ctrl.value;
                  if (t >= 0.999) return child!;
                  final slideCurve = Curves.easeOutCubic.transform(t);
                  final decay = math.exp(-5.4 * t);
                  final wave = math.sin(t * math.pi * 2.4);
                  final jelly = decay * wave * 0.036;
                  final sx = 1.0 + jelly;
                  final sy = 1.0 - (jelly * 0.85);
                  final dx = _direction * (1.0 - slideCurve) * 20.0;
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.diagonal3Values(sx, sy, 1.0),
                      child: child,
                    ),
                  );
                },
                child: page,
              )
            : page,
      ),
    );
  }
}

/// Floating 120 FPS Liquid Glass Pill Bottom Navigation Bar:
/// - Single GPU-isolated BackdropFilter on the dark pill container
/// - Zero nested BackdropFilter inside the gliding crystal lens ring -> silky 120 FPS glide & jelly wobble!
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
      duration: const Duration(milliseconds: 520),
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
    final eased = const Cubic(0.22, 1.16, 0.36, 1.0).transform(t.clamp(0.0, 1.0));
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

    if (c.isGlass) {
      return Padding(
        padding: EdgeInsets.fromLTRB(14, 6, 14, 10 + (bottomPad > 0 ? bottomPad * 0.45 : 0)),
        child: SizedBox(
          height: 58,
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              final barW = constraints.maxWidth;
              final itemW = barW / _items.length;
              final bubbleW = itemW + 8;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // Layer 1: Dark translucent stadium pill container (single BackdropFilter, RepaintBoundary cached)
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        foregroundPainter: const LiquidGlassRimPainter(radius: 34, lit: false),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(34),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(34),
                                color: const Color(0xCF070A11),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Layer 2: Overflowing crystal-clear glass lens ring (NO nested BackdropFilter -> locked 120 FPS!)
                  AnimatedBuilder(
                    animation: _glideCtrl,
                    builder: (ctx, bubbleChild) {
                      final t = _glideCtrl.value;
                      final pos = _lerpPos(t);
                      final dist = (_toIndex - _fromIndex).abs().clamp(0.0, 4.0);

                      double scaleX = 1.0;
                      double scaleY = 1.0;
                      if (t < 0.999 && dist > 0.01) {
                        final stretch = math.sin(math.min(1.0, t / 0.50) * math.pi) * (0.16 + 0.05 * dist);
                        final wobble = math.exp(-4.8 * t) * math.sin(t * math.pi * 3.2) * 0.12;
                        scaleX = (1.0 + stretch - wobble).clamp(0.84, 1.38);
                        scaleY = (1.0 - stretch * 0.50 + wobble * 0.90).clamp(0.78, 1.18);
                      }

                      final centerX = (pos + 0.5) * itemW;
                      final left = (centerX - bubbleW / 2).clamp(-2.0, barW - bubbleW + 2.0);

                      return Positioned(
                        left: left,
                        top: -5,
                        width: bubbleW,
                        height: 68,
                        child: IgnorePointer(
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
                            child: bubbleChild,
                          ),
                        ),
                      );
                    },
                    child: const RepaintBoundary(
                      child: CustomPaint(
                        foregroundPainter: LiquidGlassRimPainter(
                          radius: 34,
                          lit: true,
                          strongRing: true,
                        ),
                        child: SizedBox.expand(),
                      ),
                    ),
                  ),

                  // Layer 3: 5 Interactive Tabs
                  Positioned.fill(
                    child: Row(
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
                  ),
                ],
              );
            },
          ),
        ),
      );
    }

    // Standard themes (Terang, Gelap, Gradien Lembut) with smooth 120 FPS gliding jelly pill
    final innerRow = SizedBox(
      height: 54,
      child: LayoutBuilder(
        builder: (ctx, constraints) {
          final itemW = constraints.maxWidth / _items.length;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedBuilder(
                animation: _glideCtrl,
                builder: (ctx, pillChild) {
                  final t = _glideCtrl.value;
                  final pos = _lerpPos(t);
                  final dist = (_toIndex - _fromIndex).abs().clamp(0.0, 4.0);
                  double scaleX = 1.0;
                  double scaleY = 1.0;
                  if (t < 0.999 && dist > 0.01) {
                    final stretch = math.sin(math.min(1.0, t / 0.50) * math.pi) * (0.14 + 0.04 * dist);
                    final wobble = math.exp(-4.8 * t) * math.sin(t * math.pi * 3.0) * 0.11;
                    scaleX = (1.0 + stretch - wobble).clamp(0.86, 1.34);
                    scaleY = (1.0 - stretch * 0.50 + wobble * 0.90).clamp(0.80, 1.16);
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
                      child: pillChild,
                    ),
                  );
                },
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: c.brandSoft,
                    border: Border.all(color: c.brandBorder),
                  ),
                ),
              ),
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
      duration: const Duration(milliseconds: 480),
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
        ? (widget.selected ? Colors.white : c.inkInactive)
        : (widget.selected ? c.brandInk : c.inkSecondary);
    final shadows = (isGlass && widget.selected) ? c.activeNeonShadows : null;

    return JellyTap(
      onTap: widget.onTap,
      child: Center(
        child: AnimatedBuilder(
          animation: _popCtrl,
          builder: (ctx, child) {
            final t = _popCtrl.value;
            final baseScale = (isGlass && widget.selected) ? 1.07 : 1.0;
            double sx = baseScale;
            double sy = baseScale;
            if (widget.selected && t < 0.999) {
              final wobble = math.exp(-4.8 * t) * math.sin(t * math.pi * 3.0) * 0.16;
              sx = baseScale - wobble;
              sy = baseScale + wobble;
            }
            if (sx == 1.0 && sy == 1.0) return child!;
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
                size: 20,
                color: fg,
                shadows: shadows,
              ),
              const SizedBox(height: 3),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 10.5,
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
