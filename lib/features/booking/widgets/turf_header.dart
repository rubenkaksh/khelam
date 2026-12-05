import 'package:flutter/material.dart';
import 'package:khelam/ui/core/theme/app_tokens.dart';

import '../models/turf_summary.dart';

class TurfHeader extends StatelessWidget {
  const TurfHeader({super.key, required this.turf});

  final TurfSummary turf;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          ExcludeSemantics(
            child: CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: Text(
                turf.name.isNotEmpty ? turf.name[0] : '?',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  turf.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (turf.address case final String address)
                  Text(
                    address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                if (turf.pricePerHour != null || turf.rating != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: <Widget>[
                      if (turf.pricePerHour case final double price) ...[
                        Text(
                          _formatPrice(price),
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      if (turf.rating case final double rating) ...[
                        Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: colors.tertiary,
                          semanticLabel: 'Rating',
                        ),
                        const SizedBox(width: 2),
                        Text(
                          rating.toStringAsFixed(1),
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          Text(
            'All day',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatPrice(double price) {
    final String whole = price == price.roundToDouble()
        ? price.toStringAsFixed(0)
        : price.toStringAsFixed(2);
    return '₹$whole/hr';
  }
}
