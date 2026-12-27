import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wallet_models.dart';

const String kGeminiModel = 'gemini-3.8-flash';
const String kGeminiModelLabel = 'Gemini 3.8 Flash';

String stripAiModelFooter(String text) {
  return text.replaceFirst(RegExp(r'\n\n\*Model:\s*[^*]+\*\s*$'), '').trim();
}

class GeminiService {
  static Future<({String? reply, String? error})> ask({
    required String apiKey,
    required Map<String, dynamic> financialSnapshot,
    required String question,
    required List<AiChatMessage> recentMessages,
    AiReplyQuote? replyTo,
  }) async {
    final recentTurns = recentMessages
        .where((m) => !m.isError)
        .toList();
    final sliceStart = recentTurns.length > 6 ? recentTurns.length - 6 : 0;
    final historyLines = recentTurns.sublist(sliceStart).map((m) {
      final clean = stripAiModelFooter(m.text);
      final trimmed = clean.length > 320 ? clean.substring(0, 320) : clean;
      return '${m.role == 'user' ? 'User' : 'Asisten'}: $trimmed';
    }).join('\n');

    final historyBlock = historyLines.isEmpty ? '' : '\nRiwayat obrolan singkat sebelumnya:\n$historyLines\n';
    final replyBlock = replyTo == null
        ? ''
        : '\nPesan spesifik yang sedang dibalas user (${replyTo.role == 'user' ? 'Pesan user sebelumnya' : 'Balasan Asisten sebelumnya'}): "${replyTo.text}"\n';

    final prompt = 'Kamu adalah Asisten Keuangan Pribadi di aplikasi "Dompet Jordi".\n'
        'Data keuangan real-time user:\n${const JsonEncoder.withIndent('  ').convert(financialSnapshot)}\n'
        '$historyBlock$replyBlock\n'
        'Aturan: Jawab dengan bahasa Indonesia yang jelas, santai, pakai angka nyata dari data, sebutkan nama bank/e-wallet user, prioritaskan cicilan dan tabungan sebelum jajan/wishlist, ringkas dalam 3-4 poin.\n\n'
        'Pertanyaan user: "$question"';

    try {
      final res = await http
          .post(
            Uri.parse(
              'https://generativelanguage.googleapis.com/v1beta/models/$kGeminiModel:generateContent?key=${Uri.encodeComponent(apiKey)}',
            ),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ],
              'generationConfig': {
                'temperature': 0.65,
                'maxOutputTokens': 2048,
              },
            }),
          )
          .timeout(const Duration(seconds: 35));

      Map<String, dynamic>? data;
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map) data = Map<String, dynamic>.from(decoded);
      } catch (_) {}

      if (res.statusCode >= 200 && res.statusCode < 300 && data != null) {
        final candidates = data['candidates'];
        if (candidates is List && candidates.isNotEmpty) {
          final first = candidates.first;
          final parts = first is Map && first['content'] is Map ? first['content']['parts'] : null;
          if (parts is List) {
            final texts = parts
                .whereType<Map>()
                .where((p) => p['text'] != null && p['thought'] != true)
                .map((p) => p['text'].toString())
                .where((t) => t.isNotEmpty)
                .toList();
            if (texts.isNotEmpty) {
              return (reply: texts.join('\n'), error: null);
            }
          }
        }
        return (reply: null, error: '$kGeminiModel: respons kosong dari server');
      }

      final errMsg = data?['error'] is Map ? data!['error']['message']?.toString() : null;
      return (reply: null, error: '$kGeminiModel: ${errMsg ?? 'HTTP ${res.statusCode}'}');
    } catch (e) {
      return (reply: null, error: '$kGeminiModel: gagal terhubung ke internet');
    }
  }
}
