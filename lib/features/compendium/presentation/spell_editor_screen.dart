import 'package:brom/app/providers.dart';
import 'package:brom/features/compendium/presentation/compendium_filters.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SpellEditorScreen extends ConsumerStatefulWidget {
  const SpellEditorScreen({super.key, this.spellId});

  final String? spellId;

  @override
  ConsumerState<SpellEditorScreen> createState() => _SpellEditorScreenState();
}

class _SpellEditorScreenState extends ConsumerState<SpellEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namePtCtrl = TextEditingController();
  final _nameEnCtrl = TextEditingController();
  final _rangeFeetCtrl = TextEditingController(text: '60');
  final _castingAmountCtrl = TextEditingController(text: '1');
  final _durationAmountCtrl = TextEditingController(text: '1');
  final _materialCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _higherCtrl = TextEditingController();

  bool _loaded = false;
  int _level = 1;
  SpellSchool _school = SpellSchool.evocation;
  CastingTimeUnit _castingUnit = CastingTimeUnit.action;
  SpellRangeType _rangeType = SpellRangeType.ranged;
  SpellDurationType _durationType = SpellDurationType.instant;
  DurationUnit _durationUnit = DurationUnit.minute;
  bool _v = true;
  bool _s = true;
  bool _m = false;
  bool _ritual = false;
  bool _concentration = false;
  final Set<String> _selectedClasses = {};

  @override
  void initState() {
    super.initState();
    _loadIfEditing();
  }

  Future<void> _loadIfEditing() async {
    final id = widget.spellId;
    if (id == null) {
      _loaded = true;
      return;
    }
    final existing = await ref.read(contentRepositoryProvider).getSpellById(id);
    if (existing != null && mounted) {
      setState(() {
        _namePtCtrl.text = existing.name.ptBr ?? existing.name.resolve().text;
        _nameEnCtrl.text = existing.name.en ?? '';
        _level = existing.level;
        _school = existing.school;
        _castingUnit = existing.castingTime.unit;
        _castingAmountCtrl.text = existing.castingTime.amount.toString();
        _rangeType = existing.range.type;
        if (existing.range.distanceFt != null) {
          _rangeFeetCtrl.text = existing.range.distanceFt.toString();
        }
        _durationType = existing.duration.type;
        _concentration = existing.duration.concentration;
        if (existing.duration.amount != null) {
          _durationAmountCtrl.text = existing.duration.amount.toString();
        }
        if (existing.duration.unit != null) {
          _durationUnit = existing.duration.unit!;
        }
        _v = existing.components.v;
        _s = existing.components.s;
        _m = existing.components.m;
        _materialCtrl.text = existing.components.material ?? '';
        _ritual = existing.ritual;
        _selectedClasses
          ..clear()
          ..addAll(existing.classes);
        _descCtrl.text =
            existing.description.ptBr ?? existing.description.resolve().text;
        _higherCtrl.text = existing.higherLevels?.ptBr ?? '';
        _loaded = true;
      });
    } else if (mounted) {
      setState(() => _loaded = true);
    }
  }

  @override
  void dispose() {
    _namePtCtrl.dispose();
    _nameEnCtrl.dispose();
    _rangeFeetCtrl.dispose();
    _castingAmountCtrl.dispose();
    _durationAmountCtrl.dispose();
    _materialCtrl.dispose();
    _descCtrl.dispose();
    _higherCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final namePt = _namePtCtrl.text.trim();
    final nameEn = _nameEnCtrl.text.trim();
    final higher = _higherCtrl.text.trim();
    final material = _materialCtrl.text.trim();

    final spell = SpellEntry(
      id: widget.spellId ?? '',
      source: 'my-content',
      isCustom: true,
      name: LocalizedText({
        'pt-BR': namePt,
        if (nameEn.isNotEmpty) 'en': nameEn,
      }),
      level: _level,
      school: _school,
      castingTime: CastingTime(
        amount: int.tryParse(_castingAmountCtrl.text.trim()) ?? 1,
        unit: _castingUnit,
      ),
      range: SpellRange(
        type: _rangeType,
        distanceFt: _rangeType == SpellRangeType.ranged
            ? int.tryParse(_rangeFeetCtrl.text.trim()) ?? 30
            : null,
      ),
      components: SpellComponents(
        v: _v,
        s: _s,
        m: _m,
        material: _m && material.isNotEmpty ? material : null,
      ),
      duration: SpellDuration(
        type: _durationType,
        amount: _durationType == SpellDurationType.timed
            ? int.tryParse(_durationAmountCtrl.text.trim()) ?? 1
            : null,
        unit: _durationType == SpellDurationType.timed ? _durationUnit : null,
        concentration: _concentration,
      ),
      ritual: _ritual,
      classes: _selectedClasses.toList()..sort(),
      description: LocalizedText({'pt-BR': _descCtrl.text.trim()}),
      higherLevels: higher.isEmpty ? null : LocalizedText({'pt-BR': higher}),
      tags: const ['Personalizada'],
    );

    await ref.read(contentRepositoryProvider).saveCustomSpell(spell);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.spellId != null;

    if (!_loaded && isEditing) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.spellEditorEditTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? l10n.spellEditorEditTitle : l10n.spellEditorNewTitle,
        ),
        actions: [TextButton(onPressed: _save, child: Text(l10n.commonSave))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namePtCtrl,
              decoration: InputDecoration(
                labelText: l10n.spellEditorNamePt,
                border: const OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? l10n.spellEditorNameRequired
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameEnCtrl,
              decoration: InputDecoration(
                labelText: l10n.spellEditorNameEn,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _level,
                    decoration: InputDecoration(
                      labelText: l10n.spellEditorLevel,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (var lvl = 0; lvl <= 9; lvl++)
                        DropdownMenuItem(
                          value: lvl,
                          child: Text(formatSpellLevelPtBr(lvl, l10n)),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _level = v);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<SpellSchool>(
                    initialValue: _school,
                    decoration: InputDecoration(
                      labelText: l10n.spellEditorSchool,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final s in SpellSchool.values)
                        DropdownMenuItem(value: s, child: Text(s.ptBr)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _school = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(
                  width: 96,
                  child: TextFormField(
                    controller: _castingAmountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.spellEditorCastingAmount,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<CastingTimeUnit>(
                    initialValue: _castingUnit,
                    decoration: InputDecoration(
                      labelText: l10n.spellEditorCastingUnit,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final u in CastingTimeUnit.values)
                        DropdownMenuItem(value: u, child: Text(u.ptBr)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _castingUnit = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<SpellRangeType>(
                    initialValue: _rangeType,
                    decoration: InputDecoration(
                      labelText: l10n.spellEditorRangeType,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final r in SpellRangeType.values)
                        DropdownMenuItem(value: r, child: Text(r.ptBr)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _rangeType = v);
                    },
                  ),
                ),
                if (_rangeType == SpellRangeType.ranged) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _rangeFeetCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.spellEditorRangeFeet,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<SpellDurationType>(
              initialValue: _durationType,
              decoration: InputDecoration(
                labelText: l10n.spellEditorDurationType,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final d in SpellDurationType.values)
                  DropdownMenuItem(value: d, child: Text(d.ptBr)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _durationType = v);
              },
            ),
            if (_durationType == SpellDurationType.timed) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: TextFormField(
                      controller: _durationAmountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.spellEditorDurationAmount,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<DurationUnit>(
                      initialValue: _durationUnit,
                      decoration: InputDecoration(
                        labelText: l10n.spellEditorDurationUnit,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final u in DurationUnit.values)
                          DropdownMenuItem(value: u, child: Text(u.pluralPtBr)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _durationUnit = v);
                      },
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilterChip(
                  label: const Text('V'),
                  selected: _v,
                  onSelected: (val) => setState(() => _v = val),
                ),
                FilterChip(
                  label: const Text('S'),
                  selected: _s,
                  onSelected: (val) => setState(() => _s = val),
                ),
                FilterChip(
                  label: const Text('M'),
                  selected: _m,
                  onSelected: (val) => setState(() => _m = val),
                ),
                FilterChip(
                  label: Text(l10n.compendiumFilterRitualOnly),
                  selected: _ritual,
                  onSelected: (val) => setState(() => _ritual = val),
                ),
                FilterChip(
                  label: Text(l10n.compendiumFilterConcentrationOnly),
                  selected: _concentration,
                  onSelected: (val) => setState(() => _concentration = val),
                ),
              ],
            ),
            if (_m) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _materialCtrl,
                decoration: InputDecoration(
                  labelText: l10n.spellEditorMaterial,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              l10n.spellClasses,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final entry in srdClassLabelsPtBr.entries)
                  FilterChip(
                    label: Text(entry.value),
                    selected: _selectedClasses.contains(entry.key),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedClasses.add(entry.key);
                        } else {
                          _selectedClasses.remove(entry.key);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              minLines: 4,
              maxLines: 10,
              decoration: InputDecoration(
                labelText: l10n.spellEditorDescription,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? l10n.spellEditorDescriptionRequired
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _higherCtrl,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: l10n.spellEditorHigherLevels,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
          ],
        ),
      ),
    );
  }
}
