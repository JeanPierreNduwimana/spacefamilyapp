import 'package:flutter/material.dart';

/// Lightweight content description used by widgets.
class HomeBlockContent {
  const HomeBlockContent({
    required this.title,
    this.subtitle,
    this.ctaLabel,
    this.accentColor,
    this.badgeLabel,
    this.visuals = const <HomeBlockVisualItem>[],
  });

  final String title;
  final String? subtitle;
  final String? ctaLabel;
  final Color? accentColor;
  final String? badgeLabel;
  final List<HomeBlockVisualItem> visuals;
}

/// Optional visual attachment for food or store-centric blocks.
class HomeBlockVisualItem {
  const HomeBlockVisualItem({required this.label, this.imageUrl, this.description});

  final String label;
  final String? imageUrl;
  final String? description;
}
