import 'package:material_ui/material_ui.dart';

enum SourceBadgeKind { srd, custom, externalPack, englishFallback }

/// Compact visual tag showing content origin (SRD, Personalizada, Pack, or EN fallback).
class SourceBadge extends StatelessWidget {
  const SourceBadge({super.key, required this.label, required this.kind});

  final String label;
  final SourceBadgeKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (kind) {
      SourceBadgeKind.srd => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
        Icons.menu_book_outlined,
      ),
      SourceBadgeKind.custom => (
        colors.secondary.withValues(alpha: 0.18),
        colors.secondary,
        Icons.sell_outlined,
      ),
      SourceBadgeKind.externalPack => (
        colors.tertiary.withValues(alpha: 0.18),
        colors.tertiary,
        Icons.inventory_2_outlined,
      ),
      SourceBadgeKind.englishFallback => (
        colors.outline.withValues(alpha: 0.18),
        colors.onSurfaceVariant,
        Icons.translate,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
