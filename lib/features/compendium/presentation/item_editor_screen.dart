import 'package:brom/app/providers.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:content_model/content_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ItemEditorScreen extends ConsumerStatefulWidget {
  const ItemEditorScreen({super.key, this.itemId});

  final String? itemId;

  @override
  ConsumerState<ItemEditorScreen> createState() => _ItemEditorScreenState();
}

class _ItemEditorScreenState extends ConsumerState<ItemEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namePtCtrl = TextEditingController();
  final _nameEnCtrl = TextEditingController();
  final _costGpCtrl = TextEditingController();
  final _weightLbCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _damageDiceCtrl = TextEditingController(text: '1d8');
  final _baseAcCtrl = TextEditingController(text: '14');
  final _magicAcCtrl = TextEditingController();
  final _magicAtkCtrl = TextEditingController();
  final _magicDmgCtrl = TextEditingController();

  bool _loaded = false;
  ItemCategory _category = ItemCategory.gear;
  ItemRarity? _rarity;
  bool _requiresAttunement = false;
  DamageType _damageType = DamageType.slashing;
  WeaponCategory _weaponCategory = WeaponCategory.martial;
  WeaponKind _weaponKind = WeaponKind.melee;
  ArmorType _armorType = ArmorType.medium;

  @override
  void initState() {
    super.initState();
    _loadIfEditing();
  }

  Future<void> _loadIfEditing() async {
    final id = widget.itemId;
    if (id == null) {
      _loaded = true;
      return;
    }
    final existing = await ref.read(contentRepositoryProvider).getItemById(id);
    if (existing != null && mounted) {
      setState(() {
        _namePtCtrl.text = existing.name.ptBr ?? existing.name.resolve().text;
        _nameEnCtrl.text = existing.name.en ?? '';
        _category = existing.category;
        _rarity = existing.rarity;
        _requiresAttunement = existing.requiresAttunement;
        if (existing.costCp != null) {
          _costGpCtrl.text = (existing.costCp! / 100.0).toString();
        }
        if (existing.weightLb != null) {
          _weightLbCtrl.text = existing.weightLb.toString();
        }
        if (existing.weapon != null) {
          _damageDiceCtrl.text = existing.weapon!.damageDice;
          _damageType = existing.weapon!.damageType;
          _weaponCategory = existing.weapon!.category;
          _weaponKind = existing.weapon!.kind;
        }
        if (existing.armor != null) {
          _armorType = existing.armor!.armorType;
          _baseAcCtrl.text = existing.armor!.baseAc.toString();
        }
        if (existing.magicBonus != null) {
          _magicAcCtrl.text = existing.magicBonus!.ac?.toString() ?? '';
          _magicAtkCtrl.text = existing.magicBonus!.attack?.toString() ?? '';
          _magicDmgCtrl.text = existing.magicBonus!.damage?.toString() ?? '';
        }
        _descCtrl.text =
            existing.description.ptBr ?? existing.description.resolve().text;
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
    _costGpCtrl.dispose();
    _weightLbCtrl.dispose();
    _descCtrl.dispose();
    _damageDiceCtrl.dispose();
    _baseAcCtrl.dispose();
    _magicAcCtrl.dispose();
    _magicAtkCtrl.dispose();
    _magicDmgCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final namePt = _namePtCtrl.text.trim();
    final nameEn = _nameEnCtrl.text.trim();
    final gp = double.tryParse(_costGpCtrl.text.trim().replaceAll(',', '.'));
    final weight = double.tryParse(
      _weightLbCtrl.text.trim().replaceAll(',', '.'),
    );

    final magicAc = int.tryParse(_magicAcCtrl.text.trim());
    final magicAtk = int.tryParse(_magicAtkCtrl.text.trim());
    final magicDmg = int.tryParse(_magicDmgCtrl.text.trim());
    final hasMagicBonus =
        magicAc != null || magicAtk != null || magicDmg != null;

    final item = ItemEntry(
      id: widget.itemId ?? '',
      source: 'my-content',
      isCustom: true,
      name: LocalizedText({
        'pt-BR': namePt,
        if (nameEn.isNotEmpty) 'en': nameEn,
      }),
      category: _category,
      costCp: gp == null ? null : (gp * 100).round(),
      weightLb: weight,
      rarity: _rarity,
      requiresAttunement: _requiresAttunement,
      weapon: _category == ItemCategory.weapon
          ? WeaponData(
              category: _weaponCategory,
              kind: _weaponKind,
              damageDice: _damageDiceCtrl.text.trim().isEmpty
                  ? '1d6'
                  : _damageDiceCtrl.text.trim(),
              damageType: _damageType,
            )
          : null,
      armor: _category == ItemCategory.armor || _category == ItemCategory.shield
          ? ArmorData(
              armorType: _category == ItemCategory.shield
                  ? ArmorType.shield
                  : _armorType,
              baseAc: int.tryParse(_baseAcCtrl.text.trim()) ?? 12,
            )
          : null,
      magicBonus: hasMagicBonus
          ? MagicBonus(ac: magicAc, attack: magicAtk, damage: magicDmg)
          : null,
      description: LocalizedText({'pt-BR': _descCtrl.text.trim()}),
      tags: const ['Personalizado'],
    );

    await ref.read(contentRepositoryProvider).saveCustomItem(item);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.itemId != null;

    if (!_loaded && isEditing) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.itemEditorEditTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? l10n.itemEditorEditTitle : l10n.itemEditorNewTitle,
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
                labelText: l10n.itemEditorNamePt,
                border: const OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? l10n.itemEditorNameRequired
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameEnCtrl,
              decoration: InputDecoration(
                labelText: l10n.itemEditorNameEn,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<ItemCategory>(
                    initialValue: _category,
                    decoration: InputDecoration(
                      labelText: l10n.itemCategoryLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final c in ItemCategory.values)
                        DropdownMenuItem(value: c, child: Text(c.ptBr)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<ItemRarity?>(
                    initialValue: _rarity,
                    decoration: InputDecoration(
                      labelText: l10n.itemRarityLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<ItemRarity?>(
                        value: null,
                        child: Text(l10n.commonNo),
                      ),
                      for (final r in ItemRarity.values)
                        DropdownMenuItem<ItemRarity?>(
                          value: r,
                          child: Text(r.ptBr),
                        ),
                    ],
                    onChanged: (v) => setState(() => _rarity = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _costGpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.itemEditorCostGp,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _weightLbCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.itemEditorWeightLb,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _requiresAttunement,
              onChanged: (v) => setState(() => _requiresAttunement = v),
              title: Text(l10n.itemAttunementRequired),
            ),
            if (_category == ItemCategory.weapon) ...[
              const SizedBox(height: 8),
              Text(
                l10n.itemWeaponSection,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _damageDiceCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.itemEditorDamageDice,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<DamageType>(
                      initialValue: _damageType,
                      decoration: InputDecoration(
                        labelText: l10n.itemEditorDamageType,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final d in DamageType.values)
                          DropdownMenuItem(value: d, child: Text(d.ptBr)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _damageType = v);
                      },
                    ),
                  ),
                ],
              ),
            ],
            if (_category == ItemCategory.armor ||
                _category == ItemCategory.shield) ...[
              const SizedBox(height: 8),
              Text(
                l10n.itemArmorSection,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _baseAcCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.itemEditorBaseAc,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.itemMagicBonusSection,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _magicAcCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.itemEditorMagicAc,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _magicAtkCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.itemEditorMagicAttack,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _magicDmgCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.itemEditorMagicDamage,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              minLines: 4,
              maxLines: 10,
              decoration: InputDecoration(
                labelText: l10n.itemEditorDescription,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? l10n.itemEditorDescriptionRequired
                  : null,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
          ],
        ),
      ),
    );
  }
}
