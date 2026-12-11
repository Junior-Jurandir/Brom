// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'59cce38d45eeaba199eddd097d8e149d66f9f3e1';

@ProviderFor(secureKeyStore)
final secureKeyStoreProvider = SecureKeyStoreProvider._();

final class SecureKeyStoreProvider
    extends $FunctionalProvider<SecureKeyStore, SecureKeyStore, SecureKeyStore>
    with $Provider<SecureKeyStore> {
  SecureKeyStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'secureKeyStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$secureKeyStoreHash();

  @$internal
  @override
  $ProviderElement<SecureKeyStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SecureKeyStore create(Ref ref) {
    return secureKeyStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SecureKeyStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SecureKeyStore>(value),
    );
  }
}

String _$secureKeyStoreHash() => r'774aebc1022ae16d98a37db5f07bad09545fd3f2';

@ProviderFor(contentRepository)
final contentRepositoryProvider = ContentRepositoryProvider._();

final class ContentRepositoryProvider
    extends
        $FunctionalProvider<
          ContentRepository,
          ContentRepository,
          ContentRepository
        >
    with $Provider<ContentRepository> {
  ContentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contentRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contentRepositoryHash();

  @$internal
  @override
  $ProviderElement<ContentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ContentRepository create(Ref ref) {
    return contentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContentRepository>(value),
    );
  }
}

String _$contentRepositoryHash() => r'f552ccb4e1e4622980fdd3934727c774933121fc';

@ProviderFor(contentSeed)
final contentSeedProvider = ContentSeedProvider._();

final class ContentSeedProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  ContentSeedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contentSeedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contentSeedHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return contentSeed(ref);
  }
}

String _$contentSeedHash() => r'30ce4327a1ad9758824154014acb63d8484604c0';

@ProviderFor(contentPacks)
final contentPacksProvider = ContentPacksProvider._();

final class ContentPacksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ContentPackInfo>>,
          List<ContentPackInfo>,
          Stream<List<ContentPackInfo>>
        >
    with
        $FutureModifier<List<ContentPackInfo>>,
        $StreamProvider<List<ContentPackInfo>> {
  ContentPacksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contentPacksProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contentPacksHash();

  @$internal
  @override
  $StreamProviderElement<List<ContentPackInfo>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ContentPackInfo>> create(Ref ref) {
    return contentPacks(ref);
  }
}

String _$contentPacksHash() => r'49fd189f2c0e9291e075cff51fa9058181f23ffb';

@ProviderFor(activeSpells)
final activeSpellsProvider = ActiveSpellsProvider._();

final class ActiveSpellsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SpellEntry>>,
          List<SpellEntry>,
          Stream<List<SpellEntry>>
        >
    with $FutureModifier<List<SpellEntry>>, $StreamProvider<List<SpellEntry>> {
  ActiveSpellsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeSpellsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeSpellsHash();

  @$internal
  @override
  $StreamProviderElement<List<SpellEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SpellEntry>> create(Ref ref) {
    return activeSpells(ref);
  }
}

String _$activeSpellsHash() => r'08be86cf23f7a551f77e0d3ae16e42c8ba1b7c14';

@ProviderFor(activeItems)
final activeItemsProvider = ActiveItemsProvider._();

final class ActiveItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ItemEntry>>,
          List<ItemEntry>,
          Stream<List<ItemEntry>>
        >
    with $FutureModifier<List<ItemEntry>>, $StreamProvider<List<ItemEntry>> {
  ActiveItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeItemsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeItemsHash();

  @$internal
  @override
  $StreamProviderElement<List<ItemEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ItemEntry>> create(Ref ref) {
    return activeItems(ref);
  }
}

String _$activeItemsHash() => r'a5766d0b72529b09352fd6faf08849d55385dd0f';

@ProviderFor(activeContentIndex)
final activeContentIndexProvider = ActiveContentIndexProvider._();

final class ActiveContentIndexProvider
    extends
        $FunctionalProvider<
          AsyncValue<ContentIndex>,
          ContentIndex,
          Stream<ContentIndex>
        >
    with $FutureModifier<ContentIndex>, $StreamProvider<ContentIndex> {
  ActiveContentIndexProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeContentIndexProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeContentIndexHash();

  @$internal
  @override
  $StreamProviderElement<ContentIndex> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ContentIndex> create(Ref ref) {
    return activeContentIndex(ref);
  }
}

String _$activeContentIndexHash() =>
    r'8377f931573a858f39b6e460413a1c77afae484a';

@ProviderFor(characterRepository)
final characterRepositoryProvider = CharacterRepositoryProvider._();

final class CharacterRepositoryProvider
    extends
        $FunctionalProvider<
          CharacterRepository,
          CharacterRepository,
          CharacterRepository
        >
    with $Provider<CharacterRepository> {
  CharacterRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'characterRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$characterRepositoryHash();

  @$internal
  @override
  $ProviderElement<CharacterRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CharacterRepository create(Ref ref) {
    return characterRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CharacterRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CharacterRepository>(value),
    );
  }
}

String _$characterRepositoryHash() =>
    r'b9dd3d1b05d6c522f48da67a1cfff147fdcf6bf8';

@ProviderFor(characters)
final charactersProvider = CharactersProvider._();

final class CharactersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CharacterSummary>>,
          List<CharacterSummary>,
          Stream<List<CharacterSummary>>
        >
    with
        $FutureModifier<List<CharacterSummary>>,
        $StreamProvider<List<CharacterSummary>> {
  CharactersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'charactersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$charactersHash();

  @$internal
  @override
  $StreamProviderElement<List<CharacterSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CharacterSummary>> create(Ref ref) {
    return characters(ref);
  }
}

String _$charactersHash() => r'62744bd805af72f35dc10526669c577bc36b3c06';

@ProviderFor(characterById)
final characterByIdProvider = CharacterByIdFamily._();

final class CharacterByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<CharacterDocument?>,
          CharacterDocument?,
          Stream<CharacterDocument?>
        >
    with
        $FutureModifier<CharacterDocument?>,
        $StreamProvider<CharacterDocument?> {
  CharacterByIdProvider._({
    required CharacterByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'characterByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$characterByIdHash();

  @override
  String toString() {
    return r'characterByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<CharacterDocument?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<CharacterDocument?> create(Ref ref) {
    final argument = this.argument as String;
    return characterById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CharacterByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$characterByIdHash() => r'97bf3c09058304a34aaa002e0f9a98c1cfb2ba9c';

final class CharacterByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<CharacterDocument?>, String> {
  CharacterByIdFamily._()
    : super(
        retry: null,
        name: r'characterByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CharacterByIdProvider call(String id) =>
      CharacterByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'characterByIdProvider';
}

@ProviderFor(campaignRepository)
final campaignRepositoryProvider = CampaignRepositoryProvider._();

final class CampaignRepositoryProvider
    extends
        $FunctionalProvider<
          CampaignRepository,
          CampaignRepository,
          CampaignRepository
        >
    with $Provider<CampaignRepository> {
  CampaignRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'campaignRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campaignRepositoryHash();

  @$internal
  @override
  $ProviderElement<CampaignRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CampaignRepository create(Ref ref) {
    return campaignRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CampaignRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CampaignRepository>(value),
    );
  }
}

String _$campaignRepositoryHash() =>
    r'ac7cea15122a2be2a9f74f8e1f3561b2a9a8589a';

@ProviderFor(campaigns)
final campaignsProvider = CampaignsProvider._();

final class CampaignsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CampaignSummary>>,
          List<CampaignSummary>,
          Stream<List<CampaignSummary>>
        >
    with
        $FutureModifier<List<CampaignSummary>>,
        $StreamProvider<List<CampaignSummary>> {
  CampaignsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'campaignsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$campaignsHash();

  @$internal
  @override
  $StreamProviderElement<List<CampaignSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CampaignSummary>> create(Ref ref) {
    return campaigns(ref);
  }
}

String _$campaignsHash() => r'098a6c35fadd9944098a786cb79963a149212447';

@ProviderFor(campaignById)
final campaignByIdProvider = CampaignByIdFamily._();

final class CampaignByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<CampaignDocument?>,
          CampaignDocument?,
          Stream<CampaignDocument?>
        >
    with
        $FutureModifier<CampaignDocument?>,
        $StreamProvider<CampaignDocument?> {
  CampaignByIdProvider._({
    required CampaignByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'campaignByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$campaignByIdHash();

  @override
  String toString() {
    return r'campaignByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<CampaignDocument?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<CampaignDocument?> create(Ref ref) {
    final argument = this.argument as String;
    return campaignById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CampaignByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$campaignByIdHash() => r'df8635a4981a1f1d0e0990d880686ccfa5229ccb';

final class CampaignByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<CampaignDocument?>, String> {
  CampaignByIdFamily._()
    : super(
        retry: null,
        name: r'campaignByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CampaignByIdProvider call(String id) =>
      CampaignByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'campaignByIdProvider';
}

@ProviderFor(campaignSessions)
final campaignSessionsProvider = CampaignSessionsFamily._();

final class CampaignSessionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SessionLogDocument>>,
          List<SessionLogDocument>,
          Stream<List<SessionLogDocument>>
        >
    with
        $FutureModifier<List<SessionLogDocument>>,
        $StreamProvider<List<SessionLogDocument>> {
  CampaignSessionsProvider._({
    required CampaignSessionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'campaignSessionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$campaignSessionsHash();

  @override
  String toString() {
    return r'campaignSessionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<SessionLogDocument>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SessionLogDocument>> create(Ref ref) {
    final argument = this.argument as String;
    return campaignSessions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CampaignSessionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$campaignSessionsHash() => r'04ccc06fe35d012d6aff9fe87229f9dce6a8a0c4';

final class CampaignSessionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<SessionLogDocument>>, String> {
  CampaignSessionsFamily._()
    : super(
        retry: null,
        name: r'campaignSessionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CampaignSessionsProvider call(String campaignId) =>
      CampaignSessionsProvider._(argument: campaignId, from: this);

  @override
  String toString() => r'campaignSessionsProvider';
}

@ProviderFor(campaignNotes)
final campaignNotesProvider = CampaignNotesFamily._();

final class CampaignNotesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CampaignNoteDocument>>,
          List<CampaignNoteDocument>,
          Stream<List<CampaignNoteDocument>>
        >
    with
        $FutureModifier<List<CampaignNoteDocument>>,
        $StreamProvider<List<CampaignNoteDocument>> {
  CampaignNotesProvider._({
    required CampaignNotesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'campaignNotesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$campaignNotesHash();

  @override
  String toString() {
    return r'campaignNotesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<CampaignNoteDocument>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CampaignNoteDocument>> create(Ref ref) {
    final argument = this.argument as String;
    return campaignNotes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CampaignNotesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$campaignNotesHash() => r'fff54373b9f153b1b622ec453754b8e49589052b';

final class CampaignNotesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<CampaignNoteDocument>>, String> {
  CampaignNotesFamily._()
    : super(
        retry: null,
        name: r'campaignNotesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CampaignNotesProvider call(String campaignId) =>
      CampaignNotesProvider._(argument: campaignId, from: this);

  @override
  String toString() => r'campaignNotesProvider';
}

@ProviderFor(favoriteIds)
final favoriteIdsProvider = FavoriteIdsProvider._();

final class FavoriteIdsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  FavoriteIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteIdsHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return favoriteIds(ref);
  }
}

String _$favoriteIdsHash() => r'55c7a950d0de26a1e2cc42b8029f285eee8b516f';

@ProviderFor(fileExporter)
final fileExporterProvider = FileExporterProvider._();

final class FileExporterProvider
    extends $FunctionalProvider<FileExporter, FileExporter, FileExporter>
    with $Provider<FileExporter> {
  FileExporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileExporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fileExporterHash();

  @$internal
  @override
  $ProviderElement<FileExporter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FileExporter create(Ref ref) {
    return fileExporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FileExporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FileExporter>(value),
    );
  }
}

String _$fileExporterHash() => r'2caa70bda6b101fc05965fdfb6890c88ac4e0529';

@ProviderFor(backupService)
final backupServiceProvider = BackupServiceProvider._();

final class BackupServiceProvider
    extends $FunctionalProvider<BackupService, BackupService, BackupService>
    with $Provider<BackupService> {
  BackupServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupServiceHash();

  @$internal
  @override
  $ProviderElement<BackupService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupService create(Ref ref) {
    return backupService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupService>(value),
    );
  }
}

String _$backupServiceHash() => r'75a93a2e309267c36d78d0cd3446f7fa7ba67987';

@ProviderFor(lastBackupAt)
final lastBackupAtProvider = LastBackupAtProvider._();

final class LastBackupAtProvider
    extends
        $FunctionalProvider<
          AsyncValue<DateTime?>,
          DateTime?,
          FutureOr<DateTime?>
        >
    with $FutureModifier<DateTime?>, $FutureProvider<DateTime?> {
  LastBackupAtProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastBackupAtProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastBackupAtHash();

  @$internal
  @override
  $FutureProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DateTime?> create(Ref ref) {
    return lastBackupAt(ref);
  }
}

String _$lastBackupAtHash() => r'e9b05300ad2711e5642640b5faeb9b47616b137d';

@ProviderFor(backupReminder)
final backupReminderProvider = BackupReminderProvider._();

final class BackupReminderProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  BackupReminderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupReminderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupReminderHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return backupReminder(ref);
  }
}

String _$backupReminderHash() => r'f0c5872b633481a21908f59f5f15a027eac07261';

@ProviderFor(llmProviderFactory)
final llmProviderFactoryProvider = LlmProviderFactoryProvider._();

final class LlmProviderFactoryProvider
    extends
        $FunctionalProvider<
          LlmProviderFactory,
          LlmProviderFactory,
          LlmProviderFactory
        >
    with $Provider<LlmProviderFactory> {
  LlmProviderFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'llmProviderFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$llmProviderFactoryHash();

  @$internal
  @override
  $ProviderElement<LlmProviderFactory> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LlmProviderFactory create(Ref ref) {
    return llmProviderFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LlmProviderFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LlmProviderFactory>(value),
    );
  }
}

String _$llmProviderFactoryHash() =>
    r'd1174753c5a7c276ebd8de510c0f851fafc2fb0f';

@ProviderFor(advisorRepository)
final advisorRepositoryProvider = AdvisorRepositoryProvider._();

final class AdvisorRepositoryProvider
    extends
        $FunctionalProvider<
          AdvisorRepository,
          AdvisorRepository,
          AdvisorRepository
        >
    with $Provider<AdvisorRepository> {
  AdvisorRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'advisorRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$advisorRepositoryHash();

  @$internal
  @override
  $ProviderElement<AdvisorRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AdvisorRepository create(Ref ref) {
    return advisorRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdvisorRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdvisorRepository>(value),
    );
  }
}

String _$advisorRepositoryHash() => r'3798d2df32e1a0222f39e128c91c959a038c24b0';

@ProviderFor(advisorThreads)
final advisorThreadsProvider = AdvisorThreadsProvider._();

final class AdvisorThreadsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdvisorThreadSummary>>,
          List<AdvisorThreadSummary>,
          Stream<List<AdvisorThreadSummary>>
        >
    with
        $FutureModifier<List<AdvisorThreadSummary>>,
        $StreamProvider<List<AdvisorThreadSummary>> {
  AdvisorThreadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'advisorThreadsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$advisorThreadsHash();

  @$internal
  @override
  $StreamProviderElement<List<AdvisorThreadSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<AdvisorThreadSummary>> create(Ref ref) {
    return advisorThreads(ref);
  }
}

String _$advisorThreadsHash() => r'd0ed96ee7b89f1762b8d33d942f99db7e1bdc15e';

@ProviderFor(advisorThreadById)
final advisorThreadByIdProvider = AdvisorThreadByIdFamily._();

final class AdvisorThreadByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<AdvisorThreadDocument?>,
          AdvisorThreadDocument?,
          Stream<AdvisorThreadDocument?>
        >
    with
        $FutureModifier<AdvisorThreadDocument?>,
        $StreamProvider<AdvisorThreadDocument?> {
  AdvisorThreadByIdProvider._({
    required AdvisorThreadByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'advisorThreadByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$advisorThreadByIdHash();

  @override
  String toString() {
    return r'advisorThreadByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<AdvisorThreadDocument?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<AdvisorThreadDocument?> create(Ref ref) {
    final argument = this.argument as String;
    return advisorThreadById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdvisorThreadByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$advisorThreadByIdHash() => r'cefdb689fc65a8eafd942853c074b75e5920bff0';

final class AdvisorThreadByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<AdvisorThreadDocument?>, String> {
  AdvisorThreadByIdFamily._()
    : super(
        retry: null,
        name: r'advisorThreadByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AdvisorThreadByIdProvider call(String id) =>
      AdvisorThreadByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'advisorThreadByIdProvider';
}

@ProviderFor(adventureRepository)
final adventureRepositoryProvider = AdventureRepositoryProvider._();

final class AdventureRepositoryProvider
    extends
        $FunctionalProvider<
          AdventureRepository,
          AdventureRepository,
          AdventureRepository
        >
    with $Provider<AdventureRepository> {
  AdventureRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adventureRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adventureRepositoryHash();

  @$internal
  @override
  $ProviderElement<AdventureRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AdventureRepository create(Ref ref) {
    return adventureRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdventureRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdventureRepository>(value),
    );
  }
}

String _$adventureRepositoryHash() =>
    r'e0e30352d17d0d0444d432eddd5025cd7cfbd737';

@ProviderFor(adventures)
final adventuresProvider = AdventuresProvider._();

final class AdventuresProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdventureSummary>>,
          List<AdventureSummary>,
          Stream<List<AdventureSummary>>
        >
    with
        $FutureModifier<List<AdventureSummary>>,
        $StreamProvider<List<AdventureSummary>> {
  AdventuresProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adventuresProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adventuresHash();

  @$internal
  @override
  $StreamProviderElement<List<AdventureSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<AdventureSummary>> create(Ref ref) {
    return adventures(ref);
  }
}

String _$adventuresHash() => r'9c016ea553aeba75e44ffbd50b58120256d976ce';

@ProviderFor(adventureById)
final adventureByIdProvider = AdventureByIdFamily._();

final class AdventureByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<AdventureDocument?>,
          AdventureDocument?,
          Stream<AdventureDocument?>
        >
    with
        $FutureModifier<AdventureDocument?>,
        $StreamProvider<AdventureDocument?> {
  AdventureByIdProvider._({
    required AdventureByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'adventureByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adventureByIdHash();

  @override
  String toString() {
    return r'adventureByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<AdventureDocument?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<AdventureDocument?> create(Ref ref) {
    final argument = this.argument as String;
    return adventureById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdventureByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adventureByIdHash() => r'fcd85f39ac0148add1bc28968eca8fd1f6d381d8';

final class AdventureByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<AdventureDocument?>, String> {
  AdventureByIdFamily._()
    : super(
        retry: null,
        name: r'adventureByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AdventureByIdProvider call(String id) =>
      AdventureByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'adventureByIdProvider';
}

@ProviderFor(adventureByCampaign)
final adventureByCampaignProvider = AdventureByCampaignFamily._();

final class AdventureByCampaignProvider
    extends
        $FunctionalProvider<
          AsyncValue<AdventureDocument?>,
          AdventureDocument?,
          Stream<AdventureDocument?>
        >
    with
        $FutureModifier<AdventureDocument?>,
        $StreamProvider<AdventureDocument?> {
  AdventureByCampaignProvider._({
    required AdventureByCampaignFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'adventureByCampaignProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adventureByCampaignHash();

  @override
  String toString() {
    return r'adventureByCampaignProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<AdventureDocument?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<AdventureDocument?> create(Ref ref) {
    final argument = this.argument as String;
    return adventureByCampaign(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdventureByCampaignProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adventureByCampaignHash() =>
    r'3ce51314f585c1aac181253a8dcbbcb8906c3ae2';

final class AdventureByCampaignFamily extends $Family
    with $FunctionalFamilyOverride<Stream<AdventureDocument?>, String> {
  AdventureByCampaignFamily._()
    : super(
        retry: null,
        name: r'adventureByCampaignProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AdventureByCampaignProvider call(String campaignId) =>
      AdventureByCampaignProvider._(argument: campaignId, from: this);

  @override
  String toString() => r'adventureByCampaignProvider';
}

@ProviderFor(memoryRepository)
final memoryRepositoryProvider = MemoryRepositoryProvider._();

final class MemoryRepositoryProvider
    extends
        $FunctionalProvider<
          MemoryRepository,
          MemoryRepository,
          MemoryRepository
        >
    with $Provider<MemoryRepository> {
  MemoryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'memoryRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$memoryRepositoryHash();

  @$internal
  @override
  $ProviderElement<MemoryRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MemoryRepository create(Ref ref) {
    return memoryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MemoryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MemoryRepository>(value),
    );
  }
}

String _$memoryRepositoryHash() => r'8ecd1825ad376574964bafc2881e63759a58a433';

@ProviderFor(memoriesByScope)
final memoriesByScopeProvider = MemoriesByScopeFamily._();

final class MemoriesByScopeProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MemoryEntry>>,
          List<MemoryEntry>,
          Stream<List<MemoryEntry>>
        >
    with
        $FutureModifier<List<MemoryEntry>>,
        $StreamProvider<List<MemoryEntry>> {
  MemoriesByScopeProvider._({
    required MemoriesByScopeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'memoriesByScopeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$memoriesByScopeHash();

  @override
  String toString() {
    return r'memoriesByScopeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<MemoryEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<MemoryEntry>> create(Ref ref) {
    final argument = this.argument as String;
    return memoriesByScope(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MemoriesByScopeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$memoriesByScopeHash() => r'80294f81b89ae2aa77709ac2187e8554a90ad409';

final class MemoriesByScopeFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<MemoryEntry>>, String> {
  MemoriesByScopeFamily._()
    : super(
        retry: null,
        name: r'memoriesByScopeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MemoriesByScopeProvider call(String scopeId) =>
      MemoriesByScopeProvider._(argument: scopeId, from: this);

  @override
  String toString() => r'memoriesByScopeProvider';
}

@ProviderFor(AiConfigController)
final aiConfigControllerProvider = AiConfigControllerProvider._();

final class AiConfigControllerProvider
    extends $AsyncNotifierProvider<AiConfigController, AiConfigState> {
  AiConfigControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiConfigControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiConfigControllerHash();

  @$internal
  @override
  AiConfigController create() => AiConfigController();
}

String _$aiConfigControllerHash() =>
    r'3d06e4dd6ef16c2f1cf1f5f53305e7a1d355e719';

abstract class _$AiConfigController extends $AsyncNotifier<AiConfigState> {
  FutureOr<AiConfigState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AiConfigState>, AiConfigState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AiConfigState>, AiConfigState>,
              AsyncValue<AiConfigState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ThemeModeController)
final themeModeControllerProvider = ThemeModeControllerProvider._();

final class ThemeModeControllerProvider
    extends $AsyncNotifierProvider<ThemeModeController, ThemeMode> {
  ThemeModeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeModeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeModeControllerHash();

  @$internal
  @override
  ThemeModeController create() => ThemeModeController();
}

String _$themeModeControllerHash() =>
    r'0492a97da55d0988f2b073dc8bf928f955b984cc';

abstract class _$ThemeModeController extends $AsyncNotifier<ThemeMode> {
  FutureOr<ThemeMode> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ThemeMode>, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ThemeMode>, ThemeMode>,
              AsyncValue<ThemeMode>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(UnitSystemController)
final unitSystemControllerProvider = UnitSystemControllerProvider._();

final class UnitSystemControllerProvider
    extends $AsyncNotifierProvider<UnitSystemController, UnitSystem> {
  UnitSystemControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unitSystemControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unitSystemControllerHash();

  @$internal
  @override
  UnitSystemController create() => UnitSystemController();
}

String _$unitSystemControllerHash() =>
    r'c2f63eaa7abeadd67a6a19400545310a3a44f33a';

abstract class _$UnitSystemController extends $AsyncNotifier<UnitSystem> {
  FutureOr<UnitSystem> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<UnitSystem>, UnitSystem>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<UnitSystem>, UnitSystem>,
              AsyncValue<UnitSystem>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(OnboardingController)
final onboardingControllerProvider = OnboardingControllerProvider._();

final class OnboardingControllerProvider
    extends $AsyncNotifierProvider<OnboardingController, bool> {
  OnboardingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingControllerHash();

  @$internal
  @override
  OnboardingController create() => OnboardingController();
}

String _$onboardingControllerHash() =>
    r'd4f1e4408cc274db82b05a55c8116266cb69aa96';

abstract class _$OnboardingController extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(supabaseClient)
final supabaseClientProvider = SupabaseClientProvider._();

final class SupabaseClientProvider
    extends
        $FunctionalProvider<SupabaseClient?, SupabaseClient?, SupabaseClient?>
    with $Provider<SupabaseClient?> {
  SupabaseClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'supabaseClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$supabaseClientHash();

  @$internal
  @override
  $ProviderElement<SupabaseClient?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SupabaseClient? create(Ref ref) {
    return supabaseClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SupabaseClient? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SupabaseClient?>(value),
    );
  }
}

String _$supabaseClientHash() => r'94ed9e1a7b745ad84ec84fbb9ff0111facb29a2e';

@ProviderFor(cloudAuthService)
final cloudAuthServiceProvider = CloudAuthServiceProvider._();

final class CloudAuthServiceProvider
    extends
        $FunctionalProvider<
          CloudAuthService,
          CloudAuthService,
          CloudAuthService
        >
    with $Provider<CloudAuthService> {
  CloudAuthServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cloudAuthServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cloudAuthServiceHash();

  @$internal
  @override
  $ProviderElement<CloudAuthService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CloudAuthService create(Ref ref) {
    return cloudAuthService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CloudAuthService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CloudAuthService>(value),
    );
  }
}

String _$cloudAuthServiceHash() => r'cedc1851b2f5ff7f29731cfe1a8da57ff1db6a71';

@ProviderFor(cloudUser)
final cloudUserProvider = CloudUserProvider._();

final class CloudUserProvider
    extends
        $FunctionalProvider<
          AsyncValue<CloudUser?>,
          CloudUser?,
          Stream<CloudUser?>
        >
    with $FutureModifier<CloudUser?>, $StreamProvider<CloudUser?> {
  CloudUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cloudUserProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cloudUserHash();

  @$internal
  @override
  $StreamProviderElement<CloudUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<CloudUser?> create(Ref ref) {
    return cloudUser(ref);
  }
}

String _$cloudUserHash() => r'b3601d740320471c9942f89b544371d7fce263ba';

@ProviderFor(cloudSyncBackend)
final cloudSyncBackendProvider = CloudSyncBackendProvider._();

final class CloudSyncBackendProvider
    extends
        $FunctionalProvider<
          CloudSyncBackend?,
          CloudSyncBackend?,
          CloudSyncBackend?
        >
    with $Provider<CloudSyncBackend?> {
  CloudSyncBackendProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cloudSyncBackendProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cloudSyncBackendHash();

  @$internal
  @override
  $ProviderElement<CloudSyncBackend?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CloudSyncBackend? create(Ref ref) {
    return cloudSyncBackend(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CloudSyncBackend? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CloudSyncBackend?>(value),
    );
  }
}

String _$cloudSyncBackendHash() => r'a3074692b665a4cfa5006e9fe92bfddbc510bc98';

@ProviderFor(supabaseSyncService)
final supabaseSyncServiceProvider = SupabaseSyncServiceProvider._();

final class SupabaseSyncServiceProvider
    extends
        $FunctionalProvider<
          SupabaseSyncService?,
          SupabaseSyncService?,
          SupabaseSyncService?
        >
    with $Provider<SupabaseSyncService?> {
  SupabaseSyncServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'supabaseSyncServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$supabaseSyncServiceHash();

  @$internal
  @override
  $ProviderElement<SupabaseSyncService?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SupabaseSyncService? create(Ref ref) {
    return supabaseSyncService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SupabaseSyncService? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SupabaseSyncService?>(value),
    );
  }
}

String _$supabaseSyncServiceHash() =>
    r'337f0d5c49fe243a96457ad3975c7233bc22c950';

@ProviderFor(CloudSyncController)
final cloudSyncControllerProvider = CloudSyncControllerProvider._();

final class CloudSyncControllerProvider
    extends $AsyncNotifierProvider<CloudSyncController, CloudSyncState> {
  CloudSyncControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cloudSyncControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cloudSyncControllerHash();

  @$internal
  @override
  CloudSyncController create() => CloudSyncController();
}

String _$cloudSyncControllerHash() =>
    r'25b08da7f4a912228b66c1384271229e31eee566';

abstract class _$CloudSyncController extends $AsyncNotifier<CloudSyncState> {
  FutureOr<CloudSyncState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<CloudSyncState>, CloudSyncState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<CloudSyncState>, CloudSyncState>,
              AsyncValue<CloudSyncState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
