import 'dart:convert';

import 'package:brom/core/config/supabase_config.dart';
import 'package:brom/core/platform/file_export.dart';
import 'package:brom/data/brom/adventure_repository.dart';
import 'package:brom/data/brom/advisor_repository.dart';
import 'package:brom/data/brom/memory_repository.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/data/secure/secure_key_store.dart';
import 'package:brom/data/sync/cloud_auth_service.dart';
import 'package:brom/data/sync/cloud_sync_backend.dart';
import 'package:brom/data/sync/supabase_sync_service.dart';
import 'package:brom/features/export/backup_service.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'providers.g.dart';

const String _themeModeSettingKey = 'theme_mode';
const String _unitSystemSettingKey = 'unit_system';
const String _onboardingSettingKey = 'onboarding_completed';
const String _aiConfigSettingKey = 'ai_config_json';
const String _profileUpdatedSettingKey = 'profile_prefs_updated_at';

Future<void> _markProfilePrefsUpdated(AppDatabase db) {
  return db.setSetting(
    _profileUpdatedSettingKey,
    DateTime.now().toUtc().toIso8601String(),
  );
}

/// Non-secret AI provider and model selection persisted in [AppSettings] (never holds API keys).
class AiConfigState {
  const AiConfigState({
    required this.activeProvider,
    required this.modelsByProvider,
    required this.nativeToolsByProvider,
  });

  factory AiConfigState.defaults() {
    return AiConfigState(
      activeProvider: LlmProviderId.groq,
      modelsByProvider: {
        for (final p in LlmProviderId.values)
          p: recommendedModelsFor(p).first.id,
      },
      nativeToolsByProvider: {
        for (final p in LlmProviderId.values)
          p: recommendedModelsFor(p).first.supportsNativeTools,
      },
    );
  }

  final LlmProviderId activeProvider;
  final Map<LlmProviderId, String> modelsByProvider;
  final Map<LlmProviderId, bool> nativeToolsByProvider;

  String modelFor(LlmProviderId id) =>
      modelsByProvider[id] ?? recommendedModelsFor(id).first.id;

  bool nativeToolsFor(LlmProviderId id) =>
      nativeToolsByProvider[id] ??
      recommendedModelsFor(id).first.supportsNativeTools;

  String get activeModel => modelFor(activeProvider);
  bool get activeUseNativeTools => nativeToolsFor(activeProvider);

  AiConfigState copyWith({
    LlmProviderId? activeProvider,
    Map<LlmProviderId, String>? modelsByProvider,
    Map<LlmProviderId, bool>? nativeToolsByProvider,
  }) {
    return AiConfigState(
      activeProvider: activeProvider ?? this.activeProvider,
      modelsByProvider: modelsByProvider ?? this.modelsByProvider,
      nativeToolsByProvider:
          nativeToolsByProvider ?? this.nativeToolsByProvider,
    );
  }

  Map<String, dynamic> toJson() => {
    'activeProvider': activeProvider.name,
    'models': {for (final e in modelsByProvider.entries) e.key.name: e.value},
    'nativeTools': {
      for (final e in nativeToolsByProvider.entries) e.key.name: e.value,
    },
  };

  factory AiConfigState.fromJson(Map<String, dynamic> json) {
    final defaults = AiConfigState.defaults();
    final providerName = json['activeProvider'] as String?;
    final active = LlmProviderId.values.firstWhere(
      (p) => p.name == providerName,
      orElse: () => defaults.activeProvider,
    );
    final models = Map<LlmProviderId, String>.from(defaults.modelsByProvider);
    if (json['models'] is Map<String, Object?>) {
      for (final p in LlmProviderId.values) {
        final v = (json['models']! as Map<String, Object?>)[p.name];
        if (v is String && v.trim().isNotEmpty) {
          models[p] = migrateRetiredModelId(p, v);
        }
      }
    }
    final native = Map<LlmProviderId, bool>.from(
      defaults.nativeToolsByProvider,
    );
    if (json['nativeTools'] is Map<String, Object?>) {
      for (final p in LlmProviderId.values) {
        final v = (json['nativeTools']! as Map<String, Object?>)[p.name];
        if (v is bool) {
          native[p] = v;
        }
      }
    }
    return AiConfigState(
      activeProvider: active,
      modelsByProvider: models,
      nativeToolsByProvider: native,
    );
  }
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
SecureKeyStore secureKeyStore(Ref ref) {
  return SecureKeyStore();
}

@Riverpod(keepAlive: true)
ContentRepository contentRepository(Ref ref) {
  return ContentRepository(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
Future<void> contentSeed(Ref ref) async {
  final repo = ref.watch(contentRepositoryProvider);
  await repo.ensureSeeded();
}

@Riverpod(keepAlive: true)
Stream<List<ContentPackInfo>> contentPacks(Ref ref) async* {
  final repo = ref.watch(contentRepositoryProvider);
  await ref.watch(contentSeedProvider.future);
  if (!ref.mounted) return;
  yield* repo.watchPacks();
}

@Riverpod(keepAlive: true)
Stream<List<SpellEntry>> activeSpells(Ref ref) async* {
  final repo = ref.watch(contentRepositoryProvider);
  await ref.watch(contentSeedProvider.future);
  if (!ref.mounted) return;
  yield* repo.watchActiveSpells();
}

@Riverpod(keepAlive: true)
Stream<List<ItemEntry>> activeItems(Ref ref) async* {
  final repo = ref.watch(contentRepositoryProvider);
  await ref.watch(contentSeedProvider.future);
  if (!ref.mounted) return;
  yield* repo.watchActiveItems();
}

@Riverpod(keepAlive: true)
Stream<ContentIndex> activeContentIndex(Ref ref) async* {
  final repo = ref.watch(contentRepositoryProvider);
  await ref.watch(contentSeedProvider.future);
  if (!ref.mounted) return;
  yield* repo.watchActiveContentIndex();
}

@Riverpod(keepAlive: true)
CharacterRepository characterRepository(Ref ref) {
  return CharacterRepository(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
Stream<List<CharacterSummary>> characters(Ref ref) {
  return ref.watch(characterRepositoryProvider).watchAll();
}

@riverpod
Stream<CharacterDocument?> characterById(Ref ref, String id) {
  return ref.watch(characterRepositoryProvider).watchById(id);
}

@Riverpod(keepAlive: true)
CampaignRepository campaignRepository(Ref ref) {
  return CampaignRepository(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
Stream<List<CampaignSummary>> campaigns(Ref ref) {
  return ref.watch(campaignRepositoryProvider).watchAll();
}

@riverpod
Stream<CampaignDocument?> campaignById(Ref ref, String id) {
  return ref.watch(campaignRepositoryProvider).watchById(id);
}

@riverpod
Stream<List<SessionLogDocument>> campaignSessions(Ref ref, String campaignId) {
  return ref.watch(campaignRepositoryProvider).watchSessions(campaignId);
}

@riverpod
Stream<List<CampaignNoteDocument>> campaignNotes(Ref ref, String campaignId) {
  return ref.watch(campaignRepositoryProvider).watchNotes(campaignId);
}

@riverpod
Stream<Set<String>> favoriteIds(Ref ref) {
  return ref.watch(contentRepositoryProvider).watchFavoriteIds();
}

@Riverpod(keepAlive: true)
FileExporter fileExporter(Ref ref) => exportFileBytes;

@Riverpod(keepAlive: true)
BackupService backupService(Ref ref) {
  return BackupService(
    ref.watch(appDatabaseProvider),
    ref.watch(contentRepositoryProvider),
    ref.watch(characterRepositoryProvider),
    ref.watch(campaignRepositoryProvider),
    ref.watch(adventureRepositoryProvider),
    ref.watch(memoryRepositoryProvider),
  );
}

@riverpod
Future<DateTime?> lastBackupAt(Ref ref) {
  return ref.watch(backupServiceProvider).getLastBackupAt();
}

@riverpod
Future<bool> backupReminder(Ref ref) async {
  ref.watch(charactersProvider);
  ref.watch(campaignsProvider);
  ref.watch(contentPacksProvider);
  return ref
      .watch(backupServiceProvider)
      .shouldShowBackupReminder(isWeb: kIsWeb);
}

typedef LlmProviderFactory = LlmProvider Function(LlmProviderId id);

@Riverpod(keepAlive: true)
LlmProviderFactory llmProviderFactory(Ref ref) => createLlmProvider;

@Riverpod(keepAlive: true)
AdvisorRepository advisorRepository(Ref ref) {
  return AdvisorRepository(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
Stream<List<AdvisorThreadSummary>> advisorThreads(Ref ref) {
  return ref.watch(advisorRepositoryProvider).watchAll();
}

@riverpod
Stream<AdvisorThreadDocument?> advisorThreadById(Ref ref, String id) {
  return ref.watch(advisorRepositoryProvider).watchById(id);
}

@Riverpod(keepAlive: true)
AdventureRepository adventureRepository(Ref ref) {
  return AdventureRepository(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
Stream<List<AdventureSummary>> adventures(Ref ref) {
  return ref.watch(adventureRepositoryProvider).watchAll();
}

@riverpod
Stream<AdventureDocument?> adventureById(Ref ref, String id) {
  return ref.watch(adventureRepositoryProvider).watchById(id);
}

@riverpod
Stream<AdventureDocument?> adventureByCampaign(Ref ref, String campaignId) {
  return ref.watch(adventureRepositoryProvider).watchByCampaignId(campaignId);
}

@Riverpod(keepAlive: true)
MemoryRepository memoryRepository(Ref ref) {
  return MemoryRepository(ref.watch(appDatabaseProvider));
}

@riverpod
Stream<List<MemoryEntry>> memoriesByScope(Ref ref, String scopeId) {
  return ref.watch(memoryRepositoryProvider).watchByScope(scopeId);
}

@Riverpod(keepAlive: true)
class AiConfigController extends _$AiConfigController {
  @override
  Future<AiConfigState> build() async {
    final db = ref.watch(appDatabaseProvider);
    final raw = await db.getSetting(_aiConfigSettingKey);
    if (raw == null || raw.isEmpty) return AiConfigState.defaults();
    try {
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      return AiConfigState.fromJson(Map<String, dynamic>.from(decoded));
    } on Object {
      return AiConfigState.defaults();
    }
  }

  Future<void> _save(AiConfigState next) async {
    state = AsyncData(next);
    final db = ref.read(appDatabaseProvider);
    await db.setSetting(_aiConfigSettingKey, jsonEncode(next.toJson()));
    await _markProfilePrefsUpdated(db);
  }

  Future<void> setProvider(LlmProviderId provider) async {
    final cur = state.value ?? AiConfigState.defaults();
    await _save(cur.copyWith(activeProvider: provider));
  }

  Future<void> setModelFor(
    LlmProviderId provider,
    String model, {
    bool? useNativeTools,
  }) async {
    final cur = state.value ?? AiConfigState.defaults();
    final models = Map<LlmProviderId, String>.from(cur.modelsByProvider)
      ..[provider] = model.trim();
    final native = Map<LlmProviderId, bool>.from(cur.nativeToolsByProvider);
    if (useNativeTools != null) {
      native[provider] = useNativeTools;
    }
    await _save(
      cur.copyWith(modelsByProvider: models, nativeToolsByProvider: native),
    );
  }
}

@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  Future<ThemeMode> build() async {
    final db = ref.watch(appDatabaseProvider);
    final saved = await db.getSetting(_themeModeSettingKey);
    return _decode(saved);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AsyncData(mode);
    final db = ref.read(appDatabaseProvider);
    await db.setSetting(_themeModeSettingKey, _encode(mode));
    await _markProfilePrefsUpdated(db);
  }

  static ThemeMode _decode(String? raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static String _encode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }
}

@Riverpod(keepAlive: true)
class UnitSystemController extends _$UnitSystemController {
  @override
  Future<UnitSystem> build() async {
    final db = ref.watch(appDatabaseProvider);
    final saved = await db.getSetting(_unitSystemSettingKey);
    return saved == 'imperial' ? UnitSystem.imperial : UnitSystem.metric;
  }

  Future<void> setUnitSystem(UnitSystem system) async {
    state = AsyncData(system);
    final db = ref.read(appDatabaseProvider);
    await db.setSetting(_unitSystemSettingKey, system.name);
    await _markProfilePrefsUpdated(db);
  }
}

@Riverpod(keepAlive: true)
class OnboardingController extends _$OnboardingController {
  @override
  Future<bool> build() async {
    final db = ref.watch(appDatabaseProvider);
    final saved = await db.getSetting(_onboardingSettingKey);
    if (saved == 'true') return true;
    return ref.read(cloudAuthServiceProvider).currentUser != null;
  }

  Future<void> completeOnboarding() async {
    state = const AsyncData(true);
    final db = ref.read(appDatabaseProvider);
    await db.setSetting(_onboardingSettingKey, 'true');
    await _markProfilePrefsUpdated(db);
  }
}

class CloudSyncState {
  const CloudSyncState({
    this.isSyncing = false,
    this.lastSyncedAt,
    this.lastReport,
    this.lastError,
  });

  final bool isSyncing;
  final DateTime? lastSyncedAt;
  final SyncReport? lastReport;
  final String? lastError;

  CloudSyncState copyWith({
    bool? isSyncing,
    DateTime? lastSyncedAt,
    SyncReport? lastReport,
    String? lastError,
    bool clearError = false,
  }) {
    return CloudSyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastReport: lastReport ?? this.lastReport,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

@Riverpod(keepAlive: true)
SupabaseClient? supabaseClient(Ref ref) {
  return SupabaseConfig.isInitialized ? Supabase.instance.client : null;
}

@Riverpod(keepAlive: true)
CloudAuthService cloudAuthService(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) {
    return SupabaseCloudAuthService(client);
  }
  return OfflineCloudAuthService();
}

@Riverpod(keepAlive: true)
Stream<CloudUser?> cloudUser(Ref ref) async* {
  final auth = ref.watch(cloudAuthServiceProvider);
  yield auth.currentUser;
  yield* auth.onAuthStateChange;
}

@Riverpod(keepAlive: true)
CloudSyncBackend? cloudSyncBackend(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return client != null ? SupabaseCloudSyncBackend(client) : null;
}

@Riverpod(keepAlive: true)
SupabaseSyncService? supabaseSyncService(Ref ref) {
  final backend = ref.watch(cloudSyncBackendProvider);
  if (backend == null) return null;
  return SupabaseSyncService(
    db: ref.watch(appDatabaseProvider),
    backend: backend,
    contentRepository: ref.watch(contentRepositoryProvider),
    characterRepository: ref.watch(characterRepositoryProvider),
    campaignRepository: ref.watch(campaignRepositoryProvider),
    advisorRepository: ref.watch(advisorRepositoryProvider),
    adventureRepository: ref.watch(adventureRepositoryProvider),
    memoryRepository: ref.watch(memoryRepositoryProvider),
  );
}

@Riverpod(keepAlive: true)
class CloudSyncController extends _$CloudSyncController {
  String? _lastAutoSyncedUserId;
  Future<SyncReport?>? _inFlightSync;

  @override
  Future<CloudSyncState> build() async {
    final db = ref.watch(appDatabaseProvider);
    final rawLast = await db.getSetting(SupabaseSyncService.lastSyncSettingKey);
    final lastSyncedAt = rawLast == null ? null : DateTime.tryParse(rawLast);

    ref.listen<AsyncValue<CloudUser?>>(cloudUserProvider, (prev, next) {
      final user = next.value;
      if (user == null) {
        _lastAutoSyncedUserId = null;
      } else if (user.id != _lastAutoSyncedUserId) {
        _lastAutoSyncedUserId = user.id;
        Future.microtask(syncNow);
      }
    }, fireImmediately: true);

    return CloudSyncState(lastSyncedAt: lastSyncedAt);
  }

  Future<SyncReport?> syncNow() {
    final existing = _inFlightSync;
    if (existing != null) return existing;

    final future = _runSync().whenComplete(() {
      _inFlightSync = null;
    });
    _inFlightSync = future;
    return future;
  }

  Future<SyncReport?> _runSync() async {
    if (!ref.mounted) return null;
    final user =
        ref.read(cloudAuthServiceProvider).currentUser ??
        ref.read(cloudUserProvider).value;
    final service = ref.read(supabaseSyncServiceProvider);
    if (user == null || service == null) return null;

    final current = state.value ?? const CloudSyncState();
    if (current.isSyncing) return null;

    state = AsyncData(current.copyWith(isSyncing: true, clearError: true));
    try {
      final report = await service.syncAll(user.id);
      if (!ref.mounted) return report;
      state = AsyncData(
        CloudSyncState(
          isSyncing: false,
          lastSyncedAt: report.syncedAt,
          lastReport: report,
        ),
      );
      return report;
    } on Object catch (e) {
      if (!ref.mounted) return null;
      state = AsyncData(
        (state.value ?? const CloudSyncState()).copyWith(
          isSyncing: false,
          lastError: e.toString(),
        ),
      );
      return null;
    }
  }
}
