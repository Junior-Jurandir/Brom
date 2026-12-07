import 'package:brom_ai/src/llm_provider.dart';
import 'package:content_model/content_model.dart';

/// Narrative tone chosen during Session Zero (`RF-BRM-002`).
enum AdventureTone {
  heroic(
    'Heroico',
    'Aventura clássica de fantasia heroica, com coragem, maravilha e feitos memoráveis.',
  ),
  dark(
    'Sombrio',
    'Atmosfera tensa, perigo constante e mistérios inquietantes à meia-luz.',
  ),
  comedic(
    'Cômico',
    'Humor de taverna, imprevistos divertidos e situações leves sem perder o jogo.',
  ),
  investigative(
    'Investigativo',
    'Foco em pistas, intrigas, interrogar suspeitos e desvendar segredos.',
  );

  const AdventureTone(this.ptBr, this.promptDescription);

  final String ptBr;
  final String promptDescription;
}

/// Target one-shot length (`RF-BRM-002`).
enum AdventureDuration {
  short('Curta (~30 min)', 3),
  medium('Média (~1 h)', 4),
  long('Longa (~2 h)', 5);

  const AdventureDuration(this.ptBr, this.targetSceneCount);

  final String ptBr;
  final int targetSceneCount;
}

enum AdventureStatus { active, completed }

enum AdventureEventKind {
  roll,
  npcRoll,
  damage,
  healing,
  spellSlot,
  resource,
  itemGiven,
  itemRemoved,
  currency,
  condition,
  rest,
  xp,
  combat,
  scene,
  xCard,
  warning,
}

/// Player configuration collected before starting a one-shot (`RF-BRM-002`, `RF-BRM-012`, `RF-BRM-014`).
class SessionZeroConfig {
  const SessionZeroConfig({
    this.tone = AdventureTone.heroic,
    this.duration = AdventureDuration.short,
    this.customTheme = '',
    this.lines = const [],
    this.veils = const [],
    this.showDc = true,
    this.includeCompanion = false,
  });

  final AdventureTone tone;
  final AdventureDuration duration;
  final String customTheme;
  final List<String> lines;
  final List<String> veils;
  final bool showDc;
  final bool includeCompanion;

  SessionZeroConfig copyWith({
    AdventureTone? tone,
    AdventureDuration? duration,
    String? customTheme,
    List<String>? lines,
    List<String>? veils,
    bool? showDc,
    bool? includeCompanion,
  }) {
    return SessionZeroConfig(
      tone: tone ?? this.tone,
      duration: duration ?? this.duration,
      customTheme: customTheme ?? this.customTheme,
      lines: lines ?? this.lines,
      veils: veils ?? this.veils,
      showDc: showDc ?? this.showDc,
      includeCompanion: includeCompanion ?? this.includeCompanion,
    );
  }

  Map<String, dynamic> toJson() => {
    'tone': tone.name,
    'duration': duration.name,
    'customTheme': customTheme,
    'lines': lines,
    'veils': veils,
    'showDc': showDc,
    'includeCompanion': includeCompanion,
  };

  factory SessionZeroConfig.fromJson(Map<String, dynamic> json) {
    final toneName = json['tone'] as String?;
    final durName = json['duration'] as String?;
    return SessionZeroConfig(
      tone: AdventureTone.values.firstWhere(
        (t) => t.name == toneName,
        orElse: () => AdventureTone.heroic,
      ),
      duration: AdventureDuration.values.firstWhere(
        (d) => d.name == durName,
        orElse: () => AdventureDuration.short,
      ),
      customTheme: (json['customTheme'] as String?) ?? '',
      lines: _stringList(json['lines']),
      veils: _stringList(json['veils']),
      showDc: (json['showDc'] as bool?) ?? true,
      includeCompanion: (json['includeCompanion'] as bool?) ?? false,
    );
  }
}

/// Optional NPC companion generated for solo low-level play (`RF-BRM-012`).
class AdventureCompanion {
  const AdventureCompanion({
    required this.name,
    required this.role,
    required this.ac,
    required this.hpMax,
    required this.hpCurrent,
    required this.attackBonus,
    required this.damageDice,
    this.notes = '',
  });

  final String name;
  final String role;
  final int ac;
  final int hpMax;
  final int hpCurrent;
  final int attackBonus;
  final String damageDice;
  final String notes;

  AdventureCompanion copyWith({
    String? name,
    String? role,
    int? ac,
    int? hpMax,
    int? hpCurrent,
    int? attackBonus,
    String? damageDice,
    String? notes,
  }) {
    return AdventureCompanion(
      name: name ?? this.name,
      role: role ?? this.role,
      ac: ac ?? this.ac,
      hpMax: hpMax ?? this.hpMax,
      hpCurrent: hpCurrent ?? this.hpCurrent,
      attackBonus: attackBonus ?? this.attackBonus,
      damageDice: damageDice ?? this.damageDice,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'role': role,
    'ac': ac,
    'hpMax': hpMax,
    'hpCurrent': hpCurrent,
    'attackBonus': attackBonus,
    'damageDice': damageDice,
    'notes': notes,
  };

  factory AdventureCompanion.fromJson(Map<String, dynamic> json) {
    return AdventureCompanion(
      name: (json['name'] as String?) ?? 'Toren',
      role: (json['role'] as String?) ?? 'Escudeiro',
      ac: (json['ac'] as num?)?.toInt() ?? 15,
      hpMax: (json['hpMax'] as num?)?.toInt() ?? 12,
      hpCurrent: (json['hpCurrent'] as num?)?.toInt() ?? 12,
      attackBonus: (json['attackBonus'] as num?)?.toInt() ?? 4,
      damageDice: (json['damageDice'] as String?) ?? '1d8+2',
      notes: (json['notes'] as String?) ?? '',
    );
  }
}

/// NPC described in the hidden adventure blueprint (`RF-BRM-003`).
class BlueprintNpc {
  const BlueprintNpc({
    required this.name,
    required this.role,
    required this.motivation,
    this.secret = '',
  });

  final String name;
  final String role;
  final String motivation;
  final String secret;

  Map<String, dynamic> toJson() => {
    'name': name,
    'role': role,
    'motivation': motivation,
    'secret': secret,
  };

  factory BlueprintNpc.fromJson(Map<String, dynamic> json) {
    return BlueprintNpc(
      name: (json['name'] as String?) ?? 'Desconhecido',
      role: (json['role'] as String?) ?? 'PNJ',
      motivation: (json['motivation'] as String?) ?? '',
      secret: (json['secret'] as String?) ?? '',
    );
  }
}

/// Single planned scene inside the hidden blueprint (`RF-BRM-003`).
class BlueprintScene {
  const BlueprintScene({
    required this.id,
    required this.title,
    required this.kind,
    required this.summary,
    this.clues = const [],
    this.encounterMonsters = const [],
    this.rewards = const [],
  });

  final String id;
  final String title;
  final String kind; // social | exploration | combat | climax
  final String summary;
  final List<String> clues;
  final List<String> encounterMonsters;
  final List<String> rewards;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'kind': kind,
    'summary': summary,
    'clues': clues,
    'encounterMonsters': encounterMonsters,
    'rewards': rewards,
  };

  factory BlueprintScene.fromJson(Map<String, dynamic> json) {
    return BlueprintScene(
      id: (json['id'] as String?) ?? 'scene_1',
      title: (json['title'] as String?) ?? 'Cena',
      kind: (json['kind'] as String?) ?? 'exploration',
      summary: (json['summary'] as String?) ?? '',
      clues: _stringList(json['clues']),
      encounterMonsters: _stringList(json['encounterMonsters']),
      rewards: _stringList(json['rewards']),
    );
  }
}

/// Hidden adventure script generated before scene 1 (`RF-BRM-003`).
class AdventureBlueprint {
  const AdventureBlueprint({
    required this.title,
    required this.premise,
    required this.openingHook,
    required this.scenes,
    this.npcs = const [],
    this.finalRewardSummary = '',
  });

  final String title;
  final String premise;
  final String openingHook;
  final List<BlueprintScene> scenes;
  final List<BlueprintNpc> npcs;
  final String finalRewardSummary;

  Map<String, dynamic> toJson() => {
    'title': title,
    'premise': premise,
    'openingHook': openingHook,
    'scenes': scenes.map((s) => s.toJson()).toList(),
    'npcs': npcs.map((n) => n.toJson()).toList(),
    'finalRewardSummary': finalRewardSummary,
  };

  factory AdventureBlueprint.fromJson(Map<String, dynamic> json) {
    final rawScenes = json['scenes'];
    final scenes = <BlueprintScene>[];
    if (rawScenes is List<Object?>) {
      for (final item in rawScenes) {
        if (item is Map<String, Object?>) {
          scenes.add(BlueprintScene.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    final rawNpcs = json['npcs'];
    final npcs = <BlueprintNpc>[];
    if (rawNpcs is List<Object?>) {
      for (final item in rawNpcs) {
        if (item is Map<String, Object?>) {
          npcs.add(BlueprintNpc.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return AdventureBlueprint(
      title: (json['title'] as String?) ?? 'Aventura com Brom',
      premise: (json['premise'] as String?) ?? '',
      openingHook: (json['openingHook'] as String?) ?? '',
      scenes: scenes,
      npcs: npcs,
      finalRewardSummary: (json['finalRewardSummary'] as String?) ?? '',
    );
  }
}

/// Combatant tracked in theater-of-the-mind combat (`RF-BRM-007`).
class CombatantState {
  const CombatantState({
    required this.id,
    required this.name,
    required this.isPlayer,
    this.isCompanion = false,
    this.monsterRef,
    required this.initiative,
    required this.ac,
    required this.hpMax,
    required this.hpCurrent,
    this.conditions = const [],
    this.attackSummary = '',
  });

  final String id;
  final String name;
  final bool isPlayer;
  final bool isCompanion;
  final String? monsterRef;
  final int initiative;
  final int ac;
  final int hpMax;
  final int hpCurrent;
  final List<String> conditions;
  final String attackSummary;

  bool get isDefeated => !isPlayer && hpCurrent <= 0;

  CombatantState copyWith({
    String? name,
    int? initiative,
    int? ac,
    int? hpMax,
    int? hpCurrent,
    List<String>? conditions,
    String? attackSummary,
  }) {
    return CombatantState(
      id: id,
      name: name ?? this.name,
      isPlayer: isPlayer,
      isCompanion: isCompanion,
      monsterRef: monsterRef,
      initiative: initiative ?? this.initiative,
      ac: ac ?? this.ac,
      hpMax: hpMax ?? this.hpMax,
      hpCurrent: hpCurrent ?? this.hpCurrent,
      conditions: conditions ?? this.conditions,
      attackSummary: attackSummary ?? this.attackSummary,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'isPlayer': isPlayer,
    'isCompanion': isCompanion,
    'monsterRef': monsterRef,
    'initiative': initiative,
    'ac': ac,
    'hpMax': hpMax,
    'hpCurrent': hpCurrent,
    'conditions': conditions,
    'attackSummary': attackSummary,
  };

  factory CombatantState.fromJson(Map<String, dynamic> json) {
    return CombatantState(
      id: (json['id'] as String?) ?? 'combatant',
      name: (json['name'] as String?) ?? 'Combatente',
      isPlayer: (json['isPlayer'] as bool?) ?? false,
      isCompanion: (json['isCompanion'] as bool?) ?? false,
      monsterRef: json['monsterRef'] as String?,
      initiative: (json['initiative'] as num?)?.toInt() ?? 10,
      ac: (json['ac'] as num?)?.toInt() ?? 12,
      hpMax: (json['hpMax'] as num?)?.toInt() ?? 10,
      hpCurrent: (json['hpCurrent'] as num?)?.toInt() ?? 10,
      conditions: _stringList(json['conditions']),
      attackSummary: (json['attackSummary'] as String?) ?? '',
    );
  }
}

/// Active combat encounter state (`RF-BRM-007`).
class CombatState {
  const CombatState({
    required this.round,
    required this.turnIndex,
    required this.combatants,
    this.active = true,
  });

  final int round;
  final int turnIndex;
  final List<CombatantState> combatants;
  final bool active;

  CombatantState? get currentCombatant =>
      combatants.isEmpty || turnIndex < 0 || turnIndex >= combatants.length
      ? null
      : combatants[turnIndex];

  bool get allEnemiesDefeated => combatants
      .where((c) => !c.isPlayer && !c.isCompanion)
      .every((c) => c.hpCurrent <= 0);

  CombatState copyWith({
    int? round,
    int? turnIndex,
    List<CombatantState>? combatants,
    bool? active,
  }) {
    return CombatState(
      round: round ?? this.round,
      turnIndex: turnIndex ?? this.turnIndex,
      combatants: combatants ?? this.combatants,
      active: active ?? this.active,
    );
  }

  Map<String, dynamic> toJson() => {
    'round': round,
    'turnIndex': turnIndex,
    'combatants': combatants.map((c) => c.toJson()).toList(),
    'active': active,
  };

  factory CombatState.fromJson(Map<String, dynamic> json) {
    final rawList = json['combatants'];
    final list = <CombatantState>[];
    if (rawList is List<Object?>) {
      for (final item in rawList) {
        if (item is Map<String, Object?>) {
          list.add(CombatantState.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return CombatState(
      round: (json['round'] as num?)?.toInt() ?? 1,
      turnIndex: (json['turnIndex'] as num?)?.toInt() ?? 0,
      combatants: list,
      active: (json['active'] as bool?) ?? true,
    );
  }
}

/// Pending player roll requested by Brom (`RF-BRM-005`).
class PendingRollRequest {
  const PendingRollRequest({
    required this.id,
    required this.toolCallId,
    required this.isSavingThrow,
    required this.ability,
    this.skill,
    required this.dc,
    required this.reason,
    this.advantage = false,
    this.disadvantage = false,
    this.onFailSummary,
  });

  final String id;
  final String toolCallId;
  final bool isSavingThrow;
  final Ability ability;
  final Skill? skill;
  final int dc;
  final String reason;
  final bool advantage;
  final bool disadvantage;
  final String? onFailSummary;

  Map<String, dynamic> toJson() => {
    'id': id,
    'toolCallId': toolCallId,
    'isSavingThrow': isSavingThrow,
    'ability': ability.code,
    'skill': skill?.name,
    'dc': dc,
    'reason': reason,
    'advantage': advantage,
    'disadvantage': disadvantage,
    'onFailSummary': onFailSummary,
  };

  factory PendingRollRequest.fromJson(Map<String, dynamic> json) {
    final abCode = (json['ability'] as String?) ?? 'str';
    final skName = json['skill'] as String?;
    return PendingRollRequest(
      id: (json['id'] as String?) ?? 'roll_1',
      toolCallId: (json['toolCallId'] as String?) ?? 'call_1',
      isSavingThrow: (json['isSavingThrow'] as bool?) ?? false,
      ability: Ability.values.firstWhere(
        (a) => a.code == abCode || a.name == abCode,
        orElse: () => Ability.dex,
      ),
      skill: skName == null
          ? null
          : Skill.values.where((s) => s.name == skName).firstOrNull,
      dc: (json['dc'] as num?)?.toInt() ?? 12,
      reason: (json['reason'] as String?) ?? 'Teste',
      advantage: (json['advantage'] as bool?) ?? false,
      disadvantage: (json['disadvantage'] as bool?) ?? false,
      onFailSummary: json['onFailSummary'] as String?,
    );
  }
}

/// Verified outcome of a player's roll (`RF-BRM-005`).
class PlayerRollOutcome {
  const PlayerRollOutcome({
    required this.requestId,
    required this.naturalRoll,
    required this.allRolls,
    required this.modifier,
    required this.total,
    required this.isPhysicalDie,
    required this.succeeded,
    required this.isNatural20,
    required this.isNatural1,
  });

  final String requestId;
  final int naturalRoll;
  final List<int> allRolls;
  final int modifier;
  final int total;
  final bool isPhysicalDie;
  final bool succeeded;
  final bool isNatural20;
  final bool isNatural1;
}

/// Deterministic event card rendered in the table feed (`RF-BRM-006`, `RF-BRM-008`).
class AdventureEventCard {
  const AdventureEventCard({
    required this.id,
    required this.kind,
    required this.title,
    required this.detail,
    this.undoable = false,
    this.undone = false,
    this.characterSnapshotBeforeJson,
  });

  final String id;
  final AdventureEventKind kind;
  final String title;
  final String detail;
  final bool undoable;
  final bool undone;
  final Map<String, dynamic>? characterSnapshotBeforeJson;

  AdventureEventCard copyWith({bool? undone}) {
    return AdventureEventCard(
      id: id,
      kind: kind,
      title: title,
      detail: detail,
      undoable: undoable,
      undone: undone ?? this.undone,
      characterSnapshotBeforeJson: characterSnapshotBeforeJson,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'title': title,
    'detail': detail,
    'undoable': undoable,
    'undone': undone,
    'characterSnapshotBeforeJson': characterSnapshotBeforeJson,
  };

  factory AdventureEventCard.fromJson(Map<String, dynamic> json) {
    final kindName = json['kind'] as String?;
    final rawSnap = json['characterSnapshotBeforeJson'];
    return AdventureEventCard(
      id: (json['id'] as String?) ?? 'ev',
      kind: AdventureEventKind.values.firstWhere(
        (k) => k.name == kindName,
        orElse: () => AdventureEventKind.scene,
      ),
      title: (json['title'] as String?) ?? '',
      detail: (json['detail'] as String?) ?? '',
      undoable: (json['undoable'] as bool?) ?? false,
      undone: (json['undone'] as bool?) ?? false,
      characterSnapshotBeforeJson: rawSnap is Map<String, Object?>
          ? Map<String, dynamic>.from(rawSnap)
          : null,
    );
  }
}

/// Mutable state of the hidden world & current scene (`02-modelo-de-dados.md` §6).
class AdventureWorldState {
  const AdventureWorldState({
    required this.currentSceneId,
    this.visitedSceneIds = const [],
    this.activeObjectives = const [],
    this.companion,
    this.combat,
    this.pendingRoll,
    this.xCardTopics = const [],
    this.memories = const [],
  });

  final String currentSceneId;
  final List<String> visitedSceneIds;
  final List<String> activeObjectives;
  final AdventureCompanion? companion;
  final CombatState? combat;
  final PendingRollRequest? pendingRoll;
  final List<String> xCardTopics;
  final List<Map<String, dynamic>> memories;

  AdventureWorldState copyWith({
    String? currentSceneId,
    List<String>? visitedSceneIds,
    List<String>? activeObjectives,
    AdventureCompanion? companion,
    bool clearCompanion = false,
    CombatState? combat,
    bool clearCombat = false,
    PendingRollRequest? pendingRoll,
    bool clearPendingRoll = false,
    List<String>? xCardTopics,
    List<Map<String, dynamic>>? memories,
  }) {
    return AdventureWorldState(
      currentSceneId: currentSceneId ?? this.currentSceneId,
      visitedSceneIds: visitedSceneIds ?? this.visitedSceneIds,
      activeObjectives: activeObjectives ?? this.activeObjectives,
      companion: clearCompanion ? null : (companion ?? this.companion),
      combat: clearCombat ? null : (combat ?? this.combat),
      pendingRoll: clearPendingRoll ? null : (pendingRoll ?? this.pendingRoll),
      xCardTopics: xCardTopics ?? this.xCardTopics,
      memories: memories ?? this.memories,
    );
  }

  Map<String, dynamic> toJson() => {
    'currentSceneId': currentSceneId,
    'visitedSceneIds': visitedSceneIds,
    'activeObjectives': activeObjectives,
    'companion': companion?.toJson(),
    'combat': combat?.toJson(),
    'pendingRoll': pendingRoll?.toJson(),
    'xCardTopics': xCardTopics,
    'memories': memories,
  };

  factory AdventureWorldState.fromJson(Map<String, dynamic> json) {
    final compRaw = json['companion'];
    final combRaw = json['combat'];
    final rollRaw = json['pendingRoll'];
    final memRaw = json['memories'];
    return AdventureWorldState(
      currentSceneId: (json['currentSceneId'] as String?) ?? 'scene_1',
      visitedSceneIds: _stringList(json['visitedSceneIds']),
      activeObjectives: _stringList(json['activeObjectives']),
      companion: compRaw is Map<String, Object?>
          ? AdventureCompanion.fromJson(Map<String, dynamic>.from(compRaw))
          : null,
      combat: combRaw is Map<String, Object?>
          ? CombatState.fromJson(Map<String, dynamic>.from(combRaw))
          : null,
      pendingRoll: rollRaw is Map<String, Object?>
          ? PendingRollRequest.fromJson(Map<String, dynamic>.from(rollRaw))
          : null,
      xCardTopics: _stringList(json['xCardTopics']),
      memories: [
        if (memRaw is List<Object?>)
          for (final m in memRaw)
            if (m is Map<String, Object?>) Map<String, dynamic>.from(m),
      ],
    );
  }
}

/// Single persisted turn inside a Brom adventure (`RF-BRM-010`).
class AdventureTurn {
  const AdventureTurn({
    required this.id,
    required this.index,
    required this.role,
    required this.content,
    this.events = const [],
    this.suggestions = const [],
    required this.createdAt,
  });

  final String id;
  final int index;
  final String role; // player | brom | system
  final String content;
  final List<AdventureEventCard> events;
  final List<String> suggestions;
  final DateTime createdAt;

  AdventureTurn copyWith({
    String? content,
    List<AdventureEventCard>? events,
    List<String>? suggestions,
  }) {
    return AdventureTurn(
      id: id,
      index: index,
      role: role,
      content: content ?? this.content,
      events: events ?? this.events,
      suggestions: suggestions ?? this.suggestions,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'index': index,
    'role': role,
    'content': content,
    'events': events.map((e) => e.toJson()).toList(),
    'suggestions': suggestions,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AdventureTurn.fromJson(Map<String, dynamic> json) {
    final evRaw = json['events'];
    return AdventureTurn(
      id: (json['id'] as String?) ?? 'turn_0',
      index: (json['index'] as num?)?.toInt() ?? 0,
      role: (json['role'] as String?) ?? 'brom',
      content: (json['content'] as String?) ?? '',
      events: [
        if (evRaw is List<Object?>)
          for (final e in evRaw)
            if (e is Map<String, Object?>)
              AdventureEventCard.fromJson(Map<String, dynamic>.from(e)),
      ],
      suggestions: _stringList(json['suggestions']),
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

/// Complete persisted Brom one-shot (or M7 campaign) adventure document.
class AdventureDocument {
  const AdventureDocument({
    required this.id,
    this.schemaVersion = 1,
    this.mode = 'oneShot',
    this.sessionNumber = 1,
    this.sessionActive = true,
    required this.title,
    required this.characterId,
    this.campaignId,
    this.status = AdventureStatus.active,
    required this.sessionZero,
    required this.blueprint,
    required this.worldState,
    this.rollingSummary = '',
    this.closingSummary = '',
    this.turns = const [],
    required this.providerId,
    required this.modelId,
    this.totalInputTokens = 0,
    this.totalOutputTokens = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final int schemaVersion;
  final String mode;
  final int sessionNumber;
  final bool sessionActive;
  final String title;
  final String characterId;
  final String? campaignId;
  final AdventureStatus status;
  final SessionZeroConfig sessionZero;
  final AdventureBlueprint blueprint;
  final AdventureWorldState worldState;
  final String rollingSummary;
  final String closingSummary;
  final List<AdventureTurn> turns;
  final LlmProviderId providerId;
  final String modelId;
  final int totalInputTokens;
  final int totalOutputTokens;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isCampaign => mode == 'campaign';
  int get totalTokens => totalInputTokens + totalOutputTokens;

  AdventureDocument copyWith({
    String? title,
    int? sessionNumber,
    bool? sessionActive,
    AdventureStatus? status,
    SessionZeroConfig? sessionZero,
    AdventureBlueprint? blueprint,
    AdventureWorldState? worldState,
    String? rollingSummary,
    String? closingSummary,
    List<AdventureTurn>? turns,
    LlmProviderId? providerId,
    String? modelId,
    int? totalInputTokens,
    int? totalOutputTokens,
    DateTime? updatedAt,
  }) {
    return AdventureDocument(
      id: id,
      schemaVersion: schemaVersion,
      mode: mode,
      sessionNumber: sessionNumber ?? this.sessionNumber,
      sessionActive: sessionActive ?? this.sessionActive,
      title: title ?? this.title,
      characterId: characterId,
      campaignId: campaignId,
      status: status ?? this.status,
      sessionZero: sessionZero ?? this.sessionZero,
      blueprint: blueprint ?? this.blueprint,
      worldState: worldState ?? this.worldState,
      rollingSummary: rollingSummary ?? this.rollingSummary,
      closingSummary: closingSummary ?? this.closingSummary,
      turns: turns ?? this.turns,
      providerId: providerId ?? this.providerId,
      modelId: modelId ?? this.modelId,
      totalInputTokens: totalInputTokens ?? this.totalInputTokens,
      totalOutputTokens: totalOutputTokens ?? this.totalOutputTokens,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'schemaVersion': schemaVersion,
    'mode': mode,
    'sessionNumber': sessionNumber,
    'sessionActive': sessionActive,
    'title': title,
    'characterId': characterId,
    'campaignId': campaignId,
    'status': status.name,
    'sessionZero': sessionZero.toJson(),
    'blueprint': blueprint.toJson(),
    'worldState': worldState.toJson(),
    'rollingSummary': rollingSummary,
    'closingSummary': closingSummary,
    'turns': turns.map((t) => t.toJson()).toList(),
    'providerId': providerId.name,
    'modelId': modelId,
    'totalInputTokens': totalInputTokens,
    'totalOutputTokens': totalOutputTokens,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory AdventureDocument.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String?;
    final providerName = json['providerId'] as String?;
    final szRaw = json['sessionZero'];
    final bpRaw = json['blueprint'];
    final wsRaw = json['worldState'];
    final turnsRaw = json['turns'];
    final now = DateTime.now();

    return AdventureDocument(
      id: (json['id'] as String?) ?? 'adv_1',
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
      mode: (json['mode'] as String?) ?? 'oneShot',
      sessionNumber: (json['sessionNumber'] as num?)?.toInt() ?? 1,
      sessionActive: (json['sessionActive'] as bool?) ?? true,
      title: (json['title'] as String?) ?? 'Aventura com Brom',
      characterId: (json['characterId'] as String?) ?? '',
      campaignId: json['campaignId'] as String?,
      status: AdventureStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => AdventureStatus.active,
      ),
      sessionZero: szRaw is Map<String, Object?>
          ? SessionZeroConfig.fromJson(Map<String, dynamic>.from(szRaw))
          : const SessionZeroConfig(),
      blueprint: bpRaw is Map<String, Object?>
          ? AdventureBlueprint.fromJson(Map<String, dynamic>.from(bpRaw))
          : const AdventureBlueprint(
              title: 'Aventura com Brom',
              premise: '',
              openingHook: '',
              scenes: [],
            ),
      worldState: wsRaw is Map<String, Object?>
          ? AdventureWorldState.fromJson(Map<String, dynamic>.from(wsRaw))
          : const AdventureWorldState(currentSceneId: 'scene_1'),
      rollingSummary: (json['rollingSummary'] as String?) ?? '',
      closingSummary: (json['closingSummary'] as String?) ?? '',
      turns: [
        if (turnsRaw is List<Object?>)
          for (final t in turnsRaw)
            if (t is Map<String, Object?>)
              AdventureTurn.fromJson(Map<String, dynamic>.from(t)),
      ],
      providerId: LlmProviderId.values.firstWhere(
        (p) => p.name == providerName,
        orElse: () => LlmProviderId.groq,
      ),
      modelId: (json['modelId'] as String?) ?? '',
      totalInputTokens: (json['totalInputTokens'] as num?)?.toInt() ?? 0,
      totalOutputTokens: (json['totalOutputTokens'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ?? now,
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ?? now,
    );
  }
}

List<String> _stringList(Object? raw) {
  if (raw is! List<Object?>) return const [];
  return [
    for (final e in raw)
      if (e is String && e.trim().isNotEmpty) e.trim(),
  ];
}
