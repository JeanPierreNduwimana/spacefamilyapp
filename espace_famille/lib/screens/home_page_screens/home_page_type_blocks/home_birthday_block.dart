import 'package:espace_famille/models/home_page_screen_models.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/buttons_busy_gate.dart';
import 'package:espace_famille/widgets/custom_builders.dart';
import 'package:flutter/material.dart';

import '../home_block_scaffold.dart';

class HomeBirthdayBlock extends StatelessWidget {
  const HomeBirthdayBlock({super.key, required this.future});
  final Future<HomeBlockContent> future;
  @override
  Widget build(BuildContext context) {
    Color accentColor = Colors.redAccent;
    return CustomFutureBuilder<HomeBlockContent>(
      future: future,
      color: accentColor,
      hasErrorWidget: SizedBox.shrink(), // if the widget fails, nothing shows
      widgetToShow: (content) {
        accentColor = content.accentColor ?? Colors.redAccent;
        final HomeBlockVisualItem? mainVisual = content.visuals.isNotEmpty ? content.visuals.first : null;
        final ButtonsBusyGate gate = ButtonsBusyGate();
        return HomeBlockScaffold(
          content: content,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (mainVisual?.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    children: <Widget>[
                      Image.network(mainVisual!.imageUrl!, height: 160, width: double.infinity, fit: BoxFit.cover),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: <Color>[Colors.black.withOpacity(0.65), Colors.transparent],
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              CircleAvatar(
                                backgroundColor: Colors.white,
                                child: Icon(Icons.cake, color: accentColor),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  mainVisual.label,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (mainVisual != null) const SizedBox(height: 12),
              if (mainVisual?.description != null)
                Text(
                  mainVisual!.description!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                ),
              if (content.ctaLabel != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: MainButton(
                    busyGate: gate,
                    onPressed: () async {},
                    icon: const Icon(Icons.favorite),
                    buttonLabel: content.ctaLabel!,
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    borderRadius: 10,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
