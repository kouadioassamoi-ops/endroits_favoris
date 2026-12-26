// Fichier : lib/vue/endroit_detail.dart
// Rôle : écran de consultation détaillé d'un endroit favori sélectionné dans
// la liste. Il affiche la photo en grand, le nom, l'adresse si elle existe
// et la carte Google Maps uniquement si des coordonnées GPS sont enregistrées.

import 'package:material_ui/material_ui.dart'; // Widgets Material 3 (import moderne de Flutter 3.47+).
import 'package:google_maps_flutter/google_maps_flutter.dart'; // Package Google Maps : affiche la carte et le marqueur.

import '../modele/endroit.dart'; // Modèle Endroit dont on affiche les informations.

/// Page de détails d'un endroit favori.
///
/// Elle étend [StatelessWidget] car toutes les informations à afficher sont
/// déjà connues et figées dans l'objet [endroit] reçu par le constructeur :
/// aucun état local ne doit être modifié sur cet écran.
class EndroitDetail extends StatelessWidget {
  /// Endroit favori transmis depuis `EndroitsList` lors de la navigation.
  final Endroit endroit;

  /// Constructeur de [EndroitDetail].
  ///
  /// Paramètre :
  /// - [endroit] : objet [Endroit] obligatoire à détailler.
  const EndroitDetail({super.key, required this.endroit});

  /// Construit la page de détails avec la photo, les textes et la carte conditionnelle.
  @override
  Widget build(BuildContext context) {
    final aAdresse = endroit.adresse != null && endroit.adresse!.isNotEmpty;

    // Scaffold structure la page avec sa barre supérieure et son contenu principal.
    return Scaffold(
      // AppBar affiche le nom de l'endroit et le bouton retour automatique.
      appBar: AppBar(title: Text(endroit.nom)),
      // Column organise verticalement : photo, informations texte, puis zone de carte.
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image.file affiche la photo enregistrée en pleine largeur (hauteur 250 px).
          Image.file(
            endroit.image,
            width: double.infinity,
            height: 250,
            fit: BoxFit.cover,
          ),
          // Padding ajoute des marges intérieures autour du nom et de l'adresse.
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  endroit.nom,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                // L'adresse est ajoutée dans l'interface uniquement si elle n'est pas vide.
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
                      // Expanded permet au texte de passer à la ligne au lieu de déborder.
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
          // Le getter `endroit.aLocalisation` vérifie que latitude et longitude sont
          // non nulles avant d'afficher GoogleMap (ce qui évite tout crash).
          if (endroit.aLocalisation)
            // Expanded donne à GoogleMap tout l'espace vertical restant de la Column,
            // condition indispensable car une carte ne peut pas avoir une hauteur infinie.
            Expanded(
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(endroit.latitude!, endroit.longitude!),
                  zoom: 15,
                ),
                // Marker positionne l'épingle aux coordonnées exactes de l'endroit.
                // Son `MarkerId` utilise l'UUID unique de l'endroit.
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
            // Message centré affiché lorsque l'endroit a été enregistré sans GPS.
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
