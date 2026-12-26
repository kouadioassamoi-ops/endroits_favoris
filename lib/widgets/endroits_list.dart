import 'package:material_ui/material_ui.dart';

import '../modele/endroit.dart';
import '../vue/endroit_detail.dart';

/// Widget sans état chargé d'afficher la liste des endroits favoris.
///
/// Il reçoit directement la liste [endroits] depuis le widget parent
/// (alimenté par le provider Riverpod) et ne gère aucun état interne.
class EndroitsList extends StatelessWidget {
  /// Liste des endroits favoris à afficher à l'écran.
  final List<Endroit> endroits;

  /// Constructeur du widget [EndroitsList].
  const EndroitsList({
    super.key,
    required this.endroits,
  });

  @override
  Widget build(BuildContext context) {
    // Cas où aucun endroit n'a encore été enregistré : affichage d'un message centré.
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

    // Liste déroulante construite dynamiquement à partir des données reçues.
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      itemCount: endroits.length,
      itemBuilder: (context, index) {
        final endroit = endroits[index];
        final aAdresse = endroit.adresse != null && endroit.adresse!.isNotEmpty;

        // Chaque endroit est présenté dans une Card contenant un ListTile.
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            // Vignette circulaire affichant la photo prise avec la caméra.
            leading: CircleAvatar(
              radius: 26,
              backgroundImage: FileImage(endroit.image),
            ),
            // Nom principal de l'endroit favori.
            title: Text(
              endroit.nom,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            // Adresse lisible affichée en sous-titre uniquement si elle est renseignée.
            subtitle: aAdresse
                ? Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14),
                      const SizedBox(width: 4),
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
            // Un appui ouvre la page de détails de l'endroit sélectionné.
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
