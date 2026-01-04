import 'package:espace_famille/models/home_page_screen_models.dart';
import 'package:espace_famille/widgets/custom_builders.dart';
import 'package:flutter/material.dart';

import '../home_block_scaffold.dart';

class HomeRankedBlock extends StatelessWidget {
  const HomeRankedBlock({super.key, required this.future});

  final Future<HomeBlockContent> future;

  @override
  Widget build(BuildContext context) {
    Color accent = Colors.redAccent;

    return CustomFutureBuilder<HomeBlockContent>(
      future: future,
      color: accent,
      hasErrorWidget: SizedBox.shrink(),
      widgetToShow: (content) {
        accent = content.accentColor ?? Colors.redAccent;
        return HomeBlockScaffold(
          content: content,
          child: Column(
            children: content.visuals.asMap().entries.map((entry) {
              final int rank = entry.key + 1;
              final HomeBlockVisualItem item = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withOpacity(0.15)),
                ),
                child: Row(
                  children: <Widget>[
                    CircleAvatar(
                      backgroundColor: accent.withOpacity(0.12),
                      child: Text(
                        '$rank',
                        style: TextStyle(color: accent, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (item.imageUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(item.imageUrl!, width: 54, height: 54, fit: BoxFit.cover),
                      )
                    else
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(color: accent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.local_grocery_store, color: accent),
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
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
