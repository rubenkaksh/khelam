import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:khelam/ui/core/theme/app_tokens.dart';

class DateChip extends StatelessWidget {
  const DateChip({
    super.key,
    required this.date,
    this.selected = false,
    this.onTap,
  });

  final DateTime date;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isToday = _isSameDay(date, DateTime.now());
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final String fullDate = DateFormat('EEEE d MMMM').format(date);

    return Semantics(
      button: true,
      selected: selected,
      label: isToday ? 'Today, $fullDate' : fullDate,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.primary : colors.surfaceContainerHighest,
        animationDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          side: isToday && !selected
              ? BorderSide(color: colors.primary, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  DateFormat('EEE').format(date),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected ? colors.onPrimary : colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  date.day.toString(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: selected ? colors.onPrimary : colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
