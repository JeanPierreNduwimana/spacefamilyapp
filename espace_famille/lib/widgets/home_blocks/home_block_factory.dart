import 'package:espace_famille/models/home/home_block.dart';
import 'package:flutter/material.dart';

import 'home_block_scaffold.dart';
import 'home_birthday_block.dart';
import 'home_highlight_block.dart';
import 'home_profile_checklist_block.dart';
import 'home_quick_actions_block.dart';
import 'home_ranked_block.dart';
import 'home_warning_block.dart';

class HomeBlockFactory {
  Widget build(HomeBlock block) {
    // Match each logical block key with a dedicated widget. Group similar
    // content under shared widgets to keep the feed visually consistent while
    // keeping the factory tiny and easy to extend.
    switch (block.key) {
      case HomeBlockKeys.completeProfile:
        return HomeProfileChecklistBlock(block: block);
      case HomeBlockKeys.frequentQuickAdd:
      case HomeBlockKeys.quickAdd:
        return HomeQuickActionsBlock(block: block);
      case HomeBlockKeys.householdTopItems:
        return HomeRankedBlock(block: block);
      case HomeBlockKeys.frequentDiscounts:
        return HomeRankedBlock(block: block);
      case HomeBlockKeys.dietDealsTop:
        return HomeRankedBlock(block: block);
      case HomeBlockKeys.birthdayToday:
        return HomeBirthdayBlock(block: block);
      case HomeBlockKeys.birthdayUpcoming:
        return HomeBirthdayBlock(block: block);
      case HomeBlockKeys.healthyWeekly:
        return HomeHighlightBlock(block: block);
      case HomeBlockKeys.endingFlyers:
        return HomeWarningBlock(block: block);
      case HomeBlockKeys.householdActivity:
      case HomeBlockKeys.seasonalSuggestion:
        return HomeHighlightBlock(block: block);
      default:
        return HomeBlockScaffold(
          title: block.content.title,
          subtitle: block.content.subtitle,
          accentColor: block.content.accentColor,
          icon: block.content.icon,
          badgeLabel: block.content.badgeLabel,
          child: const SizedBox.shrink(),
        );
    }
  }
}
