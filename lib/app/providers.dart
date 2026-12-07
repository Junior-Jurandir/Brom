import 'dart:convert';

import 'package:brom/core/platform/file_export.dart';
import 'package:brom/data/brom/adventure_repository.dart';
import 'package:brom/data/brom/advisor_repository.dart';
import 'package:brom/data/brom/memory_repository.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/data/secure/secure_key_store.dart';
import 'package:brom/features/export/backup_service.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:content_model/content_model.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

const String _themeModeSettingKey = 'theme_mode';
const String _unitSystemSettingKey = 'unit_system';
const String _onboardingSettingKey = 'onboarding_completed';
const String _aiConfigSettingKey = 'ai_config_json';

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
          models[p] = v.trim();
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
    await ref
        .read(appDatabaseProvider)
        .setSetting(_aiConfigSettingKey, jsonEncode(next.toJson()));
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
  }
}

@Riverpod(keepAlive: true)
class OnboardingController extends _$OnboardingController {
  @override
  Future<bool> build() async {
    final db = ref.watch(appDatabaseProvider);
    final saved = await db.getSetting(_onboardingSettingKey);
    return saved == 'true';
  }

  Future<void> completeOnboarding() async {
    state = const AsyncData(true);
    final db = ref.read(appDatabaseProvider);
    await db.setSetting(_onboardingSettingKey, 'true');
  }
}
