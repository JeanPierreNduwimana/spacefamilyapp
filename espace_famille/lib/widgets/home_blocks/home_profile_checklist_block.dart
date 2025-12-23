import 'package:espace_famille/models/home/home_block.dart';
import 'package:flutter/material.dart';

import 'home_block_scaffold.dart';

class HomeProfileChecklistBlock extends StatelessWidget {
  const HomeProfileChecklistBlock({super.key, required this.block});

  final HomeBlock block;

  @override
  Widget build(BuildContext context) {
    final Color accent = block.content.accentColor ?? Colors.redAccent;

    return HomeBlockScaffold(
      title: block.content.title,
      subtitle: block.content.subtitle,
      accentColor: accent,
      icon: Icons.person_pin_circle,
      badgeLabel: block.content.badgeLabel ?? 'Profil',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: block.content.visuals.map((HomeBlockVisualItem item) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accent.withOpacity(0.18)),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                    image: item.imageUrl != null
                        ? DecorationImage(image: NetworkImage(item.imageUrl!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: item.imageUrl == null
                      ? Icon(Icons.person_outline, color: accent)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.label,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (item.description != null)
                        Text(
                          item.description!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.arrow_forward_ios, size: 18, color: accent),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
