import 'package:content_model/src/enums.dart';
import 'package:meta/meta.dart';

/// Canonical SRD 5.1 Dragonborn draconic ancestry option (Races -> Dragonborn).
@immutable
class DraconicAncestry {
  const DraconicAncestry({
    required this.id,
    required this.dragonPtBr,
    required this.damageType,
    required this.breathShapePtBr,
    required this.saveAbility,
  });

  final String id;
  final String dragonPtBr;
  final DamageType damageType;
  final String breathShapePtBr;
  final Ability saveAbility;
}

/// All 10 SRD 5.1 draconic ancestries for Dragonborn characters.
const List<DraconicAncestry> srdDraconicAncestries = [
  DraconicAncestry(
    id: 'black',
    dragonPtBr: 'Negro',
    damageType: DamageType.acid,
    breathShapePtBr: 'Linha de 1,5 × 9 m',
    saveAbility: Ability.dex,
  ),
  DraconicAncestry(
    id: 'blue',
    dragonPtBr: 'Azul',
    damageType: DamageType.lightning,
    breathShapePtBr: 'Linha de 1,5 × 9 m',
    saveAbility: Ability.dex,
  ),
  DraconicAncestry(
    id: 'brass',
    dragonPtBr: 'Latão',
    damageType: DamageType.fire,
    breathShapePtBr: 'Linha de 1,5 × 9 m',
    saveAbility: Ability.dex,
  ),
  DraconicAncestry(
    id: 'bronze',
    dragonPtBr: 'Bronze',
    damageType: DamageType.lightning,
    breathShapePtBr: 'Linha de 1,5 × 9 m',
    saveAbility: Ability.dex,
  ),
  DraconicAncestry(
    id: 'copper',
    dragonPtBr: 'Cobre',
    damageType: DamageType.acid,
    breathShapePtBr: 'Linha de 1,5 × 9 m',
    saveAbility: Ability.dex,
  ),
  DraconicAncestry(
    id: 'gold',
    dragonPtBr: 'Ouro',
    damageType: DamageType.fire,
    breathShapePtBr: 'Cone de 4,5 m',
    saveAbility: Ability.dex,
  ),
  DraconicAncestry(
    id: 'green',
    dragonPtBr: 'Verde',
    damageType: DamageType.poison,
    breathShapePtBr: 'Cone de 4,5 m',
    saveAbility: Ability.con,
  ),
  DraconicAncestry(
    id: 'red',
    dragonPtBr: 'Vermelho',
    damageType: DamageType.fire,
    breathShapePtBr: 'Cone de 4,5 m',
    saveAbility: Ability.dex,
  ),
  DraconicAncestry(
    id: 'silver',
    dragonPtBr: 'Prata',
    damageType: DamageType.cold,
    breathShapePtBr: 'Cone de 4,5 m',
    saveAbility: Ability.con,
  ),
  DraconicAncestry(
    id: 'white',
    dragonPtBr: 'Branco',
    damageType: DamageType.cold,
    breathShapePtBr: 'Cone de 4,5 m',
    saveAbility: Ability.con,
  ),
];

/// Resolves an SRD 5.1 [DraconicAncestry] by [id] (`black`, `red`, etc.).
DraconicAncestry? draconicAncestryById(String? id) {
  if (id == null || id.isEmpty) return null;
  final normalized = id.toLowerCase().trim();
  for (final ancestry in srdDraconicAncestries) {
    if (ancestry.id == normalized) return ancestry;
  }
  return null;
}
