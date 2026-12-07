import 'dart:math';

import 'package:brom_ai/src/adventure_models.dart';
import 'package:content_model/content_model.dart';
import 'package:dnd_rules/dnd_rules.dart';

/// Compact offline SRD 5.1 (CC-BY-4.0) monster stat reference for one-shot encounters.
class SrdMonsterEntry {
  const SrdMonsterEntry({
    required this.id,
    required this.namePt,
    required this.nameEn,
    required this.cr,
    required this.crLabel,
    required this.xp,
    required this.ac,
    required this.hp,
    required this.dexMod,
    required this.attackBonus,
    required this.attackSummary,
    required this.typePt,
  });

  final String id;
  final String namePt;
  final String nameEn;
  final double cr;
  final String crLabel;
  final int xp;
  final int ac;
  final int hp;
  final int dexMod;
  final int attackBonus;
  final String attackSummary;
  final String typePt;
}

/// Curated monsters strictly derived from D&D 5e SRD 5.1 (CC-BY-4.0).
const List<SrdMonsterEntry> srd51Monsters = [
  SrdMonsterEntry(
    id: 'srd-5.1:monster:giant-rat',
    namePt: 'Rato Gigante',
    nameEn: 'Giant Rat',
    cr: 0.125,
    crLabel: '1/8',
    xp: 25,
    ac: 12,
    hp: 7,
    dexMod: 2,
    attackBonus: 4,
    attackSummary: 'Mordida +4 (1d4+2 perfurante)',
    typePt: 'Besta',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:kobold',
    namePt: 'Kobold',
    nameEn: 'Kobold',
    cr: 0.125,
    crLabel: '1/8',
    xp: 25,
    ac: 12,
    hp: 5,
    dexMod: 2,
    attackBonus: 4,
    attackSummary: 'Adaga +4 (1d4+2 perfurante)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:bandit',
    namePt: 'Bandido',
    nameEn: 'Bandit',
    cr: 0.125,
    crLabel: '1/8',
    xp: 25,
    ac: 12,
    hp: 11,
    dexMod: 1,
    attackBonus: 3,
    attackSummary: 'Cimitarra +3 (1d6+1 cortante)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:cultist',
    namePt: 'Cultista',
    nameEn: 'Cultist',
    cr: 0.125,
    crLabel: '1/8',
    xp: 25,
    ac: 12,
    hp: 9,
    dexMod: 1,
    attackBonus: 3,
    attackSummary: 'Cimitarra +3 (1d6+1 cortante)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:guard',
    namePt: 'Guarda',
    nameEn: 'Guard',
    cr: 0.125,
    crLabel: '1/8',
    xp: 25,
    ac: 16,
    hp: 11,
    dexMod: 1,
    attackBonus: 3,
    attackSummary: 'Lança +3 (1d6+1 perfurante)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:goblin',
    namePt: 'Goblin',
    nameEn: 'Goblin',
    cr: 0.25,
    crLabel: '1/4',
    xp: 50,
    ac: 15,
    hp: 7,
    dexMod: 2,
    attackBonus: 4,
    attackSummary: 'Cimitarra +4 (1d6+2 cortante)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:skeleton',
    namePt: 'Esqueleto',
    nameEn: 'Skeleton',
    cr: 0.25,
    crLabel: '1/4',
    xp: 50,
    ac: 13,
    hp: 13,
    dexMod: 2,
    attackBonus: 4,
    attackSummary: 'Espada Curta +4 (1d6+2 perfurante)',
    typePt: 'Morto-vivo',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:zombie',
    namePt: 'Zumbi',
    nameEn: 'Zombie',
    cr: 0.25,
    crLabel: '1/4',
    xp: 50,
    ac: 8,
    hp: 22,
    dexMod: -2,
    attackBonus: 3,
    attackSummary: 'Pancada +3 (1d6+1 contundente)',
    typePt: 'Morto-vivo',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:wolf',
    namePt: 'Lobo',
    nameEn: 'Wolf',
    cr: 0.25,
    crLabel: '1/4',
    xp: 50,
    ac: 13,
    hp: 11,
    dexMod: 2,
    attackBonus: 4,
    attackSummary: 'Mordida +4 (2d4+2 perfurante)',
    typePt: 'Besta',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:orc',
    namePt: 'Orc',
    nameEn: 'Orc',
    cr: 0.5,
    crLabel: '1/2',
    xp: 100,
    ac: 13,
    hp: 15,
    dexMod: 1,
    attackBonus: 5,
    attackSummary: 'Machado Grande +5 (1d12+3 cortante)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:hobgoblin',
    namePt: 'Hobgoblin',
    nameEn: 'Hobgoblin',
    cr: 0.5,
    crLabel: '1/2',
    xp: 100,
    ac: 18,
    hp: 11,
    dexMod: 1,
    attackBonus: 3,
    attackSummary: 'Espada Longa +3 (1d8+1 cortante)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:gnoll',
    namePt: 'Gnoll',
    nameEn: 'Gnoll',
    cr: 0.5,
    crLabel: '1/2',
    xp: 100,
    ac: 15,
    hp: 22,
    dexMod: 1,
    attackBonus: 4,
    attackSummary: 'Lança +4 (1d6+2 perfurante)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:ghoul',
    namePt: 'Carniçal',
    nameEn: 'Ghoul',
    cr: 1.0,
    crLabel: '1',
    xp: 200,
    ac: 12,
    hp: 22,
    dexMod: 2,
    attackBonus: 4,
    attackSummary: 'Garras +4 (2d4+2 cortante)',
    typePt: 'Morto-vivo',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:giant-spider',
    namePt: 'Aranha Gigante',
    nameEn: 'Giant Spider',
    cr: 1.0,
    crLabel: '1',
    xp: 200,
    ac: 14,
    hp: 26,
    dexMod: 3,
    attackBonus: 5,
    attackSummary: 'Mordida +5 (1d8+3 perfurante + veneno)',
    typePt: 'Besta',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:dire-wolf',
    namePt: 'Lobo Atroz',
    nameEn: 'Dire Wolf',
    cr: 1.0,
    crLabel: '1',
    xp: 200,
    ac: 14,
    hp: 37,
    dexMod: 2,
    attackBonus: 5,
    attackSummary: 'Mordida +5 (2d6+3 perfurante)',
    typePt: 'Besta',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:bugbear',
    namePt: 'Bugbear',
    nameEn: 'Bugbear',
    cr: 1.0,
    crLabel: '1',
    xp: 200,
    ac: 16,
    hp: 27,
    dexMod: 2,
    attackBonus: 4,
    attackSummary: 'Maça Estrela +4 (2d8+2 perfurante)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:bandit-captain',
    namePt: 'Capitão dos Bandidos',
    nameEn: 'Bandit Captain',
    cr: 2.0,
    crLabel: '2',
    xp: 450,
    ac: 15,
    hp: 65,
    dexMod: 3,
    attackBonus: 5,
    attackSummary: 'Cimitarra +5 (1d6+3 cortante, 2 ataques)',
    typePt: 'Humanoide',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:gargoyle',
    namePt: 'Gárgula',
    nameEn: 'Gargoyle',
    cr: 2.0,
    crLabel: '2',
    xp: 450,
    ac: 15,
    hp: 52,
    dexMod: 0,
    attackBonus: 4,
    attackSummary: 'Garras +4 (1d6+2 cortante)',
    typePt: 'Elemental',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:ogre',
    namePt: 'Ogro',
    nameEn: 'Ogre',
    cr: 2.0,
    crLabel: '2',
    xp: 450,
    ac: 11,
    hp: 59,
    dexMod: -1,
    attackBonus: 6,
    attackSummary: 'Clava Grande +6 (2d8+4 contundente)',
    typePt: 'Gigante',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:mimic',
    namePt: 'Mímico',
    nameEn: 'Mimic',
    cr: 2.0,
    crLabel: '2',
    xp: 450,
    ac: 12,
    hp: 58,
    dexMod: 1,
    attackBonus: 5,
    attackSummary: 'Pseudópode +5 (1d8+3 contundente)',
    typePt: 'Monstruosidade',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:gelatinous-cube',
    namePt: 'Cubo Gelatinoso',
    nameEn: 'Gelatinous Cube',
    cr: 2.0,
    crLabel: '2',
    xp: 450,
    ac: 6,
    hp: 84,
    dexMod: -4,
    attackBonus: 4,
    attackSummary: 'Pseudópode +4 (3d6 ácido)',
    typePt: 'Gosma',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:owlbear',
    namePt: 'Urso-Coruja',
    nameEn: 'Owlbear',
    cr: 3.0,
    crLabel: '3',
    xp: 700,
    ac: 13,
    hp: 59,
    dexMod: 1,
    attackBonus: 7,
    attackSummary: 'Garras +7 (2d8+5 cortante)',
    typePt: 'Monstruosidade',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:wight',
    namePt: 'Inumano',
    nameEn: 'Wight',
    cr: 3.0,
    crLabel: '3',
    xp: 700,
    ac: 14,
    hp: 45,
    dexMod: 2,
    attackBonus: 4,
    attackSummary: 'Espada Longa +4 (1d8+2 cortante)',
    typePt: 'Morto-vivo',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:troll',
    namePt: 'Troll',
    nameEn: 'Troll',
    cr: 5.0,
    crLabel: '5',
    xp: 1800,
    ac: 15,
    hp: 84,
    dexMod: 1,
    attackBonus: 7,
    attackSummary: 'Garras +7 (2d6+4 cortante)',
    typePt: 'Gigante',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:vampire-spawn',
    namePt: 'Cria Vampírica',
    nameEn: 'Vampire Spawn',
    cr: 5.0,
    crLabel: '5',
    xp: 1800,
    ac: 15,
    hp: 82,
    dexMod: 3,
    attackBonus: 6,
    attackSummary: 'Garras +6 (2d4+3 cortante)',
    typePt: 'Morto-vivo',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:fire-elemental',
    namePt: 'Elemental do Fogo',
    nameEn: 'Fire Elemental',
    cr: 5.0,
    crLabel: '5',
    xp: 1800,
    ac: 13,
    hp: 102,
    dexMod: 3,
    attackBonus: 6,
    attackSummary: 'Toque +6 (2d6+3 ígneo)',
    typePt: 'Elemental',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:young-red-dragon',
    namePt: 'Dragão Vermelho Jovem',
    nameEn: 'Young Red Dragon',
    cr: 10.0,
    crLabel: '10',
    xp: 5900,
    ac: 18,
    hp: 178,
    dexMod: 0,
    attackBonus: 10,
    attackSummary: 'Mordida +10 (2d10+6 perfurante + 1d6 ígneo)',
    typePt: 'Dragão',
  ),
  SrdMonsterEntry(
    id: 'srd-5.1:monster:stone-golem',
    namePt: 'Golem de Pedra',
    nameEn: 'Stone Golem',
    cr: 10.0,
    crLabel: '10',
    xp: 5900,
    ac: 17,
    hp: 178,
    dexMod: -1,
    attackBonus: 10,
    attackSummary: 'Pancada +10 (3d8+6 contundente)',
    typePt: 'Constructo',
  ),
];

/// Resolves an SRD 5.1 monster by exact ID or fuzzy pt-BR / English name.
SrdMonsterEntry? findSrdMonster(String refOrName) {
  final norm = normalizeForSearch(refOrName);
  if (norm.isEmpty) return null;

  for (final m in srd51Monsters) {
    if (normalizeForSearch(m.id) == norm ||
        normalizeForSearch(m.namePt) == norm ||
        normalizeForSearch(m.nameEn) == norm) {
      return m;
    }
  }
  for (final m in srd51Monsters) {
    if (normalizeForSearch(m.id).contains(norm) ||
        normalizeForSearch(m.namePt).contains(norm) ||
        normalizeForSearch(m.nameEn).contains(norm) ||
        norm.contains(normalizeForSearch(m.namePt)) ||
        norm.contains(normalizeForSearch(m.nameEn))) {
      return m;
    }
  }
  return null;
}

/// Returns CR-appropriate SRD 5.1 monsters for a solo adventurer at [level].
List<SrdMonsterEntry> monstersForCharacterLevel(int level) {
  final clamped = level.clamp(1, 20);
  final double maxCr;
  final double minCr;
  if (clamped <= 2) {
    minCr = 0.0;
    maxCr = 0.5;
  } else if (clamped <= 4) {
    minCr = 0.125;
    maxCr = 2.0;
  } else if (clamped <= 8) {
    minCr = 0.5;
    maxCr = 3.5;
  } else if (clamped <= 13) {
    minCr = 1.0;
    maxCr = 6.0;
  } else {
    minCr = 2.0;
    maxCr = 12.0;
  }

  final matching = srd51Monsters
      .where((m) => m.cr >= minCr && m.cr <= maxCr)
      .toList();
  if (matching.length >= 6) return matching.take(8).toList();
  return srd51Monsters.take(8).toList();
}

/// Builds a simple SRD-aligned NPC companion preset (`RF-BRM-012`).
AdventureCompanion buildCompanionPreset(int characterLevel) {
  final clamped = max(1, characterLevel);
  final prof = proficiencyBonus(clamped);
  final hp = 10 + (clamped - 1) * 6;
  return AdventureCompanion(
    name: 'Toren, Escudeiro da Vigília',
    role: 'Escudeiro e batedor leal',
    ac: 15,
    hpMax: hp,
    hpCurrent: hp,
    attackBonus: 2 + prof,
    damageDice: '1d8+2',
    notes: 'Ajuda na linha de frente ou com flanqueamento/Ajuda.',
  );
}
