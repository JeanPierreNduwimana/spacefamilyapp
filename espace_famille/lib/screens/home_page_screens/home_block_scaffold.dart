import 'package:flutter/material.dart';

class HomeBlockScaffold extends StatelessWidget {
  const HomeBlockScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.accentColor,
    this.badgeLabel,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Color? accentColor;
  final String? badgeLabel;

  @override
  Widget build(BuildContext context) {
    final Color resolvedAccent = accentColor ?? Colors.redAccent;

    // Shared layout for every home block card: icon, title/subtitle, optional
    // badge on the right, and a custom child region underneath.
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                        ),
                      ),
                  ],
                ),
              ),
              //if (badgeLabel != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: resolvedAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text(
                  'Important',
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: resolvedAccent, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
