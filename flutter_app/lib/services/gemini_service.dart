import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wallet_models.dart';

const String kGeminiModel = 'gemini-3.8-flash';
const String kGeminiModelLabel = 'Gemini 3.8 Flash';
const List<Duration> kGeminiRetryDelays = [
  Duration(milliseconds: 1500),
  Duration(milliseconds: 3000),
  Duration(milliseconds: 5000),
];

String stripAiModelFooter(String text) {
  return text.replaceFirst(RegExp(r'\n\n\*Model:\s*[^*]+\*\s*$'), '').trim();
}

bool isRetryableGeminiError(int statusCode, String message) {
  if (statusCode == 500 || statusCode == 502 || statusCode == 503 || statusCode == 504) {
    return true;
  }
  final low = message.toLowerCase();
  return low.contains('high demand') || low.contains('overloaded') || low.contains('unavailable');
}

class GeminiService {
  static Future<({String? reply, String? error, int statusCode, int attempts})> ask({
    required String apiKey,
    required Map<String, dynamic> financialSnapshot,
    required String question,
    required List<AiChatMessage> recentMessages,
    AiReplyQuote? replyTo,
    void Function(String statusMessage)? onStatus,
  }) async {
    final recentTurns = recentMessages.where((m) => !m.isError).toList();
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

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$kGeminiModel:generateContent?key=${Uri.encodeComponent(apiKey)}',
    );
    final body = jsonEncode({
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
    });

    final maxAttempts = kGeminiRetryDelays.length + 1;
    var lastStatus = 0;
    var lastError = 'gagal terhubung ke internet';

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final res = await http
            .post(uri, headers: const {'Content-Type': 'application/json'}, body: body)
            .timeout(const Duration(seconds: 35));

        lastStatus = res.statusCode;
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
                return (reply: texts.join('\n'), error: null, statusCode: res.statusCode, attempts: attempt);
              }
            }
          }
          lastError = 'respons kosong dari server';
          if (attempt < maxAttempts) {
            onStatus?.call('Respons kosong, mencoba ulang ($attempt/${kGeminiRetryDelays.length})...');
            await Future.delayed(kGeminiRetryDelays[attempt - 1]);
            continue;
          }
          break;
        }

        final errMsg = data?['error'] is Map ? data!['error']['message']?.toString() : null;
        lastError = errMsg ?? 'HTTP ${res.statusCode}';

        if (isRetryableGeminiError(res.statusCode, lastError) && attempt < maxAttempts) {
          onStatus?.call('Server Gemini 3.8 Flash sedang padat, mencoba ulang ($attempt/${kGeminiRetryDelays.length})...');
          await Future.delayed(kGeminiRetryDelays[attempt - 1]);
          continue;
        }
        break;
      } catch (_) {
        lastStatus = 0;
        lastError = 'gagal terhubung ke internet';
        if (attempt < maxAttempts) {
          onStatus?.call('Koneksi lambat, mencoba ulang ($attempt/${kGeminiRetryDelays.length})...');
          await Future.delayed(kGeminiRetryDelays[attempt - 1]);
          continue;
        }
        break;
      }
    }

    return (reply: null, error: lastError, statusCode: lastStatus, attempts: maxAttempts);
  }
}
