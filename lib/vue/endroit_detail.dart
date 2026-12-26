import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../modele/endroit.dart';

/// Page affichant le détail complet d'un endroit favori :
/// sa photo en grand format, son nom, son adresse (si disponible)
/// et sa position sur une carte Google Maps (si des coordonnées sont enregistrées).
class EndroitDetail extends StatelessWidget {
  /// Endroit favori dont on souhaite afficher les informations.
  final Endroit endroit;

  /// Constructeur de la page [EndroitDetail].
  const EndroitDetail({
    super.key,
    required this.endroit,
  });

  @override
  Widget build(BuildContext context) {
    final aAdresse = endroit.adresse != null && endroit.adresse!.isNotEmpty;

    return Scaffold(
      // Barre supérieure affichant le nom de l'endroit comme titre.
      appBar: AppBar(
        title: Text(endroit.nom),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Photo de l'endroit affichée en pleine largeur sur une hauteur fixe de 250 px.
          Image.file(
            endroit.image,
            width: double.infinity,
            height: 250,
            fit: BoxFit.cover,
          ),
          // Bloc affichant le nom et, uniquement si elle existe, l'adresse lisible.
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  endroit.nom,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (aAdresse) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          endroit.adresse!,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // La carte Google Maps est affichée UNIQUEMENT si l'endroit possède une localisation.
          if (endroit.aLocalisation)
            Expanded(
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(endroit.latitude!, endroit.longitude!),
                  zoom: 15,
                ),
                markers: {
                  Marker(
                    markerId: MarkerId(endroit.id),
                    position: LatLng(endroit.latitude!, endroit.longitude!),
                    infoWindow: InfoWindow(
                      title: endroit.nom,
                      snippet: endroit.adresse,
                    ),
                  ),
                },
              ),
            )
          else
            // Message discret lorsque l'endroit a été enregistré sans coordonnées GPS.
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Aucune localisation enregistrée pour cet endroit.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
