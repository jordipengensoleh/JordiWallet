import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Ambient background canvas that lets Liquid Glass & Soft Gradient shine.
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
                  Color(0xFF05070B),
                  Color(0xFF0A0D15),
                  Color(0xFF07090F),
                ],
              ),
            ),
          ),
          // Sculptural subtle ambient ribbons behind the glass (inspired by Apple Liquid Glass)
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
    // Soft luminous silver-blue orb top-right
    final p1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0x3894A3B8),
          const Color(0x1438BDF8),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.86, size.height * 0.14),
        radius: size.width * 0.62,
      ));
    canvas.drawCircle(Offset(size.width * 0.86, size.height * 0.14), size.width * 0.62, p1);

    // Subtle warm-rose/plum refraction arc mid-left
    final p2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0x2E7C3AED),
          const Color(0x14EC4899),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.12, size.height * 0.48),
        radius: size.width * 0.55,
      ));
    canvas.drawCircle(Offset(size.width * 0.12, size.height * 0.48), size.width * 0.55, p2);

    // Subtle cool emerald-silver glow bottom-right
    final p3 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0x2610B981),
          const Color(0x14E2E8F0),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.78, size.height * 0.84),
        radius: size.width * 0.58,
      ));
    canvas.drawCircle(Offset(size.width * 0.78, size.height * 0.84), size.width * 0.58, p3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Satisfying soft-jelly bouncy tap wrapper with tactile haptic tick.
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
      reverseDuration: const Duration(milliseconds: 420),
    );
    // Soft asymmetric squash-and-stretch like jelly
    _scaleX = Tween<double>(begin: 1.0, end: 0.965).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic, reverseCurve: Curves.elasticOut),
    );
    _scaleY = Tween<double>(begin: 1.0, end: 0.935).animate(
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

/// Liquid Glass card in `modern_glass`, frosted veil in `soft_gradient`, clean surface in `light`/`dark`.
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
    this.radius = 16,
    this.glowing = false,
    this.subtle = false,
    this.blurSigma = 18,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (c.isGlass) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: glowing
                    ? const [
                        Color(0x3DFFFFFF),
                        Color(0x1CFFFFFF),
                        Color(0x14CBD5E1),
                      ]
                    : (subtle
                        ? const [
                            Color(0x1AFFFFFF),
                            Color(0x0AFFFFFF),
                          ]
                        : const [
                            Color(0x21FFFFFF),
                            Color(0x0DFFFFFF),
                            Color(0x120F172A),
                          ]),
              ),
              border: Border.all(
                color: glowing ? const Color(0xB3FFFFFF) : const Color(0x33FFFFFF),
                width: glowing ? 1.25 : 1.0,
              ),
              boxShadow: glowing
                  ? const [
                      BoxShadow(color: Color(0x40FFFFFF), blurRadius: 18, spreadRadius: 0),
                      BoxShadow(color: Color(0x1FE0F2FE), blurRadius: 28, spreadRadius: 1),
                    ]
                  : const [
                      BoxShadow(color: Color(0x4D000000), blurRadius: 14, offset: Offset(0, 6)),
                    ],
            ),
            child: child,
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

/// Interactive chip/pill that stays dark smoked glass by default and lights up
/// with a luminous white neon glow reflected onto the liquid glass when selected.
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

    final Color textColor;
    final List<Shadow>? textShadows;
    final BoxDecoration deco;

    if (c.isGlass) {
      textColor = selected ? Colors.white : const Color(0xFF7D879A);
      textShadows = selected ? c.activeNeonShadows : null;
      deco = BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: selected
              ? const [Color(0x47FFFFFF), Color(0x21FFFFFF), Color(0x2EE2E8F0)]
              : const [Color(0x14FFFFFF), Color(0x0A0F131C)],
        ),
        border: Border.all(
          color: selected ? const Color(0xCCFFFFFF) : const Color(0x26FFFFFF),
          width: selected ? 1.2 : 1.0,
        ),
        boxShadow: selected
            ? const [
                BoxShadow(color: Color(0x4DFFFFFF), blurRadius: 14, spreadRadius: 0),
                BoxShadow(color: Color(0x26E0F2FE), blurRadius: 24, spreadRadius: 1),
              ]
            : null,
      );
    } else {
      textColor = selected ? Colors.white : c.inkSecondary;
      textShadows = null;
      deco = BoxDecoration(
        color: selected ? c.brand : c.bgSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? c.brand : c.border),
      );
    }

    Widget pill = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.fromLTRB(12, 8, onClear != null ? 6 : 12, 8),
      decoration: deco,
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
    );

    if (c.isGlass) {
      pill = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: pill,
        ),
      );
    }

    return JellyTap(onTap: onTap, child: pill);
  }
}

/// Satisfying Jelly + Liquid Glass Bottom Navigation Bar.
class GlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const GlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  static const _items = [
    (Icons.home_outlined, Icons.home, 'Beranda'),
    (Icons.credit_card_outlined, Icons.credit_card, 'Cicilan'),
    (Icons.card_giftcard_outlined, Icons.card_giftcard, 'Wishlist'),
    (Icons.auto_awesome_outlined, Icons.auto_awesome, 'AI'),
    (Icons.settings_outlined, Icons.settings, 'Setelan'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bottomPad = MediaQuery.of(context).padding.bottom;

    final barContent = Padding(
      padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + bottomPad),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: _NavJellyItem(
                icon: _items[i].$1,
                selectedIcon: _items[i].$2,
                label: _items[i].$3,
                selected: currentIndex == i,
                onTap: () => onSelect(i),
              ),
            ),
        ],
      ),
    );

    if (c.isGlass) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x26FFFFFF), Color(0x0DFFFFFF), Color(0x1A0B0F19)],
                ),
                border: Border.all(color: const Color(0x40FFFFFF)),
                boxShadow: const [
                  BoxShadow(color: Color(0x66000000), blurRadius: 20, offset: Offset(0, 8)),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(6, 6, 6, 6 + (bottomPad > 0 ? bottomPad * 0.45 : 0)),
                child: Row(
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Expanded(
                        child: _NavJellyItem(
                          icon: _items[i].$1,
                          selectedIcon: _items[i].$2,
                          label: _items[i].$3,
                          selected: currentIndex == i,
                          onTap: () => onSelect(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: c.isSoftGradient ? const Color(0xE0FFFFFF) : c.bgCard,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: barContent,
    );
  }
}

class _NavJellyItem extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isGlass = c.isGlass;
    final fg = isGlass
        ? (selected ? Colors.white : const Color(0xFF7B8599))
        : (selected ? c.brandInk : c.inkSecondary);
    final shadows = (isGlass && selected) ? c.activeNeonShadows : null;

    return JellyTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutBack,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected
              ? (isGlass ? const Color(0x2BFFFFFF) : c.brandSoft)
              : Colors.transparent,
          border: selected && isGlass
              ? Border.all(color: const Color(0x88FFFFFF))
              : null,
          boxShadow: selected && isGlass
              ? const [
                  BoxShadow(color: Color(0x3DFFFFFF), blurRadius: 14, spreadRadius: 0),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 280),
              curve: Curves.elasticOut,
              scale: selected ? 1.12 : 1.0,
              child: Icon(selected ? selectedIcon : icon, size: 20, color: fg, shadows: shadows),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: fg,
                shadows: shadows,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
