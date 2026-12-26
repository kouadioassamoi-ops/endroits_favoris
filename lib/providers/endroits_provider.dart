// Fichier : lib/providers/endroits_provider.dart
// Rôle : centralise la gestion d'état global de la liste des endroits favoris
// grâce à Riverpod v2 (`Notifier` et `NotifierProvider`). Tout l'écran
// principal et le formulaire d'ajout partagent ainsi la même liste.

import 'dart:io'; // Fournit la classe File pour recevoir la photo d'un nouvel endroit.

import 'package:flutter_riverpod/flutter_riverpod.dart'; // Package Riverpod : gestion d'état globale réactive.

import '../modele/endroit.dart'; // Modèle Endroit manipulé par la liste d'état.

/// Gestionnaire d'état (Notifier) de la liste des endroits favoris.
///
/// Cette classe étend [Notifier] (avec un état de type `List<Endroit>`), qui
/// est l'API recommandée par Riverpod v2 en remplacement de l'ancien
/// `StateNotifier` (désormais déprécié). Elle regroupe la valeur initiale de
/// la liste et les méthodes autorisées pour la modifier.
class EndroitsNotifier extends Notifier<List<Endroit>> {
  /// Méthode obligatoire de [Notifier] : elle définit l'état initial du provider.
  ///
  /// Contrairement à un constructeur classique, Riverpod appelle automatiquement
  /// `build()` lors de la première lecture du provider.
  /// Retourne une liste vide `[]`, car aucun endroit n'est encore enregistré au démarrage.
  @override
  List<Endroit> build() {
    return [];
  }

  /// Crée un nouvel [Endroit] et l'ajoute **en tête** de la liste.
  ///
  /// Paramètres :
  /// - [nom] : nom saisi par l'utilisateur ;
  /// - [image] : photo capturée avec la caméra ;
  /// - [latitude], [longitude], [adresse] : données de localisation optionnelles.
  ///
  /// Ne retourne rien (`void`), mais met à jour l'état partagé [state].
  void ajouterEndroit(
    String nom,
    File image, {
    double? latitude,
    double? longitude,
    String? adresse,
  }) {
    // Instanciation du modèle : son identifiant UUID v4 est généré automatiquement.
    final nouvelEndroit = Endroit(
      nom: nom,
      image: image,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
    );

    // IMPORTANT (immutabilité Riverpod) : on ne fait PAS `state.add(...)`, car
    // modifier la liste existante en place ne prévient pas les widgets à l'écoute.
    // On réaffecte une NOUVELLE liste à `state` grâce à l'opérateur spread `...` :
    // Riverpod détecte le changement et reconstruit automatiquement l'interface.
    // Le nouvel endroit est placé en premier pour apparaître en haut de la liste.
    state = [nouvelEndroit, ...state];
  }

  /// Supprime de la liste l'endroit dont l'identifiant correspond à [id].
  ///
  /// Paramètre :
  /// - [id] : identifiant unique (UUID v4) de l'endroit à retirer.
  ///
  /// Ne retourne rien (`void`), mais réaffecte [state] avec la liste filtrée.
  void supprimerEndroit(String id) {
    // `where` conserve tous les endroits sauf celui qui possède l'identifiant donné,
    // puis `toList()` crée une nouvelle liste. La réaffectation à `state` notifie
    // tous les widgets qui écoutent ce provider.
    state = state.where((endroit) => endroit.id != id).toList();
  }
}

/// Provider global exposant la liste des endroits à toute l'application.
///
/// [NotifierProvider] relie deux types :
/// - `EndroitsNotifier` : la classe contenant la logique de modification ;
/// - `List<Endroit>` : le type de données lu par les widgets.
/// `EndroitsNotifier.new` passe la référence du constructeur à Riverpod pour
/// qu'il instancie le notifier au moment où l'application en a besoin.
final endroitsProvider = NotifierProvider<EndroitsNotifier, List<Endroit>>(
  EndroitsNotifier.new,
);
