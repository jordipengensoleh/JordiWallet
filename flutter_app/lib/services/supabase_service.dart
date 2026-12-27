import 'dart:convert';
import 'package:http/http.dart' as http;

const String kSupabaseUrl = 'https://pczgqdmfwbehluxgugxo.supabase.co';
const String kSupabasePublishableKey = 'sb_publishable_d-U3FOTgCLPigTrIetkSYA_MWFkBlS_';
const String kAppBackupVersion = '2.1.0-flutter';

class SupabaseSession {
  final String accessToken;
  final String refreshToken;
  final int expiresAt;
  final String userId;
  final String email;

  const SupabaseSession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.userId,
    required this.email,
  });

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'expires_at': expiresAt,
        'user': {'id': userId, 'email': email},
      };

  static SupabaseSession? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final token = (json['access_token'] ?? '').toString();
    final user = json['user'] is Map ? Map<String, dynamic>.from(json['user'] as Map) : null;
    final uid = (user?['id'] ?? '').toString();
    if (token.isEmpty || uid.isEmpty) return null;
    final exp = json['expires_at'] is num
        ? (json['expires_at'] as num).toInt()
        : (DateTime.now().millisecondsSinceEpoch ~/ 1000) +
            ((json['expires_in'] is num) ? (json['expires_in'] as num).toInt() : 3600);
    return SupabaseSession(
      accessToken: token,
      refreshToken: (json['refresh_token'] ?? '').toString(),
      expiresAt: exp,
      userId: uid,
      email: (user?['email'] ?? '').toString(),
    );
  }
}

class CloudBackupRow {
  final Map<String, dynamic> payload;
  final String? updatedAt;
  final String? appVersion;

  const CloudBackupRow({
    required this.payload,
    this.updatedAt,
    this.appVersion,
  });
}

class AuthResult {
  final SupabaseSession? session;
  final bool needsEmailConfirmation;
  final String? error;

  const AuthResult({
    this.session,
    this.needsEmailConfirmation = false,
    this.error,
  });
}

class SupabaseService {
  static Future<AuthResult> signIn(String email, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse('$kSupabaseUrl/auth/v1/token?grant_type=password'),
            headers: const {
              'apikey': kSupabasePublishableKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));
      final data = _decodeMap(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final session = SupabaseSession.fromJson(data);
        if (session != null) return AuthResult(session: session);
      }
      final err = (data?['error_description'] ?? data?['msg'] ?? 'Email atau kata sandi salah.').toString();
      return AuthResult(error: err);
    } catch (_) {
      return const AuthResult(error: 'Gagal terhubung ke Supabase. Periksa koneksi internet.');
    }
  }

  static Future<AuthResult> signUp(String email, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse('$kSupabaseUrl/auth/v1/signup'),
            headers: const {
              'apikey': kSupabasePublishableKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));
      final data = _decodeMap(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final session = SupabaseSession.fromJson(data);
        if (session != null) return AuthResult(session: session);
        return const AuthResult(needsEmailConfirmation: true);
      }
      final err = (data?['msg'] ?? data?['error_description'] ?? 'Gagal mendaftar akun.').toString();
      return AuthResult(error: err);
    } catch (_) {
      return const AuthResult(error: 'Gagal terhubung ke Supabase. Periksa koneksi internet.');
    }
  }

  static Future<SupabaseSession?> refreshToken(SupabaseSession current) async {
    if (current.refreshToken.isEmpty) return null;
    try {
      final res = await http
          .post(
            Uri.parse('$kSupabaseUrl/auth/v1/token?grant_type=refresh_token'),
            headers: const {
              'apikey': kSupabasePublishableKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'refresh_token': current.refreshToken}),
          )
          .timeout(const Duration(seconds: 12));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return SupabaseSession.fromJson(_decodeMap(res.body));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> signOut(String accessToken) async {
    try {
      await http
          .post(
            Uri.parse('$kSupabaseUrl/auth/v1/logout'),
            headers: {
              'apikey': kSupabasePublishableKey,
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 8));
    } catch (_) {}
  }

  static Future<({CloudBackupRow? row, bool unauthorized, String? error})> fetchBackup(
    SupabaseSession session,
  ) async {
    try {
      final uri = Uri.parse(
        '$kSupabaseUrl/rest/v1/wallet_backups?select=payload,updated_at,app_version&user_id=eq.${Uri.encodeComponent(session.userId)}&limit=1',
      );
      final res = await http
          .get(
            uri,
            headers: {
              'apikey': kSupabasePublishableKey,
              'Authorization': 'Bearer ${session.accessToken}',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 401) {
        return (row: null, unauthorized: true, error: null);
      }
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final decoded = jsonDecode(res.body);
        if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
          final map = Map<String, dynamic>.from(decoded.first as Map);
          if (map['payload'] is Map) {
            return (
              row: CloudBackupRow(
                payload: Map<String, dynamic>.from(map['payload'] as Map),
                updatedAt: map['updated_at']?.toString(),
                appVersion: map['app_version']?.toString(),
              ),
              unauthorized: false,
              error: null,
            );
          }
        }
        return (row: null, unauthorized: false, error: null);
      }
      final err = _decodeMap(res.body);
      return (
        row: null,
        unauthorized: false,
        error: (err?['message'] ?? 'HTTP ${res.statusCode}').toString(),
      );
    } catch (_) {
      return (row: null, unauthorized: false, error: 'Gagal terhubung ke Supabase.');
    }
  }

  static Future<({bool ok, bool unauthorized, String? updatedAt, String? error})> upsertBackup(
    SupabaseSession session,
    Map<String, dynamic> stateJson,
  ) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    try {
      final res = await http
          .post(
            Uri.parse('$kSupabaseUrl/rest/v1/wallet_backups?on_conflict=user_id'),
            headers: {
              'apikey': kSupabasePublishableKey,
              'Authorization': 'Bearer ${session.accessToken}',
              'Content-Type': 'application/json',
              'Prefer': 'resolution=merge-duplicates,return=minimal',
            },
            body: jsonEncode({
              'user_id': session.userId,
              'payload': stateJson,
              'app_version': kAppBackupVersion,
              'updated_at': nowIso,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 401) {
        return (ok: false, unauthorized: true, updatedAt: null, error: null);
      }
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return (ok: true, unauthorized: false, updatedAt: nowIso, error: null);
      }
      final err = _decodeMap(res.body);
      return (
        ok: false,
        unauthorized: false,
        updatedAt: null,
        error: (err?['message'] ?? 'HTTP ${res.statusCode}').toString(),
      );
    } catch (_) {
      return (ok: false, unauthorized: false, updatedAt: null, error: 'Koneksi ke Supabase terputus.');
    }
  }

  static Map<String, dynamic>? _decodeMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }
}
