import 'dart:math';

import 'package:espace_famille/models/home/home_block.dart';
import 'package:flutter/material.dart';

/// Repository in charge of orchestrating home page blocks.
class HomePageRepository {
  Future<List<HomeBlock>> loadBlocks({Random? random}) async {
    final Random randomizer = random ?? Random();

    // Step 1: fetch the minimal configuration for every block that could appear
    // on the page. At this stage, the definitions only describe *what* should
    // exist (type/key/priorities) rather than the final content.
    final List<HomeBlockDefinition> definitions = await _fetchBlockDefinitions();

    final List<HomeBlockDefinition> activeDefinitions = definitions
        .where((definition) => definition.enabled)
        .where((definition) => _isDefinitionActive(definition, DateTime.now()))
        .toList();

    // Step 2: split definitions by type and ask dedicated helpers to produce
    // actual `HomeBlock` instances. Fixed blocks compute their content via
    // algorithmic functions; custom blocks render the payload as-is.
    final List<HomeBlock> materializedBlocks = <HomeBlock>[
      ...await _materializeFixedBlocks(activeDefinitions.where((definition) => definition.type == HomeBlockType.fixed)),
      ..._materializeCustomBlocks(activeDefinitions.where((definition) => definition.type == HomeBlockType.custom)),
    ];

    // Step 3: keep deterministic ordering for priority blocks, then shuffle the
    // rest to introduce a bit of freshness on every reload.
    final List<HomeBlock> priorityBlocks = materializedBlocks.where((block) => block.isPriority).toList()
      ..sort((HomeBlock a, HomeBlock b) => b.priority.compareTo(a.priority));

    final List<HomeBlock> regularBlocks = materializedBlocks.where((block) => !block.isPriority).toList()
      ..shuffle(randomizer);

    return <HomeBlock>[...priorityBlocks, ...regularBlocks];
  }

  Future<List<HomeBlockDefinition>> _fetchBlockDefinitions() async {
    // TODO: replace with Firestore/Remote Config driven configuration.
    // This is intentionally kept small and declarative so the admin backend can
    // ship new blocks (or retire old ones) without changing the app binary.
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
      details: <String>['Photo de profil manquante', 'Préférences alimentaires non renseignées', 'Seul membre déclaré dans le foyer'],
      ctaLabel: 'Mettre à jour mon profil',
      icon: Icons.person_add_alt,
      accentColor: Colors.redAccent,
      badgeLabel: 'Prioritaire',
    );
  }

  Future<HomeBlockContent> _buildFrequentPurchases() async {
    // TODO: plug into frequent purchases service.
    return const HomeBlockContent(
      title: 'Ajout rapide',
      subtitle: 'Reprenez vos achats fréquents en un clic.',
      details: <String>['Lait d’amande', 'Pâtes fraîches', 'Pommes Honeycrisp'],
      ctaLabel: 'Ajouter à l’épicerie',
      icon: Icons.shopping_basket,
      accentColor: Colors.redAccent,
    );
  }

  Future<HomeBlockContent> _buildHouseholdTopItems() async {
    // TODO: fetch household top items.
    return const HomeBlockContent(
      title: 'Top des aliments du foyer',
      subtitle: 'Les choix préférés reviennent chaque semaine.',
      details: <String>['Bagels multi-céréales', 'Poulet rôti', 'Fraises locales'],
      icon: Icons.star_rate,
    );
  }

  Future<HomeBlockContent> _buildDiscountedFavorites() async {
    // TODO: compute discounts on favorites.
    return const HomeBlockContent(
      title: 'Favoris en rabais',
      subtitle: 'Vos aliments fréquents sont en promotion.',
      details: <String>['Yogourt grec -30 %', 'Saumon frais -15 %', 'Café filtre 2 pour 1'],
      icon: Icons.local_offer,
      accentColor: Colors.redAccent,
    );
  }

  Future<HomeBlockContent> _buildDietDealsTop() async {
    // TODO: compute vegetarian/keto/halal deals.
    return const HomeBlockContent(
      title: 'Top 5 rabais végétarien / keto / halal',
      subtitle: 'Des idées pour vos repas de la semaine.',
      details: <String>['Tofu mariné -25 %', 'Fromage halloumi -20 %', 'Saumon keto -15 %', 'Lait d’avoine -10 %', 'Falafels -25 %'],
      icon: Icons.eco,
    );
  }

  Future<HomeBlockContent> _buildBirthdayToday() async {
    // TODO: compute birthdays from household data.
    return const HomeBlockContent(
      title: 'Souhaitez un joyeux anniversaire !',
      subtitle: 'C’est le jour de Léa aujourd’hui.',
      details: <String>['Préparez son dessert préféré', 'Ajoutez une petite surprise à la liste'],
      icon: Icons.cake,
      accentColor: Colors.redAccent,
    );
  }

  Future<HomeBlockContent> _buildBirthdayUpcoming() async {
    // TODO: compute upcoming birthdays.
    return const HomeBlockContent(
      title: 'Un anniversaire approche',
      subtitle: 'L’anniversaire de Maxime est dans 3 jours.',
      details: <String>['Penser à la carte de vœux', 'Vérifier les décorations', 'Prévoir le gâteau'],
      icon: Icons.calendar_month,
    );
  }

  Future<HomeBlockContent> _buildHealthyWeekly() async {
    // TODO: compute healthy picks for the week.
    return const HomeBlockContent(
      title: 'Sélection santé de la semaine',
      subtitle: 'Idées végétariennes, keto et halal pour toute la famille.',
      details: <String>['Bol tahini croustillant', 'Saumon au four miel-citron', 'Salade de pois chiches', 'Brochettes halal maison'],
      icon: Icons.local_florist,
    );
  }

  Future<HomeBlockContent> _buildQuickAdd() async {
    // TODO: implement a real quick add flow.
    return const HomeBlockContent(
      title: 'Ajouter un aliment',
      subtitle: 'Ajoutez un aliment en deux secondes.',
      details: <String>['Entrer un nom', 'Choisir la quantité', 'Ajouter au panier familial'],
      icon: Icons.add_circle_outline,
      accentColor: Colors.redAccent,
    );
  }

  Future<HomeBlockContent> _buildEndingFlyers() async {
    // TODO: monitor flyer expirations.
    return const HomeBlockContent(
      title: 'Ces rabais se terminent bientôt',
      subtitle: 'Maxi, Super C et Walmart ferment leurs circulaires cette semaine.',
      details: <String>['Maxi : offres jusqu’à samedi', 'Super C : profitez des -30 % sur les fruits', 'Walmart : derniers jours pour les collations'],
      icon: Icons.hourglass_bottom,
    );
  }

  Future<HomeBlockContent> _buildHouseholdActivity() async {
    // TODO: connect to household feed.
    return const HomeBlockContent(
      title: 'Nouveautés dans le foyer',
      subtitle: 'Votre ménage a publié 2 nouveaux posts et plusieurs rabais expirent.',
      details: <String>['Consultez les nouveaux partages', 'Vérifiez les rabais expirés', 'Découvrir la mise à jour de l’app'],
      icon: Icons.family_restroom,
      accentColor: Colors.redAccent,
    );
  }
}
