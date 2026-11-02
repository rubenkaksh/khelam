import 'package:flutter/material.dart';
import 'package:khelam/ui/core/theme/app_tokens.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/schedule_slot_item.dart';
import 'slot_time_range.dart';

class BookedSlotCard extends StatelessWidget {
  const BookedSlotCard({super.key, required this.item, this.onTap});

  final ScheduleSlotItem item;
  final VoidCallback? onTap;

  /// Tapping a booked slot card calls the booker (customer-entered phone
  /// from `bookedByContact`, C20). No contact → no-op (card tap stays inert).
  Future<void> _callBooker() async {
    final String? contact = item.bookedByContact;
    if (contact == null || contact.isEmpty) {
      return;
    }
    final Uri telUri = Uri(scheme: 'tel', path: contact);
    if (!await launchUrl(telUri)) {
      // Launch failure is non-fatal — the schedule still works.
      debugPrint('BookedSlotCard: could not launch $telUri');
    }
  }

  /// First word of the customer name, or null when no usable name exists.
  static String? _firstName(String? name) {
    final String trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed.split(' ').first;
  }

  bool get _canCall {
    final String? contact = item.bookedByContact;
    return contact != null && contact.isNotEmpty;
  }

  void _handleTap() {
    // Contact wins (C20 tap-to-call); otherwise the card-level tap.
    if (_canCall) {
      _callBooker();
    } else {
      onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String? firstName = _firstName(item.customerName);
    final String range = slotTimeRange(item.slot);
    final bool canCall = _canCall;
    final bool tappable = canCall || onTap != null;
    return Semantics(
      button: tappable,
      label: firstName == null ? 'Booked, $range' : 'Booked, $range, by $firstName',
      hint: canCall ? 'Call ${firstName ?? 'the booker'}' : null,
      onTap: tappable ? _handleTap : null,
      excludeSemantics: true,
      child: Card(
        elevation: 0,
        color: colors.secondaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: InkWell(
          onTap: _handleTap,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.event_busy,
                  size: 20,
                  color: colors.onSecondaryContainer,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    range,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.onSecondaryContainer,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        'Booked',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.primary,
                        ),
                      ),
                      if (firstName case final String name) ...<Widget>[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'by $name',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (canCall) ...<Widget>[
                  const SizedBox(width: AppSpacing.md),
                  Icon(Icons.call, size: 20, color: colors.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
