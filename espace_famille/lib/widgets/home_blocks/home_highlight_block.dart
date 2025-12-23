import 'package:espace_famille/models/home/home_block.dart';
import 'package:flutter/material.dart';

import 'home_block_scaffold.dart';

class HomeHighlightBlock extends StatelessWidget {
  const HomeHighlightBlock({super.key, required this.block});

  final HomeBlock block;

  @override
  Widget build(BuildContext context) {
    final Color accent = block.content.accentColor ?? Colors.redAccent;

    // Generic rich-text card used for most blocks (deals, birthdays, updates).
    // Displays bullet points when provided and an optional CTA button.
    return HomeBlockScaffold(
      title: block.content.title,
      subtitle: block.content.subtitle,
      accentColor: accent,
      icon: block.content.icon,
      badgeLabel: block.content.badgeLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (block.content.details.isNotEmpty)
            ...block.content.details.map(
              (String detail) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text('• ', style: TextStyle(fontSize: 16, color: Colors.black54)),
                    Expanded(
                      child: Text(
                        detail,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (block.content.ctaLabel != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: accent,
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
                icon: const Icon(Icons.arrow_forward),
                label: Text(block.content.ctaLabel!),
              ),
            ),
        ],
      ),
    );
  }
}
