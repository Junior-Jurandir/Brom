import 'package:brom/l10n/app_localizations.dart';
import 'package:dnd_rules/dnd_rules.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a modal bottom sheet explaining every contributor to [breakdown].
Future<void> showStatBreakdownSheet(
  BuildContext context, {
  required String title,
  required StatBreakdown breakdown,
  String? formattedTotal,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      final textTheme = Theme.of(context).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                l10n.sheetBreakdownTitle,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              for (final part in breakdown.parts)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(part.label)),
                      Text(
                        part.formatValue(),
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.sheetBreakdownTotal,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    formattedTotal ?? '${breakdown.total}',
                    style: textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (breakdown.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final note in breakdown.notes)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '• $note',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
