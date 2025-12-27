import 'dart:math';

import 'package:espace_famille/models/home/home_block.dart';
import 'package:flutter/material.dart';

/// Repository in charge of orchestrating home page blocks.
class HomePageRepository {
  Future<List<HomeBlock>> loadBlocks({Random? random}) async {
    final Random randomizer = random ?? Random();
    final DateTime now = DateTime.now();

    // 1) Custom blocks are fetched first from the admin backend (Firebase/DB).
    // They usually carry urgent messages or seasonal content that should stay
    // above the fold and honor the configured priority order.
    final List<HomeBlockDefinition> customDefinitions = await _fetchCustomBlockDefinitions();
    final Iterable<HomeBlockDefinition> activeCustomDefinitions = customDefinitions
        .where((definition) => definition.enabled)
        .where((definition) => _isDefinitionActive(definition, now));
    final List<HomeBlock> customBlocks = _materializeCustomBlocks(activeCustomDefinitions)
      ..sort((HomeBlock a, HomeBlock b) => b.priority.compareTo(a.priority));

    // 2) Fixed blocks are built locally by invoking algorithmic calculators.
    // Their content depends on services (profile completeness, deals, posts...).
    final Iterable<HomeBlockDefinition> fixedDefinitions = _buildFixedBlockDefinitions()
        .where((definition) => definition.enabled)
        .where((definition) => _isDefinitionActive(definition, now));
    final List<HomeBlock> fixedBlocks = await _materializeFixedBlocks(fixedDefinitions);

    // 3) Apply randomness only to the fixed blocks to keep variety without
    // impacting the ordering of admin-driven messages.
    fixedBlocks.shuffle(randomizer);

    // 4) Merge the two lists so priority custom announcements lead, followed by
    // the refreshed fixed cards.
    return <HomeBlock>[...customBlocks, ...fixedBlocks];
  }

  /// Minimal configuration for algorithmic blocks hosted client-side.
  List<HomeBlockDefinition> _buildFixedBlockDefinitions() {
    final DateTime now = DateTime.now();
    return <HomeBlockDefinition>[
      HomeBlockDefinition(
        id: 'complete-profile',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.completeProfile,
        priority: 2,
      ),
      HomeBlockDefinition(
        id: 'frequent-quick-add',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.frequentQuickAdd,
        priority: 1,
      ),
      HomeBlockDefinition(
        id: 'household-top-items',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.householdTopItems,
      ),
      HomeBlockDefinition(
        id: 'discounted-favorites',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.frequentDiscounts,
      ),
      HomeBlockDefinition(
        id: 'diet-deals',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.dietDealsTop,
      ),
      HomeBlockDefinition(
        id: 'birthday-today',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.birthdayToday,
      ),
      HomeBlockDefinition(
        id: 'birthday-upcoming',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.birthdayUpcoming,
      ),
      HomeBlockDefinition(
        id: 'healthy-weekly',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.healthyWeekly,
      ),
      HomeBlockDefinition(
        id: 'ending-flyers',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.endingFlyers,
      ),
      HomeBlockDefinition(
        id: 'household-activity',
        type: HomeBlockType.fixed,
        key: HomeBlockKeys.householdActivity,
      ),
    ];
  }

  Future<List<HomeBlockDefinition>> _fetchCustomBlockDefinitions() async {
    // TODO: replace with Firestore/Remote Config driven configuration.
    // This list is intentionally small and admin-owned so content can be
    // updated without a deploy.
    final DateTime now = DateTime.now();
    return <HomeBlockDefinition>[
      HomeBlockDefinition(
        id: 'seasonal-suggestion',
        type: HomeBlockType.custom,
        key: HomeBlockKeys.seasonalSuggestion,
        priority: 3,
        validFrom: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 2)),
        validTo: DateTime(now.year, now.month, now.day).add(const Duration(days: 5)),
        payload: <String, dynamic>{
          'title': 'Célébrez la semaine en famille',
          'subtitle': 'Décorez ensemble et partagez une activité douce à la maison.',
          'cta': 'Découvrir nos idées',
        },
      ),
    ];
  }

  Future<List<HomeBlock>> _materializeFixedBlocks(Iterable<HomeBlockDefinition> definitions) async {
    final List<HomeBlock> blocks = <HomeBlock>[];

    for (final HomeBlockDefinition definition in definitions) {
      // Each fixed block relies on business calculations to determine the
      // content. If a computation returns `null`, the block is skipped entirely
      // so the UI only renders relevant cards.
      final HomeBlockContent? content = await _computeContentForKey(definition.key);
      if (content != null) {
        blocks.add(
          HomeBlock(
            id: definition.id,
            type: HomeBlockType.fixed,
            key: definition.key,
            content: content,
            priority: definition.priority,
            validFrom: definition.validFrom,
            validTo: definition.validTo,
          ),
        );
      }
    }

    return blocks;
  }

  List<HomeBlock> _materializeCustomBlocks(Iterable<HomeBlockDefinition> definitions) {
    // Custom blocks are already fully described by their payload and do not
    // require additional computation. They render informational messages or
    // seasonal announcements managed from the back office.
    return definitions
        .map(
          (HomeBlockDefinition definition) => HomeBlock(
            id: definition.id,
            type: HomeBlockType.custom,
            key: definition.key,
            content: HomeBlockContent(
              title: definition.payload?['title'] as String? ?? 'Annonce',
              subtitle: definition.payload?['subtitle'] as String?,
              ctaLabel: definition.payload?['cta'] as String?,
              icon: Icons.celebration,
              accentColor: Colors.redAccent,
            ),
            priority: definition.priority,
            validFrom: definition.validFrom,
            validTo: definition.validTo,
          ),
        )
        .toList();
  }

  bool _isDefinitionActive(HomeBlockDefinition definition, DateTime now) {
    // A definition is considered active when it falls in the configured time
    // window (inclusive). This allows scheduling of seasonal blocks without
    // touching the app code.
    final bool afterStart = definition.validFrom == null || now.isAfter(definition.validFrom!) || now.isAtSameMomentAs(definition.validFrom!);
    final bool beforeEnd = definition.validTo == null || now.isBefore(definition.validTo!) || now.isAtSameMomentAs(definition.validTo!);
    return afterStart && beforeEnd;
  }

  Future<HomeBlockContent?> _computeContentForKey(String key) async {
    switch (key) {
      case HomeBlockKeys.completeProfile:
        return _buildCompleteProfilePrompt();
      case HomeBlockKeys.frequentQuickAdd:
        return _buildFrequentPurchases();
      case HomeBlockKeys.householdTopItems:
        return _buildHouseholdTopItems();
      case HomeBlockKeys.frequentDiscounts:
        return _buildDiscountedFavorites();
      case HomeBlockKeys.dietDealsTop:
        return _buildDietDealsTop();
      case HomeBlockKeys.birthdayToday:
        return _buildBirthdayToday();
      case HomeBlockKeys.birthdayUpcoming:
        return _buildBirthdayUpcoming();
      case HomeBlockKeys.healthyWeekly:
        return _buildHealthyWeekly();
      case HomeBlockKeys.quickAdd:
        return _buildQuickAdd();
      case HomeBlockKeys.endingFlyers:
        return _buildEndingFlyers();
      case HomeBlockKeys.householdActivity:
        return _buildHouseholdActivity();
      default:
        return null;
    }
  }

  Future<HomeBlockContent> _buildCompleteProfilePrompt() async {
    // TODO: derive from profile completeness once available.
    return const HomeBlockContent(
      title: 'Complétez votre profil',
      subtitle: 'Ajoutez une photo et précisez vos préférences alimentaires.',
      ctaLabel: 'Mettre à jour mon profil',
      icon: Icons.person_add_alt,
      accentColor: Colors.redAccent,
      badgeLabel: 'Prioritaire',
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(
          label: 'Photo de profil',
          description: 'Ajoutez un visage pour votre foyer',
          imageUrl: 'https://picsum.photos/seed/profile/400/240',
        ),
        HomeBlockVisualItem(
          label: 'Préférences alimentaires',
          description: 'Végétarien, halal, keto... précisez vos choix',
          imageUrl: 'https://picsum.photos/seed/preferences/400/240',
        ),
        HomeBlockVisualItem(
          label: 'Membres du foyer',
          description: 'Ajoutez vos proches pour des rappels ciblés',
          imageUrl: 'https://picsum.photos/seed/family/400/240',
        ),
      ],
    );
  }

  Future<HomeBlockContent> _buildFrequentPurchases() async {
    // TODO: plug into frequent purchases service.
    return const HomeBlockContent(
      title: 'Ajout rapide',
      subtitle: 'Reprenez vos achats fréquents en un clic.',
      ctaLabel: 'Ajouter à l’épicerie',
      icon: Icons.shopping_basket,
      accentColor: Colors.redAccent,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Lait d’amande', imageUrl: 'https://picsum.photos/seed/almondmilk/400/240'),
        HomeBlockVisualItem(label: 'Pâtes fraîches', imageUrl: 'https://picsum.photos/seed/pasta/400/240'),
        HomeBlockVisualItem(label: 'Pommes Honeycrisp', imageUrl: 'https://picsum.photos/seed/apple/400/240'),
      ],
    );
  }

  Future<HomeBlockContent> _buildHouseholdTopItems() async {
    // TODO: fetch household top items.
    return const HomeBlockContent(
      title: 'Top des aliments du foyer',
      subtitle: 'Les choix préférés reviennent chaque semaine.',
      icon: Icons.star_rate,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Bagels multi-céréales', description: '#1 | petit-déjeuner', imageUrl: 'https://picsum.photos/seed/bagel/400/240'),
        HomeBlockVisualItem(label: 'Poulet rôti', description: '#2 | repas du soir', imageUrl: 'https://picsum.photos/seed/chicken/400/240'),
        HomeBlockVisualItem(label: 'Fraises locales', description: '#3 | collation', imageUrl: 'https://picsum.photos/seed/strawberry/400/240'),
      ],
    );
  }

  Future<HomeBlockContent> _buildDiscountedFavorites() async {
    // TODO: compute discounts on favorites.
    return const HomeBlockContent(
      title: 'Favoris en rabais',
      subtitle: 'Vos aliments fréquents sont en promotion.',
      icon: Icons.local_offer,
      accentColor: Colors.redAccent,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Yogourt grec', description: '-30 %', imageUrl: 'https://picsum.photos/seed/yogurt/400/240'),
        HomeBlockVisualItem(label: 'Saumon frais', description: '-15 %', imageUrl: 'https://picsum.photos/seed/salmon/400/240'),
        HomeBlockVisualItem(label: 'Café filtre', description: '2 pour 1', imageUrl: 'https://picsum.photos/seed/coffee/400/240'),
      ],
    );
  }

  Future<HomeBlockContent> _buildDietDealsTop() async {
    // TODO: compute vegetarian/keto/halal deals.
    return const HomeBlockContent(
      title: 'Top 5 rabais végétarien / keto / halal',
      subtitle: 'Des idées pour vos repas de la semaine.',
      icon: Icons.eco,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Tofu mariné', description: '-25 %', imageUrl: 'https://picsum.photos/seed/tofu/400/240'),
        HomeBlockVisualItem(label: 'Fromage halloumi', description: '-20 %', imageUrl: 'https://picsum.photos/seed/halloumi/400/240'),
        HomeBlockVisualItem(label: 'Falafels', description: '-25 %', imageUrl: 'https://picsum.photos/seed/falafel/400/240'),
        HomeBlockVisualItem(label: 'Saumon keto', description: '-15 %', imageUrl: 'https://picsum.photos/seed/ketosalmon/400/240'),
        HomeBlockVisualItem(label: 'Lait d’avoine', description: '-10 %', imageUrl: 'https://picsum.photos/seed/oatmilk/400/240'),
      ],
    );
  }

  Future<HomeBlockContent> _buildBirthdayToday() async {
    // TODO: compute birthdays from household data.
    return const HomeBlockContent(
      title: 'Souhaitez un joyeux anniversaire !',
      subtitle: 'C’est le jour de Léa aujourd’hui.',
      icon: Icons.cake,
      accentColor: Colors.redAccent,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(
          label: 'Léa - 9 ans',
          description: 'Pensez à son gâteau préféré',
          imageUrl: 'https://picsum.photos/seed/cake/400/240',
        ),
      ],
    );
  }

  Future<HomeBlockContent> _buildBirthdayUpcoming() async {
    // TODO: compute upcoming birthdays.
    return const HomeBlockContent(
      title: 'Un anniversaire approche',
      subtitle: 'L’anniversaire de Maxime est dans 3 jours.',
      icon: Icons.calendar_month,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(
          label: 'Maxime - 6 ans',
          description: 'Liste de souhaits à préparer',
          imageUrl: 'https://picsum.photos/seed/party/400/240',
        ),
      ],
    );
  }

  Future<HomeBlockContent> _buildHealthyWeekly() async {
    // TODO: compute healthy picks for the week.
    return const HomeBlockContent(
      title: 'Sélection santé de la semaine',
      subtitle: 'Idées végétariennes, keto et halal pour toute la famille.',
      icon: Icons.local_florist,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Bol tahini', description: 'Prêt en 15 min', imageUrl: 'https://picsum.photos/seed/tahini/400/240'),
        HomeBlockVisualItem(label: 'Saumon au four', description: 'Option keto', imageUrl: 'https://picsum.photos/seed/oven-salmon/400/240'),
        HomeBlockVisualItem(label: 'Brochettes halal', description: 'Version famille', imageUrl: 'https://picsum.photos/seed/kebab/400/240'),
      ],
    );
  }

  Future<HomeBlockContent> _buildQuickAdd() async {
    // TODO: implement a real quick add flow.
    return const HomeBlockContent(
      title: 'Ajouter un aliment',
      subtitle: 'Ajoutez un aliment en deux secondes.',
      icon: Icons.add_circle_outline,
      accentColor: Colors.redAccent,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Lait', description: 'Ajouter 2L', imageUrl: 'https://picsum.photos/seed/milk/400/240'),
        HomeBlockVisualItem(label: 'Pâtes', description: '2 paquets', imageUrl: 'https://picsum.photos/seed/pasta2/400/240'),
        HomeBlockVisualItem(label: 'Fruits', description: 'Panier mix', imageUrl: 'https://picsum.photos/seed/fruitbasket/400/240'),
      ],
    );
  }

  Future<HomeBlockContent> _buildEndingFlyers() async {
    // TODO: monitor flyer expirations.
    return const HomeBlockContent(
      title: 'Ces rabais se terminent bientôt',
      subtitle: 'Maxi, Super C et Walmart ferment leurs circulaires cette semaine.',
      icon: Icons.hourglass_bottom,
      ctaLabel: 'Profitez des offres avant samedi',
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Maxi', description: 'Fin : samedi', imageUrl: 'https://picsum.photos/seed/maxi/400/240'),
        HomeBlockVisualItem(label: 'Super C', description: 'Fin : dimanche', imageUrl: 'https://picsum.photos/seed/superc/400/240'),
        HomeBlockVisualItem(label: 'Walmart', description: 'Fin : dimanche', imageUrl: 'https://picsum.photos/seed/walmart/400/240'),
      ],
    );
  }

  Future<HomeBlockContent> _buildHouseholdActivity() async {
    // TODO: connect to household feed.
    return const HomeBlockContent(
      title: 'Nouveautés dans le foyer',
      subtitle: 'Votre ménage a publié 2 nouveaux posts et plusieurs rabais expirent.',
      icon: Icons.family_restroom,
      accentColor: Colors.redAccent,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Fil famille', imageUrl: 'https://picsum.photos/seed/familyfeed/400/240'),
      ],
    );
  }
}
