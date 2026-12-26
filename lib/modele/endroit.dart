// Fichier : lib/modele/endroit.dart
// Rôle : définit le modèle de données `Endroit`, qui représente un lieu favori
// enregistré par l'utilisateur (identifiant unique, nom, photo et localisation
// GPS optionnelle). Il ne contient aucune logique d'interface ni d'état.

import 'dart:io'; // Fournit la classe File pour manipuler la photo stockée sur l'appareil.

import 'package:uuid/uuid.dart'; // Package uuid : génère des identifiants uniques aléatoires (UUID v4).

/// Instance globale de [Uuid] réutilisée à chaque création d'un [Endroit].
///
/// La déclarer en `const` hors de la classe évite de recréer un objet [Uuid]
/// à chaque instanciation d'[Endroit]. La méthode `uuid.v4()` génère une
/// chaîne aléatoire unique (ex. : `f47ac10b-58cc-4372-a567-0e02b2c3d479`),
/// ce qui garantit qu'aucun endroit n'aura le même identifiant.
const uuid = Uuid();

/// Modèle de données représentant un endroit favori enregistré par l'utilisateur.
///
/// C'est une classe Dart simple et **immuable** (tous ses attributs sont `final`) :
/// elle n'étend ni `StatelessWidget`, ni `StatefulWidget`, ni `Notifier`, car son
/// seul rôle est de structurer et transporter les données entre le provider et
/// les différents écrans de l'application.
class Endroit {
  /// Identifiant unique de l'endroit, généré automatiquement via `uuid.v4()`.
  /// Il sert notamment à supprimer précisément un endroit ou à identifier
  /// son marqueur (`MarkerId`) sur la carte Google Maps.
  final String id;

  /// Nom de l'endroit saisi par l'utilisateur dans le formulaire d'ajout.
  final String nom;

  /// Photo prise avec la caméra, stockée sous forme de fichier local ([File]).
  final File image;

  /// Latitude GPS de l'endroit.
  /// Elle est nullable (`double?`) car la localisation est facultative :
  /// l'utilisateur peut enregistrer un endroit sans activer le GPS.
  final double? latitude;

  /// Longitude GPS de l'endroit.
  /// Elle est nullable (`double?`) pour la même raison que [latitude].
  final double? longitude;

  /// Adresse lisible obtenue par géocodage inverse (ex. : « Paris, France »).
  /// Elle est nullable (`String?`) car elle n'existe que si une localisation
  /// GPS a été récupérée.
  final String? adresse;

  /// Constructeur principal de la classe [Endroit].
  ///
  /// Paramètres :
  /// - [nom] et [image] : obligatoires (`required`), car tout endroit doit avoir un nom et une photo.
  /// - [latitude], [longitude] et [adresse] : optionnels, donc peuvent valoir `null`.
  ///
  /// La syntaxe `: id = uuid.v4()` est une **liste d'initialisation Dart** :
  /// elle affecte automatiquement un UUID v4 unique à [id] dès la création de
  /// l'objet, sans que le code appelant n'ait besoin de le fournir.
  Endroit({
    required this.nom,
    required this.image,
    this.latitude,
    this.longitude,
    this.adresse,
  }) : id = uuid.v4();

  /// Getter calculé indiquant si cet endroit possède des coordonnées GPS valides.
  ///
  /// Retourne `true` uniquement si [latitude] ET [longitude] sont non nulles,
  /// `false` sinon. Il est utilisé par la page de détails (`EndroitDetail`)
  /// pour décider d'afficher ou non la carte Google Maps.
  bool get aLocalisation => latitude != null && longitude != null;
}
