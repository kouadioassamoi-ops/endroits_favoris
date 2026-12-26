import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modele/endroit.dart';

/// Notifier Riverpod v2 chargé de gérer l'état global de la liste des endroits favoris.
///
/// Il remplace l'ancien `StateNotifier` (déprécié) en utilisant l'API moderne
/// [Notifier] introduite par Riverpod v2.
class EndroitsNotifier extends Notifier<List<Endroit>> {
  /// Méthode obligatoire de [Notifier] qui définit l'état initial.
  ///
  /// Au démarrage de l'application, la liste des endroits favoris est vide.
  @override
  List<Endroit> build() {
    return [];
  }

  /// Crée un nouvel [Endroit] et l'insère EN TÊTE de la liste.
  ///
  /// Pour notifier Riverpod du changement et déclencher la reconstruction
  /// des widgets à l'écoute, on réaffecte toujours une nouvelle liste à [state]
  /// (principe d'immutabilité).
  void ajouterEndroit(
    String nom,
    File image, {
    double? latitude,
    double? longitude,
    String? adresse,
  }) {
    final nouvelEndroit = Endroit(
      nom: nom,
      image: image,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
    );

    // Ajout en tête de liste afin que l'endroit le plus récent apparaisse en premier.
    state = [nouvelEndroit, ...state];
  }

  /// Supprime de la liste l'endroit correspondant à l'identifiant [id].
  ///
  /// On filtre la liste courante avec `where` puis on réaffecte le résultat à [state]
  /// afin de conserver l'immutabilité et de rafraîchir l'interface.
  void supprimerEndroit(String id) {
    state = state.where((endroit) => endroit.id != id).toList();
  }
}

/// Provider global exposant la liste des endroits favoris à toute l'application.
///
/// Il associe [EndroitsNotifier] (la logique de gestion d'état) au type d'état
/// `List<Endroit>` grâce à [NotifierProvider].
final endroitsProvider = NotifierProvider<EndroitsNotifier, List<Endroit>>(
  EndroitsNotifier.new,
);
