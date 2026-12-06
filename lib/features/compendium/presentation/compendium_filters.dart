import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';

const Map<String, String> srdClassLabelsPtBr = {
  'srd-5.1:class:barbarian': 'Bárbaro',
  'srd-5.1:class:bard': 'Bardo',
  'srd-5.1:class:warlock': 'Bruxo',
  'srd-5.1:class:cleric': 'Clérigo',
  'srd-5.1:class:druid': 'Druida',
  'srd-5.1:class:sorcerer': 'Feiticeiro',
  'srd-5.1:class:fighter': 'Guerreiro',
  'srd-5.1:class:rogue': 'Ladino',
  'srd-5.1:class:wizard': 'Mago',
  'srd-5.1:class:monk': 'Monge',
  'srd-5.1:class:paladin': 'Paladino',
  'srd-5.1:class:ranger': 'Patrulheiro',
};

String formatSpellLevelPtBr(int level, AppLocalizations l10n) {
  return level == 0 ? l10n.spellCantrip : l10n.spellCircleLabel(level);
}

String formatSpellRangePtBr(SpellRange range, UnitSystem units) {
  if (range.type == SpellRangeType.ranged && range.distanceFt != null) {
    return formatDistanceFt(range.distanceFt!, units);
  }
  return range.type.ptBr;
}

class SpellFilterState {
  const SpellFilterState({
    this.query = '',
    this.level,
    this.school,
    this.classId,
    this.sourceId,
    this.ritualOnly = false,
    this.concentrationOnly = false,
    this.customOnly = false,
    this.favoritesOnly = false,
  });

  final String query;
  final int? level;
  final SpellSchool? school;
  final String? classId;
  final String? sourceId;
  final bool ritualOnly;
  final bool concentrationOnly;
  final bool customOnly;
  final bool favoritesOnly;

  bool get hasActiveFilters =>
      level != null ||
      school != null ||
      classId != null ||
      sourceId != null ||
      ritualOnly ||
      concentrationOnly ||
      customOnly ||
      favoritesOnly;

  SpellFilterState copyWith({
    String? query,
    int? Function()? level,
    SpellSchool? Function()? school,
    String? Function()? classId,
    String? Function()? sourceId,
    bool? ritualOnly,
    bool? concentrationOnly,
    bool? customOnly,
    bool? favoritesOnly,
  }) {
    return SpellFilterState(
      query: query ?? this.query,
      level: level != null ? level() : this.level,
      school: school != null ? school() : this.school,
      classId: classId != null ? classId() : this.classId,
      sourceId: sourceId != null ? sourceId() : this.sourceId,
      ritualOnly: ritualOnly ?? this.ritualOnly,
      concentrationOnly: concentrationOnly ?? this.concentrationOnly,
      customOnly: customOnly ?? this.customOnly,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    );
  }

  List<SpellEntry> apply(List<SpellEntry> spells, Set<String> favorites) {
    final normQuery = normalizeForSearch(query);
    return spells.where((spell) {
      if (favoritesOnly && !favorites.contains(spell.id)) return false;
      if (customOnly && !spell.isCustom) return false;
      if (ritualOnly && !spell.ritual) return false;
      if (concentrationOnly && !spell.duration.concentration) return false;
      if (level != null && spell.level != level) return false;
      if (school != null && spell.school != school) return false;
      if (classId != null && !spell.classes.contains(classId)) return false;
      if (sourceId != null && spell.source != sourceId) return false;
      if (normQuery.isNotEmpty) {
        final searchable = normalizeForSearch(
          '${spell.name.ptBr ?? ''} ${spell.name.en ?? ''}',
        );
        if (!searchable.contains(normQuery)) return false;
      }
      return true;
    }).toList();
  }
}

class ItemFilterState {
  const ItemFilterState({
    this.query = '',
    this.category,
    this.rarity,
    this.sourceId,
    this.attunementOnly = false,
    this.customOnly = false,
    this.favoritesOnly = false,
  });

  final String query;
  final ItemCategory? category;
  final ItemRarity? rarity;
  final String? sourceId;
  final bool attunementOnly;
  final bool customOnly;
  final bool favoritesOnly;

  bool get hasActiveFilters =>
      category != null ||
      rarity != null ||
      sourceId != null ||
      attunementOnly ||
      customOnly ||
      favoritesOnly;

  ItemFilterState copyWith({
    String? query,
    ItemCategory? Function()? category,
    ItemRarity? Function()? rarity,
    String? Function()? sourceId,
    bool? attunementOnly,
    bool? customOnly,
    bool? favoritesOnly,
  }) {
    return ItemFilterState(
      query: query ?? this.query,
      category: category != null ? category() : this.category,
      rarity: rarity != null ? rarity() : this.rarity,
      sourceId: sourceId != null ? sourceId() : this.sourceId,
      attunementOnly: attunementOnly ?? this.attunementOnly,
      customOnly: customOnly ?? this.customOnly,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    );
  }

  List<ItemEntry> apply(List<ItemEntry> items, Set<String> favorites) {
    final normQuery = normalizeForSearch(query);
    return items.where((item) {
      if (favoritesOnly && !favorites.contains(item.id)) return false;
      if (customOnly && !item.isCustom) return false;
      if (attunementOnly && !item.requiresAttunement) return false;
      if (category != null && item.category != category) return false;
      if (rarity != null && item.rarity != rarity) return false;
      if (sourceId != null && item.source != sourceId) return false;
      if (normQuery.isNotEmpty) {
        final searchable = normalizeForSearch(
          '${item.name.ptBr ?? ''} ${item.name.en ?? ''}',
        );
        if (!searchable.contains(normQuery)) return false;
      }
      return true;
    }).toList();
  }
}
