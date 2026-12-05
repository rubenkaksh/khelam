import 'package:commons/commons.dart';
import 'package:flutter/material.dart';
import 'package:khelam/ui/core/theme/app_tokens.dart';

import '../models/slot.dart';
import 'slot_time_range.dart';

class AvailableSlotCard extends StatelessWidget {
  const AvailableSlotCard({super.key, required this.slot, this.onTap});

  final Slot slot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String range = slotTimeRange(slot);
    return Semantics(
      button: onTap != null,
      label: 'Available, $range',
      hint: onTap == null ? null : 'Book this slot',
      onTap: onTap,
      excludeSemantics: true,
      child: Card(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: BorderSide(
            color: colors.outlineVariant,
            width: 1,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.event_available_outlined,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    range,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.onSurface,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                AppOutlinedButton(text: 'Book Now', onPressed: onTap),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
