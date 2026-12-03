# Espace Famille Application mobile

Espace Famille permet aux membres d’un foyer de tenir une liste d’épicerie commune et d’échanger dans un fil de publications. Chaque membre dispose aussi d’une liste personnelle. Lorsqu’une personne coche un article acheté, la liste partagée se met à jour pour les autres membres grâce aux flux de Cloud Firestore.

## Fonctionnalités

- **Épicerie** — ajouter un aliment, modifier ses détails, le marquer comme acheté et enregistrer les aliments fréquents pour les ajouter de nouveau.
- **Fil familial** — publier une annonce avec une image, commenter une publication et laisser une mention « J’aime ».
- **Comptes et foyers** — s’inscrire avec un nom d’utilisateur et un mot de passe, puis accéder aux données de ses foyers. L’application utilise le fournisseur courriel et mot de passe de Firebase Authentication en construisant une adresse interne à partir du nom d’utilisateur.

## Architecture

L’interface est écrite en **Dart avec Flutter**. Les écrans appellent des services dédiés à l’épicerie, aux publications et aux membres. Ces services lisent et écrivent directement dans **Cloud Firestore**. **Firebase Storage** conserve les images et **Provider** transmet à l’interface l’utilisateur connecté et ses foyers.

| Pour explorer le code | Point d’entrée |
| --- | --- |
| Listes personnelles et partagées, aliments enregistrés | [groceries_service.dart](espace_famille/lib/services/groceries_service.dart) |
| Publications, commentaires et réactions | [posts_services.dart](espace_famille/lib/services/posts_services.dart) |
| Session et sélection du foyer | [current_user_provider.dart](espace_famille/lib/utils/current_user_provider.dart) |


Lien avec le serveur de circulaires: [spacefamilyserver](https://github.com/JeanPierreNduwimana/spacefamilyserver)
Il contient l’API qui extrait les produits et les prix d’une image de circulaire.
