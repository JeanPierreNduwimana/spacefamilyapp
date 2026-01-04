import 'package:espace_famille/models/home_page_screen_models.dart';
import 'package:espace_famille/widgets/custom_builders.dart';
import 'package:flutter/material.dart';

import '../home_block_scaffold.dart';

class HomeHighlightBlock extends StatelessWidget {
  const HomeHighlightBlock({super.key, required this.future});

  final Future<List<HomeBlockContent>> future;

  @override
  Widget build(BuildContext context) {
    Color accent = Colors.redAccent;

    // Generic rich-text card used for most blocks (deals, birthdays, updates).
    // Displays visuals when provided and an optional CTA button.
    return CustomFutureBuilder<List<HomeBlockContent>>(
      future: future,
      color: accent,
      hasErrorWidget: SizedBox.shrink(), // if the widget fails, nothing shows
      widgetToShow: (listOfContent) {
        return Column(
          children: listOfContent.map((content) {
            accent = content.accentColor ?? Colors.redAccent;

            return HomeBlockScaffold(
              content: content,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (content.visuals.isNotEmpty)
                    SizedBox(
                      height: 140,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: content.visuals.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (BuildContext context, int index) {
                          final visual = content.visuals[index];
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
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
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
                  if (content.visuals.isNotEmpty) const SizedBox(height: 12),
                  if (content.ctaLabel != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: accent,
                          textStyle: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(content.ctaLabel!),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
