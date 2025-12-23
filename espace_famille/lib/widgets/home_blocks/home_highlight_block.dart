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
    // Displays visuals when provided and an optional CTA button.
    return HomeBlockScaffold(
      title: block.content.title,
      subtitle: block.content.subtitle,
      accentColor: accent,
      icon: block.content.icon,
      badgeLabel: block.content.badgeLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (block.content.visuals.isNotEmpty)
            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: block.content.visuals.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (BuildContext context, int index) {
                  final visual = block.content.visuals[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 190,
                      color: accent.withOpacity(0.08),
                      child: Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          if (visual.imageUrl != null)
                            Image.network(
                              visual.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(color: accent.withOpacity(0.12)),
                            ),
                          Align(
                            alignment: Alignment.bottomLeft,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: <Color>[Colors.black.withOpacity(0.55), Colors.transparent],
                                ),
                              ),
                              child: Text(
                                visual.label,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ),
                          if (visual.description != null)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  visual.description!,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          if (block.content.visuals.isNotEmpty) const SizedBox(height: 12),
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
