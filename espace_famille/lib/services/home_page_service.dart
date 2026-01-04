import 'dart:math';
import 'package:espace_famille/models/home_page_screen_models.dart';
import 'package:espace_famille/screens/home_page_screens/home_page_type_blocks/home_birthday_block.dart';
import 'package:espace_famille/screens/home_page_screens/home_page_type_blocks/home_highlight_block.dart';
import 'package:espace_famille/screens/home_page_screens/home_page_type_blocks/home_profile_checklist_block.dart';
import 'package:espace_famille/screens/home_page_screens/home_page_type_blocks/home_quick_actions_block.dart';
import 'package:espace_famille/screens/home_page_screens/home_page_type_blocks/home_ranked_block.dart';
import 'package:espace_famille/screens/home_page_screens/home_page_type_blocks/home_warning_block.dart';
import 'package:flutter/material.dart';

/// Repository in charge of orchestrating home page blocks.
class HomePageService {
  Future<List<Widget>> loadBlocks({Random? random}) async {
    final Random randomizer = random ?? Random();

    final Iterable<Widget> fixedBlocks = await _buildFixedBlocks();

    // Apply randomness only to the fixed blocks to keep variety without
    // impacting the ordering of admin-driven messages.
    fixedBlocks.toList().shuffle(randomizer);

    // Merge the two lists so priority custom announcements lead, followed by
    // the refreshed fixed cards.
    return <Widget>[HomeHighlightBlock(future: _fetchCustomBlocks()), ...fixedBlocks];
  }

  /// All blocks hosted client-side.
  Future<List<Widget>> _buildFixedBlocks() async {
    return [
      HomeProfileChecklistBlock(future: _buildCompleteProfilePrompt()),
      HomeQuickActionsBlock(future: _buildFrequentPurchases()),
      HomeRankedBlock(future: _buildHouseholdTopItems()),
      HomeWarningBlock(future: _buildDiscountedFavorites()),
      HomeRankedBlock(future: _buildDietDealsTop()),
      HomeBirthdayBlock(future: _buildBirthdayToday()),
      HomeBirthdayBlock(future: _buildBirthdayUpcoming()),
      HomeHighlightBlock(future: _buildHealthyWeekly()),
      HomeQuickActionsBlock(future: _buildQuickAdd()),
      HomeWarningBlock(future: _buildEndingFlyers()),
      HomeHighlightBlock(future: _buildHouseholdActivity()),
    ];
  }

  Future<List<HomeBlockContent>> _fetchCustomBlocks() async {
    // TODO: replace with Firestore/Remote Config driven configuration.
    // This list is intentionally small and admin-owned so content can be
    // updated without a deploy.
    final DateTime now = DateTime.now();
    return [
      HomeBlockContent(
        title: 'Célébrez la semaine en famille',
        subtitle: 'Décorez ensemble et partagez une activité douce à la maison.',
        ctaLabel: 'Découvrir nos idées',
        visuals: [HomeBlockVisualItem(imageUrl: 'https://picsum.photos/seed/strawberry/400/240')],
      ),
    ];
  }

  Future<HomeBlockContent> _buildCompleteProfilePrompt() async {
    // TODO: derive from profile completeness once available.
    return HomeBlockContent(
      title: 'Complétez votre profil',
      subtitle: 'Ajoutez une photo et précisez vos préférences alimentaires.',
      ctaLabel: 'Mettre à jour mon profil',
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
    return HomeBlockContent(
      title: 'Ajout rapide',
      subtitle: 'Reprenez vos achats fréquents en un clic.',
      ctaLabel: 'Ajouter à l’épicerie',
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
    return HomeBlockContent(
      title: 'Top des aliments du foyer',
      subtitle: 'Les choix préférés reviennent chaque semaine.',
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(
          label: 'Bagels multi-céréales',
          description: '#1 | petit-déjeuner',
          imageUrl: 'https://picsum.photos/seed/bagel/400/240',
        ),
        HomeBlockVisualItem(
          label: 'Poulet rôti',
          description: '#2 | repas du soir',
          imageUrl: 'https://picsum.photos/seed/chicken/400/240',
        ),
        HomeBlockVisualItem(
          label: 'Fraises locales',
          description: '#3 | collation',
          imageUrl: 'https://picsum.photos/seed/strawberry/400/240',
        ),
      ],
    );
  }

  Future<HomeBlockContent> _buildDiscountedFavorites() async {
    // TODO: compute discounts on favorites.
    return HomeBlockContent(
      title: 'Favoris en rabais',
      subtitle: 'Vos aliments fréquents sont en promotion.',
      accentColor: Colors.redAccent,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(
          label: 'Yogourt grec',
          description: '-30 %',
          imageUrl: 'https://picsum.photos/seed/yogurt/400/240',
        ),
        HomeBlockVisualItem(
          label: 'Saumon frais',
          description: '-15 %',
          imageUrl: 'https://picsum.photos/seed/salmon/400/240',
        ),
        HomeBlockVisualItem(
          label: 'Café filtre',
          description: '2 pour 1',
          imageUrl: 'https://picsum.photos/seed/coffee/400/240',
        ),
      ],
    );
  }

  Future<HomeBlockContent> _buildDietDealsTop() async {
    // TODO: compute vegetarian/keto/halal deals.
    return HomeBlockContent(
      title: 'Top 5 rabais végétarien / keto / halal',
      subtitle: 'Des idées pour vos repas de la semaine.',
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Tofu mariné', description: '-25 %', imageUrl: 'https://picsum.photos/seed/tofu/400/240'),
        HomeBlockVisualItem(
          label: 'Fromage halloumi',
          description: '-20 %',
          imageUrl: 'https://picsum.photos/seed/halloumi/400/240',
        ),
        HomeBlockVisualItem(label: 'Falafels', description: '-25 %', imageUrl: 'https://picsum.photos/seed/falafel/400/240'),
        HomeBlockVisualItem(
          label: 'Saumon keto',
          description: '-15 %',
          imageUrl: 'https://picsum.photos/seed/ketosalmon/400/240',
        ),
        HomeBlockVisualItem(
          label: 'Lait d’avoine',
          description: '-10 %',
          imageUrl: 'https://picsum.photos/seed/oatmilk/400/240',
        ),
      ],
    );
  }

  Future<HomeBlockContent> _buildBirthdayToday() async {
    // TODO: compute birthdays from household data.
    return HomeBlockContent(
      title: 'Souhaitez un joyeux anniversaire !',
      subtitle: 'C’est le jour de Léa aujourd’hui.',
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
    return HomeBlockContent(
      title: 'Un anniversaire approche',
      subtitle: 'L’anniversaire de Maxime est dans 3 jours.',
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(
          label: 'Maxime - 6 ans',
          description: 'Liste de souhaits à préparer',
          imageUrl: 'https://picsum.photos/seed/party/400/240',
        ),
      ],
    );
  }

  Future<List<HomeBlockContent>> _buildHealthyWeekly() async {
    // TODO: compute healthy picks for the week.
    return [
      HomeBlockContent(
        title: 'Sélection santé de la semaine',
        subtitle: 'Idées végétariennes, keto et halal pour toute la famille.',
        visuals: <HomeBlockVisualItem>[
          HomeBlockVisualItem(
            label: 'Bol tahini',
            description: 'Prêt en 15 min',
            imageUrl: 'https://picsum.photos/seed/tahini/400/240',
          ),
          HomeBlockVisualItem(
            label: 'Saumon au four',
            description: 'Option keto',
            imageUrl: 'https://picsum.photos/seed/oven-salmon/400/240',
          ),
          HomeBlockVisualItem(
            label: 'Brochettes halal',
            description: 'Version famille',
            imageUrl: 'https://picsum.photos/seed/kebab/400/240',
          ),
        ],
      ),
    ];
  }

  Future<HomeBlockContent> _buildQuickAdd() async {
    // TODO: implement a real quick add flow.
    return HomeBlockContent(
      title: 'Ajouter un aliment',
      subtitle: 'Ajoutez un aliment en deux secondes.',
      accentColor: Colors.redAccent,
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Lait', description: 'Ajouter 2L', imageUrl: 'https://picsum.photos/seed/milk/400/240'),
        HomeBlockVisualItem(label: 'Pâtes', description: '2 paquets', imageUrl: 'https://picsum.photos/seed/pasta2/400/240'),
        HomeBlockVisualItem(
          label: 'Fruits',
          description: 'Panier mix',
          imageUrl: 'https://picsum.photos/seed/fruitbasket/400/240',
        ),
      ],
    );
  }

  Future<HomeBlockContent> _buildEndingFlyers() async {
    // TODO: monitor flyer expirations.
    return HomeBlockContent(
      title: 'Ces rabais se terminent bientôt',
      subtitle: 'Maxi, Super C et Walmart ferment leurs circulaires cette semaine.',
      ctaLabel: 'Profitez des offres avant samedi',
      visuals: <HomeBlockVisualItem>[
        HomeBlockVisualItem(label: 'Maxi', description: 'Fin : samedi', imageUrl: 'https://picsum.photos/seed/maxi/400/240'),
        HomeBlockVisualItem(
          label: 'Super C',
          description: 'Fin : dimanche',
          imageUrl: 'https://picsum.photos/seed/superc/400/240',
        ),
        HomeBlockVisualItem(
          label: 'Walmart',
          description: 'Fin : dimanche',
          imageUrl: 'https://picsum.photos/seed/walmart/400/240',
        ),
      ],
    );
  }

  Future<List<HomeBlockContent>> _buildHouseholdActivity() async {
    // TODO: connect to household feed.
    return [
      HomeBlockContent(
        title: 'Nouveautés dans le foyer',
        subtitle: 'Votre ménage a publié 2 nouveaux posts et plusieurs rabais expirent.',
        accentColor: Colors.redAccent,
        visuals: <HomeBlockVisualItem>[
          HomeBlockVisualItem(label: 'Fil famille', imageUrl: 'https://picsum.photos/seed/familyfeed/400/240'),
        ],
      ),
    ];
  }
}
