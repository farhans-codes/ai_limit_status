import 'dart:io';

import 'package:ai_limit_status/core/constants/app_strings.dart';
import 'package:ai_limit_status/features/usage/domain/entities/provider_usage.dart';
import 'package:flutter/material.dart';

/// Chooses which model group's percentage the menu bar or taskbar shows.
/// Each option carries the percentage that would appear there.
class StatusGroupSelector extends StatelessWidget {
  const StatusGroupSelector({
    required this.usage,
    required this.selectedGroupId,
    required this.onChanged,
    super.key,
  });

  final ProviderUsage usage;
  final String? selectedGroupId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.instance;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final groups = {
      for (final limit in usage.limits)
        ?limit.groupId: limit.groupLabel ?? '${limit.groupId}',
    };
    if (groups.length < 2) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            Platform.isMacOS ? l10n.menuBarShows : l10n.taskbarShows,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colorScheme.onSurface.withValues(alpha: 0.12),
              ),
            ),
            child: Row(
              children: [
                for (final MapEntry(key: id, value: label) in groups.entries)
                  Expanded(
                    child: _GroupOption(
                      label: label,
                      value: l10n.remainingCompact(
                        usage.mostUrgentRemaining(groupId: id) ?? 0,
                      ),
                      selected: id == selectedGroupId,
                      onSelected: () => onChanged(id),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupOption extends StatelessWidget {
  const _GroupOption({
    required this.label,
    required this.value,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final String value;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final color = selected
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '$label, $value',
      excludeSemantics: true,
      onTap: selected ? null : onSelected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: selected ? null : onSelected,
          borderRadius: BorderRadius.circular(9),
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: selected ? 1 : 0),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      size: 15,
                      color: color,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
