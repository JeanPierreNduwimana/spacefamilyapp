import 'package:flutter/material.dart';
import '../generated/l10n.dart';

class WidgetService {
  WidgetService();

  //region Widget utilisé pour la navigation en bas de l'écran
  BottomNavigationBar navigationBar(
      BuildContext context, int _selectedIndex, StateSetter setState) {
    // Méthode qui vérifie si l'utilisateur se trouve à la meme page
    bool onTheSamePage(String pageName) {
      // Obtenir le nom de la route actuelle
      final currentRoute = ModalRoute.of(context)?.settings.name;
      // Vérifier si vous êtes déjà sur la page '/acceuil'
      if (currentRoute != pageName) {
        return false; // on est pas sur la même page
      } else {
        return true; // on est sur la meme page
      }
    }

    // Retour du Widget
    return BottomNavigationBar(
      currentIndex: _selectedIndex, // Ajout pour suivre l'onglet actif
      onTap: (index) {
        setState(() {
          _selectedIndex = index; // Met à jour l'onglet actif
        });

        switch (index) {
          case 0:
            //Navigation vers Espace
            if (!onTheSamePage('/acceuil')) {
              Navigator.pushNamed(context, '/acceuil');
            }
            break;
          case 1:
            //Navigation vers Épicerie
            if (!onTheSamePage('/liste_epicerie')) {
              Navigator.pushNamed(context, '/liste_epicerie');
            }
            break;
          case 2:
            //Navigation vers Acceuil
            if (!onTheSamePage('/accfam')) {
              Navigator.pushNamed(context, '/accfam');
            }
            break;
        }
      },
      items: [
        BottomNavigationBarItem(
          icon: const Icon(
              Icons.dashboard_outlined), // Icône représentative pour Accueil
          activeIcon: const Icon(Icons.dashboard,
              color: Colors.cyan), // Icône pour l'état actif
          label: S.of(context).bottomNavHome,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons
              .shopping_cart_outlined), // Icône représentative pour Accueil
          activeIcon: const Icon(Icons.shopping_cart,
              color: Colors.redAccent), // Icône pour l'état actif
          label: S.of(context).appBarGroceriePageTitle,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons
              .people_alt_outlined), // Icône plus moderne pour un espace famille
          activeIcon: const Icon(
            Icons.people_alt,
            color: Colors.cyan,
          ), // Icône pour l'état actif
          label: S.of(context).bottomNavSpaceFamily,
        ),
      ],
      selectedItemColor: (_selectedIndex == 0
          ? Colors.cyan
          : _selectedIndex == 1
              ? Colors.redAccent
              : Colors.cyan),
      // Couleur des icônes actives
      unselectedItemColor: Colors.grey, // Couleur des icônes inactives
      type: BottomNavigationBarType.fixed, // Assure un comportement stable
      elevation: 8, // Ajoute une ombre pour un meilleur visuel
    );
  }
  //endregion

  Widget loadingCircle({Color? color, double? size}) {
    return SizedBox(
      width: size == null ? null : size / 2,
      height: size == null ? null : size / 2,
      child: CircularProgressIndicator(
          strokeWidth: 2, color: color ?? Colors.white),
    );
  }
}
