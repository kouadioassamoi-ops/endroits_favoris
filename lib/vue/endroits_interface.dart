import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/endroits_provider.dart';
import '../widgets/endroits_list.dart';
import 'ajout_endroit.dart';

/// Écran principal de l'application affichant la liste des endroits favoris.
///
/// Il étend [ConsumerWidget] car il n'a besoin d'aucun état local :
/// il se contente d'observer [endroitsProvider] via `ref.watch`.
class EndroitsInterface extends ConsumerWidget {
  /// Constructeur de l'écran [EndroitsInterface].
  const EndroitsInterface({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Écoute réactive du provider : dès qu'un endroit est ajouté ou supprimé,
    // ce widget est automatiquement reconstruit avec la nouvelle liste.
    final endroitsUtilisateur = ref.watch(endroitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes endroits préférés'),
        actions: [
          // Bouton (+) permettant d'ouvrir le formulaire d'ajout d'un nouvel endroit.
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AjoutEndroit(),
                ),
              );
            },
            tooltip: 'Ajouter un endroit',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      // Délègue l'affichage de la liste (ou de l'état vide) au widget EndroitsList.
      body: EndroitsList(endroits: endroitsUtilisateur),
    );
  }
}
