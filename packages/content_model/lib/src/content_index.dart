import 'package:content_model/src/background_entry.dart';
import 'package:content_model/src/class_entry.dart';
import 'package:content_model/src/item_entry.dart';
import 'package:content_model/src/race_entry.dart';
import 'package:content_model/src/spell_entry.dart';
import 'package:meta/meta.dart';

/// Read-only in-memory index of all active content entries, passed into
/// [packages/dnd_rules] so rule calculations remain pure and decoupled from I/O.
@immutable
class ContentIndex {
  ContentIndex({
    Iterable<RaceEntry> races = const [],
    Iterable<ClassEntry> classes = const [],
    Iterable<BackgroundEntry> backgrounds = const [],
    Iterable<SpellEntry> spells = const [],
    Iterable<ItemEntry> items = const [],
  }) : races = Map<String, RaceEntry>.unmodifiable({
         for (final r in races) r.id: r,
       }),
       subraces = Map<String, SubraceEntry>.unmodifiable({
         for (final r in races)
           for (final s in r.subraces) s.id: s,
       }),
       classes = Map<String, ClassEntry>.unmodifiable({
         for (final c in classes) c.id: c,
       }),
       subclasses = Map<String, SubclassEntry>.unmodifiable({
         for (final c in classes)
           for (final s in c.subclasses) s.id: s,
       }),
       backgrounds = Map<String, BackgroundEntry>.unmodifiable({
         for (final b in backgrounds) b.id: b,
       }),
       spells = Map<String, SpellEntry>.unmodifiable({
         for (final s in spells) s.id: s,
       }),
       items = Map<String, ItemEntry>.unmodifiable({
         for (final i in items) i.id: i,
       });

  final Map<String, RaceEntry> races;
  final Map<String, SubraceEntry> subraces;
  final Map<String, ClassEntry> classes;
  final Map<String, SubclassEntry> subclasses;
  final Map<String, BackgroundEntry> backgrounds;
  final Map<String, SpellEntry> spells;
  final Map<String, ItemEntry> items;

  RaceEntry? raceById(String? id) => id == null ? null : races[id];
  SubraceEntry? subraceById(String? id) => id == null ? null : subraces[id];
  ClassEntry? classById(String? id) => id == null ? null : classes[id];
  SubclassEntry? subclassById(String? id) => id == null ? null : subclasses[id];
  BackgroundEntry? backgroundById(String? id) =>
      id == null ? null : backgrounds[id];
  SpellEntry? spellById(String? id) => id == null ? null : spells[id];
  ItemEntry? itemById(String? id) => id == null ? null : items[id];
}
