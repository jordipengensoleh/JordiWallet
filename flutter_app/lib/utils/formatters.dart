import 'package:flutter/services.dart';

const List<String> _monthsFull = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _monthsShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

const List<String> _weekdaysId = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

String formatRupiah(num amount, {bool includePrefix = true}) {
  final rounded = amount.round();
  final neg = rounded < 0;
  final digits = rounded.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    buf.write(digits[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buf.write('.');
    }
  }
  final prefix = includePrefix ? 'Rp ' : '';
  return '${neg ? '-' : ''}$prefix$buf';
}

int parseRupiah(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return 0;
  return int.tryParse(digits) ?? 0;
}

class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final numVal = int.tryParse(digits) ?? 0;
    final formatted = formatRupiah(numVal, includePrefix: false);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

String getMonthKey([DateTime? dt]) {
  final d = dt ?? DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}';
}

String addMonthsToKey(String monthKey, int offset) {
  final parts = monthKey.split('-');
  if (parts.length != 2) return getMonthKey();
  final y = int.tryParse(parts[0]) ?? DateTime.now().year;
  final m = int.tryParse(parts[1]) ?? DateTime.now().month;
  final next = DateTime(y, m + offset, 1);
  return getMonthKey(next);
}

String monthKeyToLabel(String? monthKey, {bool short = false}) {
  if (monthKey == null || !monthKey.contains('-')) return '-';
  final parts = monthKey.split('-');
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (y == null || m == null || m < 1 || m > 12) return monthKey;
  return '${short ? _monthsShort[m - 1] : _monthsFull[m - 1]} $y';
}

String formatHeaderDate(DateTime d) {
  final wd = _weekdaysId[d.weekday - 1];
  return '$wd, ${d.day} ${_monthsShort[d.month - 1]} ${d.year}';
}

String formatShortDate(String iso) {
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return '-';
  return '${d.day} ${_monthsShort[d.month - 1]}';
}

String formatMediumDate(String iso) {
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return '-';
  return '${d.day} ${_monthsShort[d.month - 1]} ${d.year}';
}

String formatDateInputStr(DateTime d) {
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

String formatCloudTimestamp(String? iso) {
  if (iso == null || iso.isEmpty) return 'Belum pernah backup';
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return 'Tersimpan di cloud';
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return 'Backup terakhir: ${d.day} ${_monthsShort[d.month - 1]} ${d.year}, $hh:$mm';
}

String formatTimeHHMM(DateTime d) {
  return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

int daysInMonth(int year, int month) {
  return DateTime(year, month + 1, 0).day;
}
