import 'package:espace_famille/models/home_page_screen_models.dart';
import 'package:espace_famille/widgets/custom_builders.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:flutter/material.dart';

import '../home_block_scaffold.dart';

class HomeProfileChecklistBlock extends StatelessWidget {
  const HomeProfileChecklistBlock({super.key, required this.future});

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: content.visuals.map((HomeBlockVisualItem item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withOpacity(0.18)),
                ),
                child: Row(
                  children: [
                    ImageDisplay(size: 60, imageUrl: item.imageUrl),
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
      },
    );
  }
}
