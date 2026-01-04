import 'package:espace_famille/models/home_page_screen_models.dart';
import 'package:espace_famille/widgets/custom_builders.dart';
import 'package:flutter/material.dart';

import '../home_block_scaffold.dart';

class HomeQuickActionsBlock extends StatelessWidget {
  const HomeQuickActionsBlock({super.key, required this.future});

  final Future<HomeBlockContent> future;

  @override
  Widget build(BuildContext context) {
    Color accent = Colors.redAccent;

    // Variant of the block scaffold focused on quick, tappable shortcuts to
    // speed up grocery additions or recurring actions.
    return CustomFutureBuilder<HomeBlockContent>(
      future: future,
      color: accent,
      hasErrorWidget: SizedBox.shrink(),
      widgetToShow: (content) {
        accent = content.accentColor ?? Colors.redAccent;

        return HomeBlockScaffold(
          content: content,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (content.visuals.isNotEmpty)
                SizedBox(
                  height: 94,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: content.visuals.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final visual = content.visuals[index];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: accent.withOpacity(0.15),
                            backgroundImage: visual.imageUrl != null ? NetworkImage(visual.imageUrl!) : null,
                            child: visual.imageUrl == null ? Icon(Icons.local_grocery_store, color: accent) : null,
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 90,
                            child: Text(
                              visual.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              if (content.visuals.isNotEmpty) const SizedBox(height: 12),
              if (content.visuals.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: content.visuals
                      .map(
                        (HomeBlockVisualItem item) => ActionChip(
                          backgroundColor: accent.withOpacity(0.12),
                          labelStyle: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: accent, fontWeight: FontWeight.w700),
                          avatar: item.imageUrl != null
                              ? CircleAvatar(backgroundImage: NetworkImage(item.imageUrl!))
                              : Icon(Icons.add, color: accent, size: 18),
                          label: Text(item.label),
                          onPressed: () {},
                        ),
                      )
                      .toList(),
                ),
              if (content.visuals.isEmpty)
                Text(
                  'Ajoutez vos essentiels en un geste.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                ),
              if (content.ctaLabel != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    content.ctaLabel!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
