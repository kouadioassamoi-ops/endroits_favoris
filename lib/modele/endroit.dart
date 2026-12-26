import 'dart:io';

import 'package:uuid/uuid.dart';

/// Instance globale de [Uuid] utilisée pour générer un identifiant unique
/// (UUID v4 aléatoire) pour chaque nouvel [Endroit] créé.
const uuid = Uuid();

/// Modèle de données représentant un endroit favori enregistré par l'utilisateur.
///
/// Cette classe est immuable et ne gère aucun état : elle sert uniquement
/// à transporter les informations d'un endroit dans toute l'application.
class Endroit {
  /// Identifiant unique de l'endroit, généré automatiquement au format UUID v4.
  final String id;

  /// Nom de l'endroit saisi par l'utilisateur.
  final String nom;

  /// Fichier image correspondant à la photo prise avec la caméra de l'appareil.
  final File image;

  /// Latitude GPS optionnelle (nulle si l'utilisateur n'a pas enregistré sa position).
  final double? latitude;

  /// Longitude GPS optionnelle (nulle si l'utilisateur n'a pas enregistré sa position).
  final double? longitude;

  /// Adresse lisible obtenue par géocodage inverse (ex. : « Paris, France »).
  /// Elle est optionnelle et peut être nulle si aucune localisation n'est associée.
  final String? adresse;

  /// Constructeur principal d'[Endroit].
  ///
  /// L'attribut [id] est initialisé automatiquement grâce à la syntaxe
  /// d'initialisation Dart (`: id = uuid.v4()`).
  Endroit({
    required this.nom,
    required this.image,
    this.latitude,
    this.longitude,
    this.adresse,
  }) : id = uuid.v4();

  /// Indique si cet endroit possède des coordonnées GPS valides.
  ///
  /// Retourne `true` uniquement lorsque [latitude] et [longitude] sont non nulles.
  /// Ce getter permet notamment à la page de détails de décider d'afficher ou non la carte.
  bool get aLocalisation => latitude != null && longitude != null;
}
