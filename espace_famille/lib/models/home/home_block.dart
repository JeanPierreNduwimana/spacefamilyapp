import 'package:flutter/material.dart';

/// Type of block rendered on the home page.
enum HomeBlockType {
  fixed,
  custom,
}

/// Catalog of block identifiers used by the home feed.
class HomeBlockKeys {
  static const completeProfile = 'complete_profile';
  static const frequentQuickAdd = 'frequent_quick_add';
  static const householdTopItems = 'household_top_items';
  static const frequentDiscounts = 'frequent_discounts';
  static const dietDealsTop = 'diet_deals_top';
  static const birthdayToday = 'birthday_today';
  static const birthdayUpcoming = 'birthday_upcoming';
  static const healthyWeekly = 'healthy_weekly';
  static const quickAdd = 'quick_add';
  static const endingFlyers = 'ending_flyers';
  static const householdActivity = 'household_activity';
  static const seasonalSuggestion = 'seasonal_suggestion';
}

/// Minimal configuration received from the backend/configuration store.
class HomeBlockDefinition {
  HomeBlockDefinition({
    required this.id,
    required this.type,
    required this.key,
    this.priority = 0,
    this.validFrom,
    this.validTo,
    this.payload,
    this.enabled = true,
  });

  final String id;
  final HomeBlockType type;
  final String key;
  final int priority;
  final DateTime? validFrom;
  final DateTime? validTo;
  final Map<String, dynamic>? payload;
  final bool enabled;
}

/// Concrete block ready to be rendered by the UI.
class HomeBlock {
  const HomeBlock({
    required this.id,
    required this.type,
    required this.key,
    required this.content,
    this.priority = 0,
    this.validFrom,
    this.validTo,
  });

  final String id;
  final HomeBlockType type;
  final String key;
  final HomeBlockContent content;
  final int priority;
  final DateTime? validFrom;
  final DateTime? validTo;

  bool get isPriority => priority > 0;

  bool isActiveFor(DateTime now) {
    final bool afterStart = validFrom == null || now.isAfter(validFrom!) || now.isAtSameMomentAs(validFrom!);
    final bool beforeEnd = validTo == null || now.isBefore(validTo!) || now.isAtSameMomentAs(validTo!);
    return afterStart && beforeEnd;
  }
}

/// Lightweight content description used by widgets.
class HomeBlockContent {
  const HomeBlockContent({
    required this.title,
    this.subtitle,
    this.details = const <String>[],
    this.ctaLabel,
    this.icon,
    this.accentColor,
    this.badgeLabel,
    this.visuals = const <HomeBlockVisualItem>[],
  });

  final String title;
  final String? subtitle;
  final List<String> details;
  final String? ctaLabel;
  final IconData? icon;
  final Color? accentColor;
  final String? badgeLabel;
  final List<HomeBlockVisualItem> visuals;
}

/// Optional visual attachment for food or store-centric blocks.
class HomeBlockVisualItem {
  const HomeBlockVisualItem({required this.label, this.imageUrl});

  final String label;
  final String? imageUrl;
}
