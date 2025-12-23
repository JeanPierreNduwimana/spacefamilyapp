import 'package:espace_famille/models/home/home_block.dart';
import 'package:flutter/material.dart';

import 'home_block_scaffold.dart';

class HomeQuickActionsBlock extends StatelessWidget {
  const HomeQuickActionsBlock({super.key, required this.block});

  final HomeBlock block;

  @override
  Widget build(BuildContext context) {
    final Color accent = block.content.accentColor ?? Colors.redAccent;

    // Variant of the block scaffold focused on quick, tappable shortcuts to
    // speed up grocery additions or recurring actions.
    return HomeBlockScaffold(
      title: block.content.title,
      subtitle: block.content.subtitle,
      accentColor: accent,
      icon: block.content.icon ?? Icons.flash_on,
      badgeLabel: block.content.badgeLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: block.content.details
                .map(
                  (String item) => ActionChip(
                    backgroundColor: accent.withOpacity(0.12),
                    labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: accent, fontWeight: FontWeight.w700),
                    avatar: Icon(Icons.add, color: accent, size: 18),
                    label: Text(item),
                    onPressed: () {},
                  ),
                )
                .toList(),
          ),
          if (block.content.ctaLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                block.content.ctaLabel!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
              ),
            ),
        ],
      ),
    );
  }
}
