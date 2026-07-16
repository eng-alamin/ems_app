import 'package:flutter/material.dart';

/// Dashboard-er protyekta section (jemon: "Recent Invoices", "Today's Birthdays")
/// er upore ekta consistent title dekhanor jonno reusable widget.
/// Optional icon o dewa jay, jate section ta ki niye seta dekhei bujha jay.
class SectionTitle extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget? action;

  const SectionTitle({
    super.key,
    required this.title,
    this.icon,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}