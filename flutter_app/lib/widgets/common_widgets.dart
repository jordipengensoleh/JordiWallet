import 'package:material_ui/material_ui.dart';
import '../data/wallet_catalog.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'glass_ui.dart';

void showAppSnack(BuildContext context, String message, {bool isError = false, bool isWarning = false}) {
  final c = AppColors.of(context);
  final bg = isError
      ? c.danger
      : isWarning
          ? const Color(0xFFB45309)
          : (Theme.of(context).brightness == Brightness.dark ? const Color(0xFF172B27) : const Color(0xFF0F1F1A));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: bg,
        content: Text(message, style: const TextStyle(color: Colors.white, fontSize: 13)),
        duration: const Duration(milliseconds: 2800),
      ),
    );
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool isDanger = true,
}) async {
  final c = AppColors.of(context);
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: c.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.border),
      ),
      title: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.inkPrimary)),
      content: Text(message, style: TextStyle(fontSize: 13, height: 1.45, color: c.inkSecondary)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text('Batal', style: TextStyle(color: c.inkSecondary)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: isDanger ? c.danger : const Color(0xFF0B6E4F),
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return res == true;
}

class WalletBadge extends StatelessWidget {
  final WalletMeta meta;
  final double size;
  final double radius;
  final double fontSize;

  const WalletBadge({
    super.key,
    required this.meta,
    this.size = 36,
    this.radius = 10,
    this.fontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: meta.bgColor,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        meta.code,
        style: TextStyle(
          color: meta.textColor,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class TonePill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color border;
  final Color fg;

  const TonePill({
    super.key,
    required this.text,
    required this.bg,
    required this.border,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: fg),
      ),
    );
  }
}

class SheetHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconBorder;
  final Color iconFg;

  const SheetHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconBorder,
    required this.iconFg,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
      decoration: BoxDecoration(
        color: c.bgCard,
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: iconBorder),
            ),
            child: Icon(icon, size: 18, color: iconFg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.inkPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: c.inkSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close, size: 20, color: c.inkSecondary),
            tooltip: 'Tutup',
          ),
        ],
      ),
    );
  }
}

class RupiahField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final ValueChanged<int>? onChanged;
  final List<int> presets;

  const RupiahField({
    super.key,
    required this.controller,
    required this.label,
    this.onChanged,
    this.presets = const [],
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [RupiahInputFormatter()],
          style: kTabular.copyWith(fontSize: 18, fontWeight: FontWeight.w600, color: c.inkPrimary),
          decoration: InputDecoration(
            prefixText: 'Rp ',
            prefixStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.inkSecondary),
            hintText: '0',
          ),
          onChanged: (v) => onChanged?.call(parseRupiah(v)),
        ),
        if (presets.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < presets.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      final next = parseRupiah(controller.text) + presets[i];
                      controller.text = formatRupiah(next, includePrefix: false);
                      controller.selection = TextSelection.collapsed(offset: controller.text.length);
                      onChanged?.call(next);
                    },
                    child: Container(
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.bgSubtle,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: c.borderStrong),
                      ),
                      child: Text(
                        _presetLabel(presets[i]),
                        style: kTabular.copyWith(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkPrimary),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  String _presetLabel(int val) {
    if (val >= 1000000) return '+${val ~/ 1000000} jt';
    return '+${val ~/ 1000}rb';
  }
}

class SelectableCardBox extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets padding;

  const SelectableCardBox({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return JellyTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: padding,
        decoration: BoxDecoration(
          color: c.isGlass
              ? (selected ? const Color(0x36FFFFFF) : const Color(0x59141822))
              : (selected ? c.brandSoft : c.bgCard),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: c.isGlass
                ? (selected ? const Color(0xCCFFFFFF) : const Color(0x2EFFFFFF))
                : (selected ? c.brand : c.borderStrong),
            width: selected ? 1.4 : 1,
          ),
          boxShadow: (c.isGlass && selected)
              ? const [
                  BoxShadow(color: Color(0x40FFFFFF), blurRadius: 16, spreadRadius: 0),
                ]
              : null,
        ),
        child: child,
      ),
    );
  }
}

Future<T?> showAppBottomSheet<T>(BuildContext context, Widget child) {
  final c = AppColors.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: c.isGlass ? const Color(0xE80E121C) : c.bgCard,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      side: c.isGlass ? const BorderSide(color: Color(0x47FFFFFF)) : BorderSide.none,
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.9),
        child: child,
      ),
    ),
  );
}
