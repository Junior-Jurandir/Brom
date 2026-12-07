import 'package:brom/core/platform/file_export.dart';
import 'package:brom/data/campaigns/campaign_repository.dart';
import 'package:brom/data/characters/character_repository.dart';
import 'package:brom/data/content/content_repository.dart';
import 'package:brom/data/db/app_database.dart';
import 'package:brom/data/secure/secure_key_store.dart';
import 'package:brom/features/export/backup_service.dart';
import 'package:content_model/content_model.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

const String _themeModeSettingKey = 'theme_mode';
const String _unitSystemSettingKey = 'unit_system';
const String _onboardingSettingKey = 'onboarding_completed';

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
