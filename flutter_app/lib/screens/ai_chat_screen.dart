import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/wallet_models.dart';
import '../services/gemini_service.dart';
import '../state/wallet_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_ui.dart';

class AiChatScreen extends StatefulWidget {
  final WalletStore store;
  const AiChatScreen({super.key, required this.store});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _inputCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _inputFocus = FocusNode();
  bool _showKeyBar = false;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _keyCtrl.text = widget.store.geminiApiKey;
    _showKeyBar = widget.store.geminiApiKey.isEmpty;
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _keyCtrl.dispose();
    _scrollCtrl.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text, {AiReplyQuote? overrideReply}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || widget.store.isAiLoading) return;
    _inputCtrl.clear();
    _scrollToBottom();
    await widget.store.sendAiMessage(trimmed, overrideReply: overrideReply);
    _scrollToBottom();
  }

  void _copy(String text, String toast) {
    Clipboard.setData(ClipboardData(text: text));
    showAppSnack(context, toast);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final s = widget.store;
    final health = s.evaluateFinancialHealth();

    return Column(
      children: [
        // Top Header Strip inside tab
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          decoration: BoxDecoration(
            color: c.bgCard,
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Asisten Keuangan AI', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                    Text('$kGeminiModelLabel · Sinkron semua dompet', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Atur Gemini API Key',
                onPressed: () {
                  _keyCtrl.text = s.geminiApiKey;
                  setState(() => _showKeyBar = !_showKeyBar);
                },
                icon: Icon(Icons.key_outlined, size: 20, color: c.inkSecondary),
              ),
              IconButton(
                tooltip: 'Bersihkan riwayat chat',
                onPressed: () {
                  s.clearAiChatHistory();
                  showAppSnack(context, 'Riwayat obrolan AI dibersihkan.');
                },
                icon: Icon(Icons.delete_outline, size: 20, color: c.inkSecondary),
              ),
            ],
          ),
        ),

        // Inline API Key bar
        if (_showKeyBar)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.bgSubtle, border: Border(bottom: BorderSide(color: c.border))),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _keyCtrl,
                    obscureText: _obscureKey,
                    decoration: InputDecoration(
                      hintText: 'Tempel Gemini API Key (AIzaSy...)',
                      suffixIcon: IconButton(
                        icon: Icon(_obscureKey ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18),
                        onPressed: () => setState(() => _obscureKey = !_obscureKey),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                  onPressed: () {
                    s.saveGeminiApiKey(_keyCtrl.text);
                    setState(() => _showKeyBar = false);
                    showAppSnack(context, 'Gemini API Key disimpan.');
                  },
                  child: const Text('Simpan'),
                ),
              ],
            ),
          ),

        // Live Context Strip
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(color: c.bgSubtle, border: Border(bottom: BorderSide(color: c.border))),
          child: Row(
            children: [
              _ctxTile(c, 'Siap pakai', s.displayMoney(health.totalSafe), c.brandInk),
              const SizedBox(width: 6),
              _ctxTile(c, 'Aman tabungan', s.displayMoney(health.sm.safeToSpend), c.amberInk),
              const SizedBox(width: 6),
              _ctxTile(c, 'Keluar bln ini', s.displayMoney(health.monthExpense), c.dangerInk),
            ],
          ),
        ),

        // Chat Messages List
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(16),
            itemCount: s.aiChatHistory.length + (s.isAiLoading ? 1 : 0),
            itemBuilder: (ctx, i) {
              if (i == s.aiChatHistory.length) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: c.brand)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(s.aiLoadingStatus, style: TextStyle(fontSize: 12, color: c.inkSecondary)),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return _bubble(c, s, s.aiChatHistory[i]);
            },
          ),
        ),

        // Quick Prompts
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: c.isGlass ? const Color(0x660B0E16) : c.bgSubtle, border: Border(top: BorderSide(color: c.border))),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final p in const [
                ('Analisis Keuangan', 'Analisis kondisi keuanganku saat ini di semua bank dan e-wallet, apakah sudah sehat atau terlalu boros?'),
                ('Alokasi Gaji', 'Bantu aku membagi alokasi gaji ke dompet-dompet aktif, tabungan bulanan, dan cicilan bulan ini.'),
                ('Cek Cicilanku', 'Cek cicilan dan paylater aku. Apakah masih sehat dibanding pemasukan dan gimana strategi biar cepat lunas?'),
                ('Wishlist Aman?', 'Berdasarkan dana siap pakai dan target tabungan sekarang, wishlist mana yang aman untuk dibeli?'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6, top: 6, bottom: 6),
                  child: GlassChip(
                    label: p.$1,
                    selected: false,
                    onTap: () => _send(p.$2),
                  ),
                ),
            ],
          ),
        ),

        // Reply Quote Preview Bar
        if (s.activeAiReply != null)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            decoration: BoxDecoration(color: c.bgSubtle, border: Border(top: BorderSide(color: c.border))),
            child: Row(
              children: [
                Container(width: 3, height: 32, decoration: BoxDecoration(color: c.brand, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.activeAiReply!.role == 'user' ? 'Membalas pesanmu' : 'Membalas Asisten AI',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.brandInk),
                      ),
                      Text(
                        s.activeAiReply!.text.replaceAll(RegExp(r'\s+'), ' '),
                        style: TextStyle(fontSize: 12, color: c.inkSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: 18, color: c.inkSecondary),
                  onPressed: s.clearAiReplyTarget,
                ),
              ],
            ),
          ),

        // Input Bar (smoked glass pill bar in Modern Glass, adding extra bottom padding when extendBody)
        Container(
          padding: EdgeInsets.fromLTRB(12, 8, 12, c.isGlass ? 88 : 10),
          decoration: BoxDecoration(
            color: c.isGlass ? const Color(0x800B0E16) : c.bgCard,
            border: Border(top: BorderSide(color: c.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputCtrl,
                  focusNode: _inputFocus,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (v) => _send(v),
                  decoration: const InputDecoration(hintText: 'Ketik pertanyaan keuanganmu'),
                ),
              ),
              const SizedBox(width: 8),
              JellyTap(
                onTap: s.isAiLoading ? null : () => _send(_inputCtrl.text),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: c.isGlass ? const Color(0x38FFFFFF) : const Color(0xFF0B6E4F),
                    borderRadius: BorderRadius.circular(c.isGlass ? 22 : 12),
                    border: c.isGlass ? Border.all(color: const Color(0x99FFFFFF)) : null,
                    boxShadow: c.isGlass ? const [BoxShadow(color: Color(0x38FFFFFF), blurRadius: 14)] : null,
                  ),
                  child: Icon(Icons.send, size: 18, color: Colors.white, shadows: c.isGlass ? c.activeNeonShadows : null),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bubble(AppColors c, WalletStore s, AiChatMessage msg) {
    final isUser = msg.role == 'user';
    final cleanText = isUser ? msg.text : stripAiModelFooter(msg.text);
    final displayText = isUser ? cleanText : cleanText.replaceAll('**', '');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: GestureDetector(
          onTap: () => _openMessageMenu(context, s, msg),
          onLongPress: () => _openMessageMenu(context, s, msg),
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isUser
                  ? const Color(0xFF0B6E4F)
                  : (msg.isError ? c.dangerSoft : c.bgSubtle),
              border: msg.isError ? Border.all(color: c.dangerBorder) : null,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (msg.replyTo != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.black.withValues(alpha: 0.16) : c.bgCard,
                      borderRadius: BorderRadius.circular(6),
                      border: Border(left: BorderSide(color: isUser ? Colors.white70 : c.brand, width: 2.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.replyTo!.role == 'user' ? 'Pesanmu' : 'Asisten AI',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isUser ? Colors.white : c.brandInk),
                        ),
                        Text(
                          msg.replyTo!.text.replaceAll(RegExp(r'\s+'), ' '),
                          style: TextStyle(fontSize: 11, color: isUser ? Colors.white70 : c.inkSecondary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
                SelectableText(
                  displayText,
                  onTap: () => _openMessageMenu(context, s, msg),
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: isUser ? Colors.white : (msg.isError ? c.dangerInk : c.inkPrimary),
                  ),
                ),
                if (msg.isError && msg.retryText != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Ketuk pesan ini untuk salin atau kirim ulang',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.dangerInk),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openMessageMenu(BuildContext context, WalletStore s, AiChatMessage msg) {
    final c = AppColors.of(context);
    final isUser = msg.role == 'user';
    final cleanText = isUser ? msg.text : stripAiModelFooter(msg.text);
    final preview = cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();

    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: c.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(10)),
              child: Text(
                preview,
                style: TextStyle(fontSize: 12, color: c.inkSecondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),
            if (isUser) ...[
              ListTile(
                leading: Icon(Icons.copy_outlined, size: 20, color: c.inkPrimary),
                title: Text('Salin', style: TextStyle(fontSize: 14, color: c.inkPrimary)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _copy(msg.text, 'Pesanmu disalin.');
                },
              ),
              ListTile(
                leading: Icon(Icons.reply_outlined, size: 20, color: c.inkPrimary),
                title: Text('Balas', style: TextStyle(fontSize: 14, color: c.inkPrimary)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  s.setAiReplyTarget(msg);
                  _inputFocus.requestFocus();
                },
              ),
              ListTile(
                leading: Icon(Icons.refresh, size: 20, color: c.brandInk),
                title: Text('Kirim ulang', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.brandInk)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _send(msg.text, overrideReply: msg.replyTo);
                },
              ),
            ] else if (msg.isError && msg.retryText != null) ...[
              ListTile(
                leading: Icon(Icons.copy_outlined, size: 20, color: c.amberInk),
                title: Text('Salin pesan yang gagal terkirim', style: TextStyle(fontSize: 14, color: c.inkPrimary)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _copy(msg.retryText!, 'Pesanmu yang gagal terkirim disalin.');
                },
              ),
              ListTile(
                leading: Icon(Icons.refresh, size: 20, color: c.brandInk),
                title: Text('Kirim ulang', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.brandInk)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _send(msg.retryText!, overrideReply: msg.retryReplyTo);
                },
              ),
              ListTile(
                leading: Icon(Icons.error_outline, size: 20, color: c.inkSecondary),
                title: Text('Salin pesan error', style: TextStyle(fontSize: 14, color: c.inkSecondary)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _copy(cleanText, 'Pesan error disalin.');
                },
              ),
            ] else ...[
              ListTile(
                leading: Icon(Icons.copy_outlined, size: 20, color: c.inkPrimary),
                title: Text('Salin', style: TextStyle(fontSize: 14, color: c.inkPrimary)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _copy(cleanText, 'Balasan AI disalin.');
                },
              ),
              ListTile(
                leading: Icon(Icons.reply_outlined, size: 20, color: c.inkPrimary),
                title: Text('Balas', style: TextStyle(fontSize: 14, color: c.inkPrimary)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  s.setAiReplyTarget(msg);
                  _inputFocus.requestFocus();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _ctxTile(AppColors c, String label, String val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(color: c.bgCard, borderRadius: BorderRadius.circular(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 10, color: c.inkSecondary), overflow: TextOverflow.ellipsis),
            Text(val, style: kTabular.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: color), overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
