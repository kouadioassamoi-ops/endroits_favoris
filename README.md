# Gestion d'endroits favoris (D-CLIC — Activité n°2)

Application mobile **Flutter (Material 3)** réalisée dans le cadre de l'activité n°2 du cours *Développement Mobile niveau approfondi* (D-CLIC).

Elle permet à l'utilisateur :
- d'ajouter un endroit favori avec un **nom**, une **photo prise avec la caméra** et sa **localisation GPS** (optionnelle) ;
- d'afficher l'adresse lisible et une mini-carte **Google Maps** lors de l'ajout ;
- de consulter la **liste** de ses endroits enregistrés (les plus récents en tête) ;
- d'ouvrir la page de **détails** d'un endroit avec sa photo, son adresse et la carte Google Maps si des coordonnées GPS sont enregistrées.

L'ensemble du code source dans `lib/` est **entièrement commenté en français** de manière pédagogique (en-têtes de fichiers, imports, classes, attributs, méthodes, widgets et concepts clés : Riverpod, `uuid`, `setState`, callbacks, `dispose`, permissions GPS, géocodage et navigation).

---

## Packages utilisés

| Package | Rôle |
| --- | --- |
| `uuid` | Génère des identifiants uniques aléatoires (UUID v4) pour chaque `Endroit`. |
| `flutter_riverpod` | Gère l'état global de la liste des endroits avec l'API Riverpod (`Notifier` et `NotifierProvider`, en remplacement de `StateNotifier`). |
| `image_picker` | Ouvre la caméra de l'appareil pour prendre une photo (redimensionnée à `maxWidth: 600`). |
| `google_maps_flutter` | Affiche les cartes interactives Google Maps avec marqueurs (`Marker`). |
| `geolocator` | Vérifie l'activation du GPS, gère les permissions et récupère la position GPS actuelle. |
| `geocoding` | Convertit les coordonnées GPS (`latitude`, `longitude`) en adresse lisible (géocodage inverse). |

> **Remarques importantes sur les versions installées :**
> - Ce projet utilise `geocoding` version `5.x`, où `placemarkFromCoordinates` est une méthode d'instance appelée via `Geocoding().placemarkFromCoordinates(...)`.
> - Ce projet a été généré avec Flutter `3.50.2`, qui remplace l'import déprécié `package:flutter/material.dart` par `package:material_ui/material_ui.dart` (inclus dans `pubspec.yaml`).

---

## Structure du projet

```text
endroits_favoris/
├── android/app/
│   ├── build.gradle.kts                 # Configuration Android (minSdk = 24)
│   └── src/main/AndroidManifest.xml     # Clé API Google Maps + permissions GPS/Internet
├── lib/
│   ├── main.dart                        # Point d'entrée (ProviderScope + MonApplication)
│   ├── modele/
│   │   └── endroit.dart                 # Modèle de données Endroit + getter aLocalisation
│   ├── providers/
│   │   └── endroits_provider.dart       # EndroitsNotifier et endroitsProvider
│   ├── vue/
│   │   ├── ajout_endroit.dart           # Formulaire d'ajout d'un nouvel endroit
│   │   ├── endroit_detail.dart          # Page de détails (photo, infos et carte)
│   │   └── endroits_interface.dart      # Écran principal (liste + bouton +)
│   └── widgets/
│       ├── endroits_list.dart           # Liste dynamique ou message si vide
│       ├── image_prise.dart             # Capture photo avec la caméra et aperçu
│       └── localisation_prise.dart      # Récupération GPS, géocodage et mini-carte
├── test/
│   └── widget_test.dart                 # Tests unitaires et widget de base
├── pubspec.yaml                         # Dépendances et métadonnées Flutter
└── README.md                            # Documentation du projet
```

---

## Obtenir et configurer la clé API Google Maps

Sans clé API valide, l'application plantera dès que le widget `GoogleMap` tentera de s'afficher sur Android. Aucune vraie clé n'est incluse dans ce dépôt : le texte `VOTRE_CLE_API_ICI` est utilisé comme espace réservé.

### 1. Créer la clé sur Google Cloud Console
1. Rendez-vous sur https://console.cloud.google.com et connectez-vous avec votre compte Google.
2. Cliquez sur **Select a project** → **New Project**, puis créez un nouveau projet.
3. Allez dans **APIs & Services** → **Library**.
4. Recherchez **Maps SDK for Android** et cliquez sur **Enable** (Activer).
5. Allez dans **APIs & Services** → **Credentials**.
6. Cliquez sur **+ Create Credentials** → **API Key**.
7. Copiez la clé générée *(recommandation sécurité : restreignez ensuite cette clé à l'API « Maps SDK for Android » et à votre application Android)*.

### 2. Ajouter la clé dans AndroidManifest.xml
Ouvrez `android/app/src/main/AndroidManifest.xml` et remplacez `VOTRE_CLE_API_ICI` par votre vraie clé :

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="VOTRE_CLE_API_ICI"/>
```

Les permissions suivantes sont déjà configurées avant la balise `</manifest>` :
- `android.permission.ACCESS_FINE_LOCATION`
- `android.permission.ACCESS_COARSE_LOCATION`
- `android.permission.INTERNET`

La version minimale Android (`minSdk = 24`) est déjà définie dans `android/app/build.gradle.kts` pour assurer la compatibilité avec `google_maps_flutter` et `geolocator`.

---

## Lancer l'application

Depuis le dossier `endroits_favoris/` :

```bash
flutter clean
flutter pub get
flutter run
```

Pour vérifier la qualité du code et exécuter les tests automatisés :

```bash
flutter analyze
flutter test
```

---

## Tester la localisation GPS

### Sur émulateur Android
L'émulateur ne dispose pas d'une position GPS réelle :
1. Ouvrez les **Extended Controls** de l'émulateur (icône `...` dans la barre d'outils latérale).
2. Allez dans **Location**.
3. Recherchez une ville (ex. : *Paris* ou *Cotonou*) dans la barre de recherche.
4. Cliquez sur **Set Location** pour appliquer les coordonnées.
5. Dans l'application, appuyez sur **Obtenir ma localisation**.

### Sur un vrai téléphone Android
1. Activez la **Localisation (GPS)** dans les paramètres du téléphone et assurez-vous d'avoir une connexion Internet (pour les tuiles Google Maps et le géocodage inverse).
2. Lancez l'application avec `flutter run`.
3. Appuyez sur **Obtenir ma localisation** et acceptez la demande d'autorisation de localisation.

---

## Scénarios de test manuels

- [ ] **Démarrage (liste vide)** : l'écran affiche le titre *« Mes endroits préférés »*, le bouton `+` et le message *« Aucun endroit ajouté pour le moment »*.
- [ ] **Validation sans nom** : ouvrir le formulaire (`+`), laisser le nom vide et appuyer sur *« Enregistrer l'endroit »* → un `SnackBar` d'erreur s'affiche.
- [ ] **Validation sans photo** : saisir un nom sans prendre de photo et appuyer sur *« Enregistrer l'endroit »* → un `SnackBar` d'erreur s'affiche.
- [ ] **Prise et reprise de photo** : appuyer sur *« Prendre une photo »*, valider une photo (l'aperçu s'affiche), puis appuyer sur l'aperçu pour reprendre une nouvelle photo.
- [ ] **Ajout avec photo et SANS localisation** : saisir un nom, prendre une photo, ne pas cliquer sur *« Obtenir ma localisation »*, enregistrer → retour à la liste avec le nouvel endroit en tête (vignette + nom, sans adresse).
- [ ] **Ajout avec photo ET AVEC localisation** : saisir un nom, prendre une photo, obtenir la localisation (indicateur de chargement → mini-carte avec marqueur + adresse), enregistrer → le nouvel endroit apparaît en tête de la liste avec son adresse en sous-titre.
- [ ] **Refus de permission GPS / GPS désactivé** : désactiver la localisation ou refuser la permission → un message clair s'affiche dans un `SnackBar` sans planter l'application.
- [ ] **Détail SANS carte** : depuis la liste, toucher un endroit enregistré sans localisation → la photo pleine largeur (250 px) et le nom s'affichent ; aucune adresse ni carte `GoogleMap` n'est affichée.
- [ ] **Détail AVEC carte** : depuis la liste, toucher un endroit enregistré avec localisation → la photo pleine largeur (250 px), le nom, l'adresse et la carte `GoogleMap` centrée avec son marqueur (`Marker`) s'affichent dans l'espace restant.
