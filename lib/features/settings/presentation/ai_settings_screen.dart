import 'package:brom/app/providers.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:brom_ai/brom_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AiSettingsScreen extends ConsumerStatefulWidget {
  const AiSettingsScreen({super.key});

  @override
  ConsumerState<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends ConsumerState<AiSettingsScreen> {
  final _keyCtrl = TextEditingController();
  final _customModelCtrl = TextEditingController();

  LlmProviderId? _loadedProvider;
  String? _savedMaskedKey;
  bool _obscureKey = true;
  bool _testing = false;
  ConnectionCheck? _lastCheck;

  @override
  void dispose() {
    _keyCtrl.dispose();
    _customModelCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProviderState(AiConfigState cfg) async {
    final providerId = cfg.activeProvider;
    final key = await ref.read(secureKeyStoreProvider).readApiKey(providerId);
    if (!mounted) return;
    setState(() {
      _loadedProvider = providerId;
      _savedMaskedKey = key == null ? null : _maskKey(key);
      _customModelCtrl.text = cfg.modelFor(providerId);
      _lastCheck = null;
    });
  }

  String _maskKey(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length <= 8) return '••••••••';
    return '${trimmed.substring(0, 4)}••••${trimmed.substring(trimmed.length - 4)}';
  }

  Future<void> _saveKey(LlmProviderId providerId) async {
    final l10n = AppLocalizations.of(context);
    final raw = _keyCtrl.text.trim();
    if (raw.isEmpty) return;
    await ref.read(secureKeyStoreProvider).saveApiKey(providerId, raw);
    _keyCtrl.clear();
    if (!mounted) return;
    setState(() {
      _savedMaskedKey = _maskKey(raw);
      _lastCheck = null;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.aiSettingsKeySavedSnackbar)));
  }

  Future<void> _deleteKey(LlmProviderId providerId) async {
    final l10n = AppLocalizations.of(context);
    await ref.read(secureKeyStoreProvider).deleteApiKey(providerId);
    if (!mounted) return;
    setState(() {
      _savedMaskedKey = null;
      _lastCheck = null;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.aiSettingsKeyDeletedSnackbar)),
      );
  }

  Future<void> _testConnection(AiConfigState cfg) async {
    if (_testing) return;
    setState(() {
      _testing = true;
      _lastCheck = null;
    });
    try {
      final typed = _keyCtrl.text.trim();
      final key = typed.isNotEmpty
          ? typed
          : (await ref
                    .read(secureKeyStoreProvider)
                    .readApiKey(cfg.activeProvider) ??
                '');
      final model = _customModelCtrl.text.trim().isEmpty
          ? cfg.activeModel
          : _customModelCtrl.text.trim();
      final provider = ref.read(llmProviderFactoryProvider)(cfg.activeProvider);
      final check = await provider.testConnection(key, model);
      if (mounted) {
        setState(() => _lastCheck = check);
      }
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final cfgAsync = ref.watch(aiConfigControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aiSettingsTitle)),
      body: cfgAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorLoading)),
        data: (cfg) {
          if (_loadedProvider != cfg.activeProvider) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _loadProviderState(cfg);
            });
          }

          final providerId = cfg.activeProvider;
          final recommended = recommendedModelsFor(providerId);
          final currentModel = cfg.modelFor(providerId);
          final matchingRec = recommended.where((m) => m.id == currentModel);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (kIsWeb) ...[
                Card(
                  color: colors.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: colors.onSecondaryContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.aiSettingsWebWarning,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSecondaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                l10n.aiSettingsProviderLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SegmentedButton<LlmProviderId>(
                showSelectedIcon: false,
                segments: [
                  for (final p in LlmProviderId.values)
                    ButtonSegment(
                      value: p,
                      label: Text(
                        p.displayName,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                selected: {providerId},
                onSelectionChanged: (set) async {
                  await ref
                      .read(aiConfigControllerProvider.notifier)
                      .setProvider(set.first);
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _savedMaskedKey != null
                                ? Icons.verified_user_outlined
                                : Icons.key_off_outlined,
                            color: _savedMaskedKey != null
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _savedMaskedKey != null
                                  ? l10n.aiSettingsKeySavedMask(
                                      _savedMaskedKey!,
                                    )
                                  : l10n.aiSettingsKeyMissing,
                            ),
                          ),
                          if (_savedMaskedKey != null)
                            IconButton(
                              tooltip: l10n.commonDelete,
                              onPressed: () => _deleteKey(providerId),
                              icon: const Icon(Icons.delete_outline),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _keyCtrl,
                        obscureText: _obscureKey,
                        decoration: InputDecoration(
                          labelText: l10n.aiSettingsKeyFieldLabel,
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscureKey = !_obscureKey),
                            icon: Icon(
                              _obscureKey
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () => _saveKey(providerId),
                            child: Text(l10n.aiSettingsKeySaveAction),
                          ),
                          OutlinedButton.icon(
                            onPressed: _testing
                                ? null
                                : () => _testConnection(cfg),
                            icon: _testing
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.bolt_outlined, size: 18),
                            label: Text(l10n.aiSettingsTestConnection),
                          ),
                        ],
                      ),
                      if (_lastCheck != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _lastCheck!.ok
                                ? colors.primaryContainer
                                : colors.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _lastCheck!.message,
                            style: TextStyle(
                              color: _lastCheck!.ok
                                  ? colors.onPrimaryContainer
                                  : colors.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: matchingRec.isNotEmpty
                            ? matchingRec.first.id
                            : null,
                        decoration: InputDecoration(
                          labelText: l10n.aiSettingsModelLabel,
                        ),
                        items: [
                          for (final m in recommended)
                            DropdownMenuItem(value: m.id, child: Text(m.label)),
                        ],
                        onChanged: (val) async {
                          if (val == null) return;
                          final rec = recommended.firstWhere(
                            (m) => m.id == val,
                          );
                          _customModelCtrl.text = val;
                          await ref
                              .read(aiConfigControllerProvider.notifier)
                              .setModelFor(
                                providerId,
                                val,
                                useNativeTools: rec.supportsNativeTools,
                              );
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _customModelCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.aiSettingsCustomModelLabel,
                          suffixIcon: IconButton(
                            tooltip: l10n.commonSave,
                            onPressed: () {
                              if (_customModelCtrl.text.trim().isEmpty) return;
                              ref
                                  .read(aiConfigControllerProvider.notifier)
                                  .setModelFor(
                                    providerId,
                                    _customModelCtrl.text.trim(),
                                  );
                            },
                            icon: const Icon(Icons.check),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: cfg.nativeToolsFor(providerId),
                        title: Text(l10n.aiSettingsNativeToolsLabel),
                        onChanged: (val) {
                          ref
                              .read(aiConfigControllerProvider.notifier)
                              .setModelFor(
                                providerId,
                                cfg.modelFor(providerId),
                                useNativeTools: val,
                              );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.help_outline),
                  title: Text(l10n.aiSettingsGuideTitle),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    _GuideBlock(
                      title: 'Groq',
                      body: l10n.aiSettingsGuideGroq,
                      url: 'https://console.groq.com/keys',
                    ),
                    const Divider(),
                    _GuideBlock(
                      title: 'Hugging Face',
                      body: l10n.aiSettingsGuideHf,
                      url: 'https://huggingface.co/settings/tokens',
                    ),
                    const Divider(),
                    _GuideBlock(
                      title: 'Anthropic',
                      body: l10n.aiSettingsGuideAnthropic,
                      url: 'https://console.anthropic.com/settings/keys',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GuideBlock extends StatelessWidget {
  const _GuideBlock({
    required this.title,
    required this.body,
    required this.url,
  });

  final String title;
  final String body;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.titleSmall),
            ),
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: url));
              },
              icon: const Icon(Icons.copy, size: 16),
              label: Text(url, style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(body, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
