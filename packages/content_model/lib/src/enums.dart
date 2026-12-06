import 'package:json_annotation/json_annotation.dart';

/// The six core ability scores in D&D 5e (SRD 5.1).
@JsonEnum(valueField: 'code')
enum Ability {
  str('str', 'FOR', 'Força', 'Strength'),
  dex('dex', 'DES', 'Destreza', 'Dexterity'),
  con('con', 'CON', 'Constituição', 'Constitution'),
  intel('int', 'INT', 'Inteligência', 'Intelligence'),
  wis('wis', 'SAB', 'Sabedoria', 'Wisdom'),
  cha('cha', 'CAR', 'Carisma', 'Charisma');

  const Ability(this.code, this.shortPtBr, this.ptBr, this.en);

  final String code;
  final String shortPtBr;
  final String ptBr;
  final String en;
}

/// The 18 skills in D&D 5e (SRD 5.1) with their default governing ability.
@JsonEnum()
enum Skill {
  acrobatics(Ability.dex, 'Acrobacia', 'Acrobatics'),
  animalHandling(Ability.wis, 'Adestrar Animais', 'Animal Handling'),
  arcana(Ability.intel, 'Arcanismo', 'Arcana'),
  athletics(Ability.str, 'Atletismo', 'Athletics'),
  deception(Ability.cha, 'Enganação', 'Deception'),
  history(Ability.intel, 'História', 'History'),
  insight(Ability.wis, 'Intuição', 'Insight'),
  intimidation(Ability.cha, 'Intimidação', 'Intimidation'),
  investigation(Ability.intel, 'Investigação', 'Investigation'),
  medicine(Ability.wis, 'Medicina', 'Medicine'),
  nature(Ability.intel, 'Natureza', 'Nature'),
  perception(Ability.wis, 'Percepção', 'Perception'),
  performance(Ability.cha, 'Atuação', 'Performance'),
  persuasion(Ability.cha, 'Persuasão', 'Persuasion'),
  religion(Ability.intel, 'Religião', 'Religion'),
  sleightOfHand(Ability.dex, 'Prestidigitação', 'Sleight of Hand'),
  stealth(Ability.dex, 'Furtividade', 'Stealth'),
  survival(Ability.wis, 'Sobrevivência', 'Survival');

  const Skill(this.defaultAbility, this.ptBr, this.en);

  final Ability defaultAbility;
  final String ptBr;
  final String en;
}

/// The 13 damage types in D&D 5e (SRD 5.1).
@JsonEnum()
enum DamageType {
  acid('Ácido', 'Acid'),
  bludgeoning('Contundente', 'Bludgeoning'),
  cold('Gélido', 'Cold'),
  fire('Ígneo', 'Fire'),
  force('Energético', 'Force'),
  lightning('Elétrico', 'Lightning'),
  necrotic('Necrótico', 'Necrotic'),
  piercing('Perfurante', 'Piercing'),
  poison('Venenoso', 'Poison'),
  psychic('Psíquico', 'Psychic'),
  radiant('Radiante', 'Radiant'),
  slashing('Cortante', 'Slashing'),
  thunder('Trovejante', 'Thunder');

  const DamageType(this.ptBr, this.en);

  final String ptBr;
  final String en;
}

/// The 15 conditions in D&D 5e (SRD 5.1).
@JsonEnum()
enum Condition {
  blinded('Cego', 'Blinded'),
  charmed('Enfeitiçado', 'Charmed'),
  deafened('Surdo', 'Deafened'),
  exhaustion('Exaustão', 'Exhaustion'),
  frightened('Amedrontado', 'Frightened'),
  grappled('Agarrado', 'Grappled'),
  incapacitated('Incapacitado', 'Incapacitated'),
  invisible('Invisível', 'Invisible'),
  paralyzed('Paralisado', 'Paralyzed'),
  petrified('Petrificado', 'Petrified'),
  poisoned('Envenenado', 'Poisoned'),
  prone('Caído', 'Prone'),
  restrained('Contido', 'Restrained'),
  stunned('Atordoado', 'Stunned'),
  unconscious('Inconsciente', 'Unconscious');

  const Condition(this.ptBr, this.en);

  final String ptBr;
  final String en;
}

/// The 8 schools of magic in D&D 5e (SRD 5.1).
@JsonEnum()
enum SpellSchool {
  abjuration('Abjuração', 'Abjuration'),
  conjuration('Invocação', 'Conjuration'),
  divination('Adivinhação', 'Divination'),
  enchantment('Encantamento', 'Enchantment'),
  evocation('Evocação', 'Evocation'),
  illusion('Ilusão', 'Illusion'),
  necromancy('Necromancia', 'Necromancy'),
  transmutation('Transmutação', 'Transmutation');

  const SpellSchool(this.ptBr, this.en);

  final String ptBr;
  final String en;
}

/// The 6 creature sizes in D&D 5e (SRD 5.1).
@JsonEnum()
enum CreatureSize {
  tiny('Minúsculo', 'Tiny'),
  small('Pequeno', 'Small'),
  medium('Médio', 'Medium'),
  large('Grande', 'Large'),
  huge('Enorme', 'Huge'),
  gargantuan('Colossal', 'Gargantuan');

  const CreatureSize(this.ptBr, this.en);

  final String ptBr;
  final String en;
}

/// The 9 alignments in D&D 5e (SRD 5.1).
@JsonEnum()
enum Alignment {
  lawfulGood('LB', 'Leal e Bom', 'Lawful Good'),
  neutralGood('NB', 'Neutro e Bom', 'Neutral Good'),
  chaoticGood('CB', 'Caótico e Bom', 'Chaotic Good'),
  lawfulNeutral('LN', 'Leal e Neutro', 'Lawful Neutral'),
  trueNeutral('N', 'Neutro', 'True Neutral'),
  chaoticNeutral('CN', 'Caótico e Neutro', 'Chaotic Neutral'),
  lawfulEvil('LM', 'Leal e Mau', 'Lawful Evil'),
  neutralEvil('NM', 'Neutro e Mau', 'Neutral Evil'),
  chaoticEvil('CM', 'Caótico e Mau', 'Chaotic Evil');

  const Alignment(this.shortPtBr, this.ptBr, this.en);

  final String shortPtBr;
  final String ptBr;
  final String en;
}
