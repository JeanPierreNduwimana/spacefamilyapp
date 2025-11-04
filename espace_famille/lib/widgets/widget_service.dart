import 'package:flutter/material.dart';
import '../generated/l10n.dart';

class WidgetService {
  WidgetService();
  static bool showDialogMessageEnabled = false;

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

  //region Ici se trouve les dialogs qui affichent les messages d'alertes
  Future<bool?> dialogYesorNo(BuildContext context, String message) async {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: !isDarkMode ? Colors.white : null,
              borderRadius: BorderRadius.circular(20),
              boxShadow: !isDarkMode
                  ? [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            height: 200,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: !isDarkMode ? Colors.black87 : null,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor:
                            isDarkMode ? Colors.cyan.shade900 : Colors.cyan,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                      ),
                      child: Text(S.of(context).labelYes,
                          style: const TextStyle(fontSize: 16)),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        backgroundColor: !isDarkMode ? Colors.white : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                      ),
                      child: Text(S.of(context).labelNon,
                          style: const TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void showDialogMessage(BuildContext context, String message) {
    // prevents that if the dialog is already open, not open another one.
    if (showDialogMessageEnabled) {
      return;
    }

    showDialogMessageEnabled = true;

    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      useSafeArea: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: !isDarkMode
              ? Colors.white
              : null, // Set background color to white
          title: Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              Icons.info,
            ),
          ),
          content: Text(
            message,
            style: TextStyle(
                color: isDarkMode
                    ? Colors.white
                    : Colors.black), // Cyan text color for the message
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                showDialogMessageEnabled = false;
                Navigator.of(context).pop();
              },
              child: const Text(
                'OK',
                style: TextStyle(
                    color: Colors.cyan), // Cyan text color for the button
              ),
            ),
          ],
        );
      },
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
