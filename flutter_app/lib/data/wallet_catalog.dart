import 'package:material_ui/material_ui.dart';

class WalletMeta {
  final String id;
  final String name;
  final String shortName;
  final String code;
  final String type; // cash | ewallet | bank
  final String group; // cash | ewallet | digital | bank | bpd
  final String brandBg;
  final String brandText;
  final String badge;
  final String desc;

  const WalletMeta({
    required this.id,
    required this.name,
    required this.shortName,
    required this.code,
    required this.type,
    required this.group,
    required this.brandBg,
    required this.brandText,
    required this.badge,
    required this.desc,
  });

  Color get bgColor => parseHexColor(brandBg, const Color(0xFF0F4C5C));
  Color get textColor => parseHexColor(brandText, Colors.white);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'shortName': shortName,
        'code': code,
        'type': type,
        'group': group,
        'brandBg': brandBg,
        'brandText': brandText,
        'badge': badge,
        'desc': desc,
      };

  factory WalletMeta.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final name = (json['name'] ?? id).toString();
    return WalletMeta(
      id: id,
      name: name,
      shortName: (json['shortName'] ?? name).toString(),
      code: (json['code'] ?? 'DMP').toString(),
      type: (json['type'] ?? 'bank').toString(),
      group: (json['group'] ?? 'bank').toString(),
      brandBg: (json['brandBg'] ?? '#0F4C5C').toString(),
      brandText: (json['brandText'] ?? '#FFFFFF').toString(),
      badge: (json['badge'] ?? 'Dompet').toString(),
      desc: (json['desc'] ?? 'Dompet tersimpan.').toString(),
    );
  }
}

Color parseHexColor(String hex, Color fallback) {
  final clean = hex.replaceFirst('#', '').trim();
  if (clean.length == 6) {
    final v = int.tryParse('FF$clean', radix: 16);
    if (v != null) return Color(v);
  } else if (clean.length == 8) {
    final v = int.tryParse(clean, radix: 16);
    if (v != null) return Color(v);
  }
  return fallback;
}

class ExpenseCategoryMeta {
  final String id;
  final String label;
  final IconData icon;
  final Color barColor;

  const ExpenseCategoryMeta({
    required this.id,
    required this.label,
    required this.icon,
    required this.barColor,
  });
}

class InstallmentTypeMeta {
  final String id;
  final String label;
  final IconData icon;

  const InstallmentTypeMeta({
    required this.id,
    required this.label,
    required this.icon,
  });
}

class WishlistCategoryMeta {
  final String id;
  final String label;
  final IconData icon;

  const WishlistCategoryMeta({
    required this.id,
    required this.label,
    required this.icon,
  });
}

const List<ExpenseCategoryMeta> kExpenseCategories = [
  ExpenseCategoryMeta(id: 'makan', label: 'Makan & Minum', icon: Icons.restaurant_outlined, barColor: Color(0xFFBE123C)),
  ExpenseCategoryMeta(id: 'jajan', label: 'Jajan & Ngopi', icon: Icons.local_cafe_outlined, barColor: Color(0xFFB45309)),
  ExpenseCategoryMeta(id: 'bensin', label: 'Bensin & Transport', icon: Icons.local_gas_station_outlined, barColor: Color(0xFF0F4C5C)),
  ExpenseCategoryMeta(id: 'online', label: 'Belanja / Online', icon: Icons.shopping_bag_outlined, barColor: Color(0xFF0B6E4F)),
  ExpenseCategoryMeta(id: 'tagihan', label: 'Tagihan & Kebutuhan', icon: Icons.bolt_outlined, barColor: Color(0xFF047857)),
  ExpenseCategoryMeta(id: 'cicilan', label: 'Cicilan & Paylater', icon: Icons.credit_card_outlined, barColor: Color(0xFF92400E)),
  ExpenseCategoryMeta(id: 'lainnya', label: 'Lainnya', icon: Icons.more_horiz, barColor: Color(0xFF415950)),
];

ExpenseCategoryMeta getExpenseCategory(String? id) {
  return kExpenseCategories.firstWhere(
    (c) => c.id == id,
    orElse: () => kExpenseCategories.last,
  );
}

const List<InstallmentTypeMeta> kInstallmentTypes = [
  InstallmentTypeMeta(id: 'paylater', label: 'Paylater', icon: Icons.credit_card_outlined),
  InstallmentTypeMeta(id: 'hp', label: 'HP / Gadget', icon: Icons.smartphone_outlined),
  InstallmentTypeMeta(id: 'kendaraan', label: 'Kendaraan', icon: Icons.two_wheeler_outlined),
  InstallmentTypeMeta(id: 'kartu_kredit', label: 'Kartu Kredit', icon: Icons.account_balance_outlined),
  InstallmentTypeMeta(id: 'pinjaman', label: 'Pinjaman', icon: Icons.payments_outlined),
  InstallmentTypeMeta(id: 'lainnya', label: 'Lainnya', icon: Icons.inventory_2_outlined),
];

InstallmentTypeMeta getInstallmentType(String? id) {
  return kInstallmentTypes.firstWhere(
    (t) => t.id == id,
    orElse: () => kInstallmentTypes.last,
  );
}

const List<WishlistCategoryMeta> kWishlistCategories = [
  WishlistCategoryMeta(id: 'gadget', label: 'Gadget', icon: Icons.smartphone_outlined),
  WishlistCategoryMeta(id: 'fashion', label: 'Fashion', icon: Icons.checkroom_outlined),
  WishlistCategoryMeta(id: 'hobi', label: 'Hobi', icon: Icons.sports_esports_outlined),
  WishlistCategoryMeta(id: 'kendaraan', label: 'Kendaraan', icon: Icons.two_wheeler_outlined),
  WishlistCategoryMeta(id: 'rumah', label: 'Rumah', icon: Icons.home_outlined),
  WishlistCategoryMeta(id: 'lainnya', label: 'Lainnya', icon: Icons.card_giftcard_outlined),
];

WishlistCategoryMeta getWishlistCategory(String? id) {
  return kWishlistCategories.firstWhere(
    (w) => w.id == id,
    orElse: () => kWishlistCategories.last,
  );
}

String getIncomeSubTypeLabel(String? subType) {
  switch (subType) {
    case 'utama':
      return 'Utama';
    case 'pasif':
      return 'Pasif';
    case 'gaji':
      return 'Gaji';
    default:
      return '';
  }
}

const List<WalletMeta> kIndonesiaWalletCatalog = [
  // Tunai
  WalletMeta(id: 'cash', name: 'Uang Cash', shortName: 'Cash', code: 'CSH', type: 'cash', group: 'cash', brandBg: '#0B6E4F', brandText: '#FFFFFF', badge: 'Tunai', desc: 'Uang tunai harian di dompet fisik.'),

  // E-Wallet Indonesia
  WalletMeta(id: 'shopeepay', name: 'ShopeePay', shortName: 'ShopeePay', code: 'SPY', type: 'ewallet', group: 'ewallet', brandBg: '#C8371A', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet digital Shopee dan QRIS harian.'),
  WalletMeta(id: 'gopay', name: 'GoPay', shortName: 'GoPay', code: 'GPY', type: 'ewallet', group: 'ewallet', brandBg: '#007C9C', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet digital Gojek, Tokopedia, dan QRIS.'),
  WalletMeta(id: 'ovo', name: 'OVO', shortName: 'OVO', code: 'OVO', type: 'ewallet', group: 'ewallet', brandBg: '#4C3494', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet digital Grab dan transaksi QRIS.'),
  WalletMeta(id: 'dana', name: 'DANA', shortName: 'DANA', code: 'DNA', type: 'ewallet', group: 'ewallet', brandBg: '#0B6CC4', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet digital DANA dan transfer bebas admin.'),
  WalletMeta(id: 'linkaja', name: 'LinkAja', shortName: 'LinkAja', code: 'LKA', type: 'ewallet', group: 'ewallet', brandBg: '#C51920', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'E-Wallet BUMN untuk transport, BBM, dan tagihan.'),
  WalletMeta(id: 'isaku', name: 'i.saku', shortName: 'i.saku', code: 'ISK', type: 'ewallet', group: 'ewallet', brandBg: '#00569C', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet digital Indomaret.'),
  WalletMeta(id: 'astrapay', name: 'AstraPay', shortName: 'AstraPay', code: 'AST', type: 'ewallet', group: 'ewallet', brandBg: '#004B93', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'E-Wallet Astra untuk cicilan, transport, dan QRIS.'),
  WalletMeta(id: 'sakuku', name: 'Sakuku BCA', shortName: 'Sakuku', code: 'SKK', type: 'ewallet', group: 'ewallet', brandBg: '#00529B', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet elektronik dari Bank BCA.'),
  WalletMeta(id: 'doku', name: 'DOKU Wallet', shortName: 'DOKU', code: 'DKU', type: 'ewallet', group: 'ewallet', brandBg: '#B91C1C', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet digital DOKU.'),
  WalletMeta(id: 'motionpay', name: 'MotionPay', shortName: 'MotionPay', code: 'MTP', type: 'ewallet', group: 'ewallet', brandBg: '#1D4ED8', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet digital MNC Financial.'),
  WalletMeta(id: 'kaspro', name: 'KasPro', shortName: 'KasPro', code: 'KSP', type: 'ewallet', group: 'ewallet', brandBg: '#4338CA', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet digital KasPro.'),
  WalletMeta(id: 'jakone', name: 'JakOne Pay', shortName: 'JakOne', code: 'JK1', type: 'ewallet', group: 'ewallet', brandBg: '#B91C1C', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Uang elektronik dari Bank DKI.'),
  WalletMeta(id: 'flip', name: 'Saldo Flip', shortName: 'Flip', code: 'FLP', type: 'ewallet', group: 'ewallet', brandBg: '#C2410C', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Saldo aplikasi Flip untuk transfer antar bank.'),
  WalletMeta(id: 'octopay', name: 'OCTO Pay', shortName: 'OCTO Pay', code: 'OCT', type: 'ewallet', group: 'ewallet', brandBg: '#991B1B', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Uang elektronik CIMB Niaga.'),
  WalletMeta(id: 'paytren', name: 'PayTren', shortName: 'PayTren', code: 'PTR', type: 'ewallet', group: 'ewallet', brandBg: '#047857', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'Dompet elektronik PayTren.'),
  WalletMeta(id: 'virgo', name: 'Virgo', shortName: 'Virgo', code: 'VRG', type: 'ewallet', group: 'ewallet', brandBg: '#0F766E', brandText: '#FFFFFF', badge: 'E-Wallet', desc: 'E-Wallet kembalian Alfamart dan QRIS.'),

  // Bank Digital & Neobank Indonesia
  WalletMeta(id: 'seabank', name: 'SeaBank', shortName: 'SeaBank', code: 'SEA', type: 'bank', group: 'digital', brandBg: '#C84314', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Bank digital dengan proteksi target tabungan bulanan.'),
  WalletMeta(id: 'jago', name: 'Bank Jago', shortName: 'Bank Jago', code: 'JGO', type: 'bank', group: 'digital', brandBg: '#92400E', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Bank digital dengan fitur Kantong dan integrasi GoPay.'),
  WalletMeta(id: 'blu', name: 'blu by BCA Digital', shortName: 'blu BCA', code: 'BLU', type: 'bank', group: 'digital', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Bank digital ekosistem BCA.'),
  WalletMeta(id: 'neobank', name: 'Bank Neo Commerce (BNC)', shortName: 'Neo Bank', code: 'NEO', type: 'bank', group: 'digital', brandBg: '#A16207', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Neobank BNC dengan tabungan dan deposito.'),
  WalletMeta(id: 'allo', name: 'Allo Bank', shortName: 'Allo Bank', code: 'ALO', type: 'bank', group: 'digital', brandBg: '#5B21B6', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Bank digital CT Corp.'),
  WalletMeta(id: 'superbank', name: 'Superbank', shortName: 'Superbank', code: 'SPB', type: 'bank', group: 'digital', brandBg: '#047857', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Bank digital terhubung Grab dan OVO.'),
  WalletMeta(id: 'krom', name: 'Krom Bank', shortName: 'Krom Bank', code: 'KRM', type: 'bank', group: 'digital', brandBg: '#1E293B', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Bank digital Kredivo Group.'),
  WalletMeta(id: 'linebank', name: 'LINE Bank (Hana)', shortName: 'LINE Bank', code: 'LIN', type: 'bank', group: 'digital', brandBg: '#15803D', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Bank digital oleh Hana Bank Indonesia.'),
  WalletMeta(id: 'jenius', name: 'Jenius (SMBC)', shortName: 'Jenius', code: 'JNS', type: 'bank', group: 'digital', brandBg: '#0284C7', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Layanan perbankan digital SMBC Indonesia.'),
  WalletMeta(id: 'hibank', name: 'hibank', shortName: 'hibank', code: 'HIB', type: 'bank', group: 'digital', brandBg: '#0F766E', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Bank digital anak usaha BNI.'),
  WalletMeta(id: 'bankraya', name: 'Bank Raya', shortName: 'Bank Raya', code: 'RYA', type: 'bank', group: 'digital', brandBg: '#1D4ED8', brandText: '#FFFFFF', badge: 'Bank Digital', desc: 'Bank digital anak usaha BRI.'),

  // Bank Umum & Syariah Indonesia
  WalletMeta(id: 'bca', name: 'Bank BCA', shortName: 'BCA', code: 'BCA', type: 'bank', group: 'bank', brandBg: '#00529B', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Central Asia untuk transaksi harian dan transfer.'),
  WalletMeta(id: 'bri', name: 'Bank BRI', shortName: 'BRI', code: 'BRI', type: 'bank', group: 'bank', brandBg: '#00529C', brandText: '#FFFFFF', badge: 'Bank BUMN', desc: 'Bank Rakyat Indonesia (BRImo).'),
  WalletMeta(id: 'bni', name: 'Bank BNI', shortName: 'BNI', code: 'BNI', type: 'bank', group: 'bank', brandBg: '#C84B13', brandText: '#FFFFFF', badge: 'Bank BUMN', desc: 'Bank Negara Indonesia (wondr by BNI).'),
  WalletMeta(id: 'mandiri', name: 'Bank Mandiri', shortName: 'Mandiri', code: 'MDR', type: 'bank', group: 'bank', brandBg: '#003D79', brandText: '#FFFFFF', badge: 'Bank BUMN', desc: 'Bank Mandiri (Livin by Mandiri).'),
  WalletMeta(id: 'bsi', name: 'Bank Syariah Indonesia (BSI)', shortName: 'BSI', code: 'BSI', type: 'bank', group: 'bank', brandBg: '#007B77', brandText: '#FFFFFF', badge: 'Bank Syariah', desc: 'Bank Syariah Indonesia (BYOND by BSI).'),
  WalletMeta(id: 'btn', name: 'Bank BTN', shortName: 'BTN', code: 'BTN', type: 'bank', group: 'bank', brandBg: '#004A8F', brandText: '#FFFFFF', badge: 'Bank BUMN', desc: 'Bank Tabungan Negara.'),
  WalletMeta(id: 'cimb', name: 'CIMB Niaga', shortName: 'CIMB Niaga', code: 'CMB', type: 'bank', group: 'bank', brandBg: '#8B0000', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank CIMB Niaga (OCTO Mobile).'),
  WalletMeta(id: 'danamon', name: 'Bank Danamon', shortName: 'Danamon', code: 'DNM', type: 'bank', group: 'bank', brandBg: '#B45309', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Danamon Indonesia.'),
  WalletMeta(id: 'permata', name: 'Bank Permata', shortName: 'Permata', code: 'PMT', type: 'bank', group: 'bank', brandBg: '#047857', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'PermataBank (Permata ME).'),
  WalletMeta(id: 'ocbc', name: 'OCBC Indonesia', shortName: 'OCBC', code: 'OCB', type: 'bank', group: 'bank', brandBg: '#B91C1C', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank OCBC Indonesia.'),
  WalletMeta(id: 'panin', name: 'Bank Panin', shortName: 'Panin', code: 'PNN', type: 'bank', group: 'bank', brandBg: '#1E40AF', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Panin Indonesia.'),
  WalletMeta(id: 'maybank', name: 'Maybank Indonesia', shortName: 'Maybank', code: 'MYB', type: 'bank', group: 'bank', brandBg: '#854D0E', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Maybank Indonesia (M2U ID).'),
  WalletMeta(id: 'mega', name: 'Bank Mega', shortName: 'Bank Mega', code: 'MGA', type: 'bank', group: 'bank', brandBg: '#92400E', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Mega (M-Smile).'),
  WalletMeta(id: 'sinarmas', name: 'Bank Sinarmas', shortName: 'Sinarmas', code: 'SNM', type: 'bank', group: 'bank', brandBg: '#B91C1C', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Sinarmas.'),
  WalletMeta(id: 'kbbank', name: 'KB Bank (Bukopin)', shortName: 'KB Bank', code: 'KBB', type: 'bank', group: 'bank', brandBg: '#78350F', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'KB Bank Indonesia (d/h Bukopin).'),
  WalletMeta(id: 'uob', name: 'Bank UOB Indonesia', shortName: 'UOB', code: 'UOB', type: 'bank', group: 'bank', brandBg: '#1E3A8A', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank UOB (TMRW).'),
  WalletMeta(id: 'smbc', name: 'Bank SMBC / BTPN', shortName: 'SMBC', code: 'SMB', type: 'bank', group: 'bank', brandBg: '#065F46', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank SMBC Indonesia.'),
  WalletMeta(id: 'muamalat', name: 'Bank Muamalat', shortName: 'Muamalat', code: 'MML', type: 'bank', group: 'bank', brandBg: '#5B21B6', brandText: '#FFFFFF', badge: 'Bank Syariah', desc: 'Bank Muamalat Indonesia.'),
  WalletMeta(id: 'bcasyariah', name: 'BCA Syariah', shortName: 'BCA Syariah', code: 'BCS', type: 'bank', group: 'bank', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'Bank Syariah', desc: 'Bank BCA Syariah.'),
  WalletMeta(id: 'megasyariah', name: 'Bank Mega Syariah', shortName: 'Mega Syariah', code: 'MGS', type: 'bank', group: 'bank', brandBg: '#047857', brandText: '#FFFFFF', badge: 'Bank Syariah', desc: 'Bank Mega Syariah.'),
  WalletMeta(id: 'panindubai', name: 'Panin Dubai Syariah', shortName: 'Panin Syariah', code: 'PDS', type: 'bank', group: 'bank', brandBg: '#0F766E', brandText: '#FFFFFF', badge: 'Bank Syariah', desc: 'Bank Panin Dubai Syariah.'),
  WalletMeta(id: 'bjbsyariah', name: 'bank bjb syariah', shortName: 'bjb syariah', code: 'BJS', type: 'bank', group: 'bank', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'Bank Syariah', desc: 'Bank BJB Syariah.'),
  WalletMeta(id: 'aladin', name: 'Bank Aladin Syariah', shortName: 'Aladin', code: 'ALD', type: 'bank', group: 'bank', brandBg: '#065F46', brandText: '#FFFFFF', badge: 'Bank Syariah', desc: 'Bank digital syariah Aladin.'),
  WalletMeta(id: 'hsbc', name: 'HSBC Indonesia', shortName: 'HSBC', code: 'HSB', type: 'bank', group: 'bank', brandBg: '#991B1B', brandText: '#FFFFFF', badge: 'Bank Asing', desc: 'Bank HSBC Indonesia.'),
  WalletMeta(id: 'dbs', name: 'Digibank by DBS', shortName: 'DBS', code: 'DBS', type: 'bank', group: 'bank', brandBg: '#B91C1C', brandText: '#FFFFFF', badge: 'Bank Asing', desc: 'Bank DBS Indonesia.'),
  WalletMeta(id: 'mayapada', name: 'Bank Mayapada', shortName: 'Mayapada', code: 'MYP', type: 'bank', group: 'bank', brandBg: '#991B1B', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Mayapada Internasional.'),
  WalletMeta(id: 'nobu', name: 'Bank Nobu', shortName: 'Nobu', code: 'NBU', type: 'bank', group: 'bank', brandBg: '#1D4ED8', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Nationalnobu.'),
  WalletMeta(id: 'mestika', name: 'Bank Mestika', shortName: 'Mestika', code: 'MST', type: 'bank', group: 'bank', brandBg: '#0F4C5C', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Mestika Dharma.'),
  WalletMeta(id: 'ganesha', name: 'Bank Ganesha', shortName: 'Ganesha', code: 'GNS', type: 'bank', group: 'bank', brandBg: '#1E3A8A', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Ganesha.'),
  WalletMeta(id: 'bankmas', name: 'Bank MAS', shortName: 'Bank MAS', code: 'MAS', type: 'bank', group: 'bank', brandBg: '#92400E', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Multiarta Sentosa.'),
  WalletMeta(id: 'victoria', name: 'Bank Victoria', shortName: 'Victoria', code: 'VCT', type: 'bank', group: 'bank', brandBg: '#991B1B', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Victoria International.'),
  WalletMeta(id: 'bankina', name: 'Bank Ina Perdana', shortName: 'Bank Ina', code: 'INA', type: 'bank', group: 'bank', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Ina Perdana.'),
  WalletMeta(id: 'sahabat', name: 'Bank Sampoerna', shortName: 'Sampoerna', code: 'SMP', type: 'bank', group: 'bank', brandBg: '#0F766E', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Sahabat Sampoerna.'),
  WalletMeta(id: 'mandiritaspen', name: 'Bank Mandiri Taspen', shortName: 'Mantap', code: 'MTP', type: 'bank', group: 'bank', brandBg: '#003D79', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Mandiri Taspen.'),
  WalletMeta(id: 'mncbank', name: 'MNC Bank', shortName: 'MNC Bank', code: 'MNC', type: 'bank', group: 'bank', brandBg: '#1E40AF', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank MNC Internasional.'),
  WalletMeta(id: 'woori', name: 'Bank Woori Saudara', shortName: 'BWS', code: 'BWS', type: 'bank', group: 'bank', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Woori Saudara Indonesia.'),
  WalletMeta(id: 'shinhan', name: 'Bank Shinhan', shortName: 'Shinhan', code: 'SHN', type: 'bank', group: 'bank', brandBg: '#1D4ED8', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'Bank Shinhan Indonesia.'),
  WalletMeta(id: 'okbank', name: 'OK Bank Indonesia', shortName: 'OK Bank', code: 'OKB', type: 'bank', group: 'bank', brandBg: '#C2410C', brandText: '#FFFFFF', badge: 'Bank Swasta', desc: 'OK Bank Indonesia.'),

  // BPD Seluruh Indonesia
  WalletMeta(id: 'bjb', name: 'Bank BJB', shortName: 'Bank BJB', code: 'BJB', type: 'bank', group: 'bpd', brandBg: '#0066A4', brandText: '#FFFFFF', badge: 'BPD Jabar', desc: 'Bank Pembangunan Daerah Jawa Barat dan Banten.'),
  WalletMeta(id: 'bankdki', name: 'Bank DKI', shortName: 'Bank DKI', code: 'DKI', type: 'bank', group: 'bpd', brandBg: '#B91C1C', brandText: '#FFFFFF', badge: 'BPD Jakarta', desc: 'Bank DKI Jakarta.'),
  WalletMeta(id: 'bankjateng', name: 'Bank Jateng', shortName: 'Bank Jateng', code: 'JTG', type: 'bank', group: 'bpd', brandBg: '#00529B', brandText: '#FFFFFF', badge: 'BPD Jateng', desc: 'Bank Pembangunan Daerah Jawa Tengah.'),
  WalletMeta(id: 'bankjatim', name: 'Bank Jatim', shortName: 'Bank Jatim', code: 'JTM', type: 'bank', group: 'bpd', brandBg: '#B91C1C', brandText: '#FFFFFF', badge: 'BPD Jatim', desc: 'Bank Pembangunan Daerah Jawa Timur.'),
  WalletMeta(id: 'bpddiy', name: 'Bank BPD DIY', shortName: 'BPD DIY', code: 'DIY', type: 'bank', group: 'bpd', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'BPD DIY', desc: 'Bank BPD Daerah Istimewa Yogyakarta.'),
  WalletMeta(id: 'bpdbali', name: 'Bank BPD Bali', shortName: 'BPD Bali', code: 'BLI', type: 'bank', group: 'bpd', brandBg: '#065F46', brandText: '#FFFFFF', badge: 'BPD Bali', desc: 'Bank Pembangunan Daerah Bali.'),
  WalletMeta(id: 'banksumut', name: 'Bank Sumut', shortName: 'Bank Sumut', code: 'SMT', type: 'bank', group: 'bpd', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'BPD Sumut', desc: 'Bank Pembangunan Daerah Sumatera Utara.'),
  WalletMeta(id: 'banknagari', name: 'Bank Nagari', shortName: 'Nagari', code: 'NGR', type: 'bank', group: 'bpd', brandBg: '#00529B', brandText: '#FFFFFF', badge: 'BPD Sumbar', desc: 'Bank Nagari Sumatera Barat.'),
  WalletMeta(id: 'brks', name: 'Bank Riau Kepri Syariah', shortName: 'BRK Syariah', code: 'BRK', type: 'bank', group: 'bpd', brandBg: '#047857', brandText: '#FFFFFF', badge: 'BPD Riau', desc: 'Bank Riau Kepri Syariah.'),
  WalletMeta(id: 'banksumsel', name: 'Bank Sumsel Babel', shortName: 'Sumsel Babel', code: 'SSB', type: 'bank', group: 'bpd', brandBg: '#00529B', brandText: '#FFFFFF', badge: 'BPD Sumsel', desc: 'Bank Sumsel Babel.'),
  WalletMeta(id: 'banklampung', name: 'Bank Lampung', shortName: 'Bank Lampung', code: 'LPG', type: 'bank', group: 'bpd', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'BPD Lampung', desc: 'Bank Pembangunan Daerah Lampung.'),
  WalletMeta(id: 'bankbengkulu', name: 'Bank Bengkulu', shortName: 'Bengkulu', code: 'BKL', type: 'bank', group: 'bpd', brandBg: '#0F4C5C', brandText: '#FFFFFF', badge: 'BPD Bengkulu', desc: 'Bank Bengkulu.'),
  WalletMeta(id: 'bankjambi', name: 'Bank Jambi', shortName: 'Bank Jambi', code: 'JMB', type: 'bank', group: 'bpd', brandBg: '#047857', brandText: '#FFFFFF', badge: 'BPD Jambi', desc: 'Bank 9 Jambi.'),
  WalletMeta(id: 'bankaceh', name: 'Bank Aceh Syariah', shortName: 'Bank Aceh', code: 'ACH', type: 'bank', group: 'bpd', brandBg: '#065F46', brandText: '#FFFFFF', badge: 'BPD Aceh', desc: 'Bank Aceh Syariah.'),
  WalletMeta(id: 'bankkalbar', name: 'Bank Kalbar', shortName: 'Bank Kalbar', code: 'KBR', type: 'bank', group: 'bpd', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'BPD Kalbar', desc: 'Bank Pembangunan Daerah Kalimantan Barat.'),
  WalletMeta(id: 'bankkalsel', name: 'Bank Kalsel', shortName: 'Bank Kalsel', code: 'KSL', type: 'bank', group: 'bpd', brandBg: '#00529B', brandText: '#FFFFFF', badge: 'BPD Kalsel', desc: 'Bank Kalimantan Selatan.'),
  WalletMeta(id: 'bankkaltimtara', name: 'Bankaltimtara', shortName: 'Kaltimtara', code: 'KTT', type: 'bank', group: 'bpd', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'BPD Kaltim', desc: 'Bank Kaltimtara.'),
  WalletMeta(id: 'bankkalteng', name: 'Bank Kalteng', shortName: 'Bank Kalteng', code: 'KTG', type: 'bank', group: 'bpd', brandBg: '#047857', brandText: '#FFFFFF', badge: 'BPD Kalteng', desc: 'Bank Kalimantan Tengah.'),
  WalletMeta(id: 'banksulselbar', name: 'Bank Sulselbar', shortName: 'Sulselbar', code: 'SSL', type: 'bank', group: 'bpd', brandBg: '#00529B', brandText: '#FFFFFF', badge: 'BPD Sulsel', desc: 'Bank Sulselbar.'),
  WalletMeta(id: 'banksulutgo', name: 'Bank SulutGo', shortName: 'SulutGo', code: 'SLG', type: 'bank', group: 'bpd', brandBg: '#B91C1C', brandText: '#FFFFFF', badge: 'BPD Sulut', desc: 'Bank SulutGo.'),
  WalletMeta(id: 'bankntb', name: 'Bank NTB Syariah', shortName: 'NTB Syariah', code: 'NTB', type: 'bank', group: 'bpd', brandBg: '#065F46', brandText: '#FFFFFF', badge: 'BPD NTB', desc: 'Bank NTB Syariah.'),
  WalletMeta(id: 'bankntt', name: 'Bank NTT', shortName: 'Bank NTT', code: 'NTT', type: 'bank', group: 'bpd', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'BPD NTT', desc: 'Bank Pembangunan Daerah NTT.'),
  WalletMeta(id: 'bankpapua', name: 'Bank Papua', shortName: 'Bank Papua', code: 'PPA', type: 'bank', group: 'bpd', brandBg: '#0F4C5C', brandText: '#FFFFFF', badge: 'BPD Papua', desc: 'Bank Pembangunan Daerah Papua.'),
  WalletMeta(id: 'bankmaluku', name: 'Bank Maluku Malut', shortName: 'Maluku Malut', code: 'MLK', type: 'bank', group: 'bpd', brandBg: '#0369A1', brandText: '#FFFFFF', badge: 'BPD Maluku', desc: 'Bank Maluku Malut.'),
];

final Map<String, WalletMeta> kWalletCatalogMap = {
  for (final w in kIndonesiaWalletCatalog) w.id: w,
};
