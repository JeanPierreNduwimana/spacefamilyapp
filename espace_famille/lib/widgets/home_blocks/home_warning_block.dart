import 'package:espace_famille/models/home/home_block.dart';
import 'package:flutter/material.dart';

import 'home_block_scaffold.dart';

class HomeWarningBlock extends StatelessWidget {
  const HomeWarningBlock({super.key, required this.block});

  final HomeBlock block;

  @override
  Widget build(BuildContext context) {
    final Color accent = block.content.accentColor ?? Colors.orangeAccent;

    return HomeBlockScaffold(
      title: block.content.title,
      subtitle: block.content.subtitle,
      accentColor: accent,
      icon: Icons.warning_amber_rounded,
      badgeLabel: block.content.badgeLabel ?? 'À surveiller',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.timer, color: accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    block.content.ctaLabel ?? 'Profitez des offres avant qu’elles ne s’arrêtent.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          if (block.content.visuals.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: block.content.visuals
                  .map(
                    (HomeBlockVisualItem item) => Chip(
                      backgroundColor: Colors.white,
                      avatar: item.imageUrl != null
                          ? CircleAvatar(backgroundImage: NetworkImage(item.imageUrl!))
                          : Icon(Icons.store, color: accent),
                      label: Text(item.label),
                      labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
