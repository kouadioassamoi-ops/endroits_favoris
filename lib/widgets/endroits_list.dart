// Fichier : lib/widgets/endroits_list.dart
// Rôle : widget d'affichage chargé de présenter la liste des endroits favoris
// (ou un message d'état vide si aucun endroit n'a encore été ajouté) et de
// permettre la navigation vers la page de détails.

import 'package:material_ui/material_ui.dart'; // Widgets Material 3 (import moderne de Flutter 3.47+).

import '../modele/endroit.dart'; // Modèle Endroit typant la liste reçue.
import '../vue/endroit_detail.dart'; // Écran cible ouvert lorsqu'on touche un élément.

/// Widget affichant la liste déroulante des endroits favoris.
///
/// Il étend [StatelessWidget] car il ne possède aucun état propre : il se
/// contente d'afficher la liste [endroits] transmise par `EndroitsInterface`
/// (qui, elle, écoute le provider Riverpod).
class EndroitsList extends StatelessWidget {
  /// Liste immuable des endroits à afficher à l'écran.
  final List<Endroit> endroits;

  /// Constructeur de [EndroitsList].
  ///
  /// Paramètre :
  /// - [endroits] : liste obligatoire fournie par le widget parent.
  const EndroitsList({super.key, required this.endroits});

  /// Construit soit un écran d'état vide, soit une liste dynamique d'éléments.
  @override
  Widget build(BuildContext context) {
    // Si la liste est vide, on guide l'utilisateur avec une icône et un message centrés.
    if (endroits.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.place_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                'Aucun endroit ajouté pour le moment',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ListView.builder construit uniquement les éléments visibles à l'écran,
    // ce qui reste fluide même si l'utilisateur ajoute de nombreux endroits.
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      itemCount: endroits.length,
      itemBuilder: (context, index) {
        final endroit = endroits[index];
        final aAdresse = endroit.adresse != null && endroit.adresse!.isNotEmpty;

        // Card donne un aspect de fiche surélevée Material 3 autour de chaque ligne.
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          // ListTile structure proprement la vignette, le titre, le sous-titre et la flèche.
          child: ListTile(
            // CircleAvatar affiche un aperçu circulaire de la photo locale (`FileImage`).
            leading: CircleAvatar(
              radius: 26,
              backgroundImage: FileImage(endroit.image),
            ),
            // Nom principal de l'endroit.
            title: Text(
              endroit.nom,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            // Adresse affichée en sous-titre uniquement lorsqu'elle est renseignée.
            subtitle: aAdresse
                ? Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14),
                      const SizedBox(width: 4),
                      // Expanded + ellipsis évitent le débordement si l'adresse est très longue.
                      Expanded(
                        child: Text(
                          endroit.adresse!,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                : null,
            trailing: const Icon(Icons.chevron_right),
            // `Navigator.push` empile la page `EndroitDetail` au-dessus de la liste,
            // ce qui affiche automatiquement le bouton retour dans l'AppBar.
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => EndroitDetail(endroit: endroit),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
