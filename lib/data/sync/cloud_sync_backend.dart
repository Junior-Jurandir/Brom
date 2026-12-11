import 'package:supabase_flutter/supabase_flutter.dart';

/// Provider-agnostic Postgres table I/O abstraction for testability with fakes.
abstract interface class CloudSyncBackend {
  Future<List<Map<String, dynamic>>> fetchTable(String table, String userId);
  Future<void> upsertRows(
    String table,
    List<Map<String, dynamic>> rows, {
    String? onConflict,
  });
  Future<Map<String, dynamic>?> fetchProfile(String userId);
  Future<void> upsertProfile(Map<String, dynamic> row);
}

/// Live Supabase PostgREST backend enforcing user-scoped queries under RLS.
class SupabaseCloudSyncBackend implements CloudSyncBackend {
  SupabaseCloudSyncBackend(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Map<String, dynamic>>> fetchTable(
    String table,
    String userId,
  ) async {
    final rows = await _client.from(table).select().eq('user_id', userId);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  @override
  Future<void> upsertRows(
    String table,
    List<Map<String, dynamic>> rows, {
    String? onConflict,
  }) async {
    if (rows.isEmpty) return;
    await _client.from(table).upsert(rows, onConflict: onConflict);
  }

  @override
  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return row == null ? null : Map<String, dynamic>.from(row);
  }

  @override
  Future<void> upsertProfile(Map<String, dynamic> row) async {
    await _client.from('profiles').upsert(row, onConflict: 'id');
  }
}
