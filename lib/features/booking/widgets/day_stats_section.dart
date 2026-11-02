import 'package:flutter/material.dart';

import 'package:commons/commons.dart';
import 'package:khelam/ui/core/theme/app_tokens.dart';
import '../bloc/schedule_cubit.dart';

class DayStatsSection extends StatelessWidget {
  const DayStatsSection({super.key, required this.stats});

  final DayStats stats;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Day summary'),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  label: 'Bookings: ${stats.bookingCount}',
                  excludeSemantics: true,
                  child: StatCard(
                    icon: Icon(Icons.calendar_today, size: 20),
                    label: 'Bookings',
                    value: '${stats.bookingCount}',
                    valueColor: colors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Semantics(
                  label: 'Revenue: ${stats.revenue.toStringAsFixed(0)} rupees',
                  excludeSemantics: true,
                  child: StatCard(
                    icon: Icon(Icons.currency_rupee, size: 20),
                    label: 'Revenue',
                    value: '₹${stats.revenue.toStringAsFixed(0)}',
                    valueColor: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
