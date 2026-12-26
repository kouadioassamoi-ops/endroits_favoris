// Fichier : lib/vue/endroits_interface.dart
// Rôle : écran d'accueil de l'application. Il écoute la liste globale des
// endroits favoris via Riverpod, l'affiche avec `EndroitsList` et propose
// un bouton (+) permettant d'ouvrir le formulaire d'ajout.

import 'package:material_ui/material_ui.dart'; // Widgets Material 3 (import moderne de Flutter 3.47+).
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Fournit ConsumerWidget et WidgetRef pour Riverpod.

import '../providers/endroits_provider.dart'; // Provider global contenant la liste des endroits.
import '../widgets/endroits_list.dart'; // Widget chargé d'afficher la liste ou l'état vide.
import 'ajout_endroit.dart'; // Page de formulaire ouverte par le bouton (+).

/// Écran principal de l'application « Mes endroits préférés ».
///
/// Il étend [ConsumerWidget] (équivalent Riverpod de `StatelessWidget`) car il
/// n'a **aucun état local** à gérer : il a seulement besoin d'un `WidgetRef ref`
/// dans [build] pour écouter [endroitsProvider].
class EndroitsInterface extends ConsumerWidget {
  /// Constructeur de [EndroitsInterface].
  const EndroitsInterface({super.key});

  /// Construit l'écran principal en écoutant les changements de [endroitsProvider].
  ///
  /// Paramètres :
  /// - [context] : position de ce widget dans l'arbre Flutter (utile pour la navigation) ;
  /// - [ref] : passerelle Riverpod permettant d'écouter ou de lire des providers.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `ref.watch` (contrairement à `ref.read`) abonne ce widget au provider :
    // à chaque ajout ou suppression dans `EndroitsNotifier`, Flutter rappelle
    // automatiquement `build()` et la liste affichée reste toujours à jour.
    final endroitsUtilisateur = ref.watch(endroitsProvider);

    // Scaffold structure l'écran avec une barre de titre en haut et un corps en dessous.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes endroits préférés'),
        actions: [
          // IconButton (+) ouvrant la page `AjoutEndroit` grâce à `Navigator.push`.
          // La nouvelle page est empilée au-dessus de l'écran d'accueil.
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AjoutEndroit()),
              );
            },
            tooltip: 'Ajouter un endroit',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      // Délègue le rendu de la liste (ou du message d'état vide) à `EndroitsList`.
      body: EndroitsList(endroits: endroitsUtilisateur),
    );
  }
}
