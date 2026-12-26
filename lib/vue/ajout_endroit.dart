// Fichier : lib/vue/ajout_endroit.dart
// Rôle : écran de formulaire permettant à l'utilisateur de saisir le nom d'un
// nouvel endroit, de prendre sa photo, d'enregistrer sa localisation GPS
// (facultative) puis d'ajouter cet endroit au provider Riverpod.

import 'dart:io'; // Fournit la classe File pour stocker la photo reçue de ImagePrise.

import 'package:material_ui/material_ui.dart'; // Widgets Material 3 (import moderne de Flutter 3.47+).
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Fournit ConsumerStatefulWidget et ref pour Riverpod.

import '../providers/endroits_provider.dart'; // Provider global dans lequel on ajoute le nouvel endroit.
import '../widgets/image_prise.dart'; // Widget enfant de prise de photo via la caméra.
import '../widgets/localisation_prise.dart'; // Widget enfant de géolocalisation et mini-carte.

/// Écran de création d'un nouvel endroit favori.
///
/// Il étend [ConsumerStatefulWidget] (équivalent Riverpod de `StatefulWidget`)
/// pour deux raisons complémentaires :
/// 1. il gère un **état local** (texte saisi, photo et coordonnées temporaires) ;
/// 2. il a besoin de l'objet **`ref`** de Riverpod pour appeler
///    `endroitsProvider.notifier.ajouterEndroit(...)` au moment de l'enregistrement.
class AjoutEndroit extends ConsumerStatefulWidget {
  /// Constructeur de la page [AjoutEndroit].
  const AjoutEndroit({super.key});

  @override
  ConsumerState<AjoutEndroit> createState() => _AjoutEndroitState();
}

/// État associé à [AjoutEndroit].
///
/// Il étend [ConsumerState], ce qui rend la variable `ref` directement accessible
/// dans toutes les méthodes de la classe (sans la passer en paramètre).
class _AjoutEndroitState extends ConsumerState<AjoutEndroit> {
  /// Contrôleur lié au champ de texte du nom : permet de lire sa valeur lors
  /// de la validation. Doit impérativement être libéré dans [dispose].
  final _nomController = TextEditingController();

  /// Photo reçue via le callback de [ImagePrise].
  /// Nullable (`File?`) tant que l'utilisateur n'a pas encore pris de photo.
  File? _imageSelectionnee;

  /// Latitude GPS reçue via le callback de [LocalisationPrise].
  /// Nullable (`double?`) car la localisation est facultative.
  double? _latitude;

  /// Longitude GPS reçue via le callback de [LocalisationPrise].
  /// Nullable (`double?`) pour la même raison que [_latitude].
  double? _longitude;

  /// Adresse lisible reçue via le callback de [LocalisationPrise].
  /// Nullable (`String?`) si aucune localisation n'est sélectionnée.
  String? _adresse;

  /// Callback transmis à [ImagePrise].
  ///
  /// Paramètre :
  /// - [image] : fichier photo capturé par le widget enfant.
  ///
  /// Appelle [setState] pour conserver la photo dans l'état du formulaire.
  void _surPhotoSelectionnee(File image) {
    setState(() {
      _imageSelectionnee = image;
    });
  }

  /// Callback transmis à [LocalisationPrise].
  ///
  /// Paramètres :
  /// - [lat] et [lng] : coordonnées GPS récupérées ;
  /// - [adresse] : adresse lisible correspondante.
  ///
  /// Appelle [setState] pour mémoriser la localisation dans l'état du formulaire.
  void _surLocalisationSelectionnee(double lat, double lng, String adresse) {
    setState(() {
      _latitude = lat;
      _longitude = lng;
      _adresse = adresse;
    });
  }

  /// Valide les champs obligatoires, ajoute l'endroit dans le provider global,
  /// puis ferme l'écran pour revenir à la liste.
  ///
  /// Ne retourne rien (`void`).
  void _enregistrerEndroit() {
    // `.trim()` supprime les espaces superflus au début et à la fin du nom.
    final nomSaisi = _nomController.text.trim();

    // Validation 1 : le nom est obligatoire.
    if (nomSaisi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez saisir le nom de l’endroit.')),
      );
      return;
    }

    // Validation 2 : la photo est obligatoire.
    if (_imageSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez prendre une photo de l’endroit.'),
        ),
      );
      return;
    }

    // Ici on utilise `ref.read` (et NON `ref.watch`) car on est dans un événement
    // ponctuel (un clic bouton) et non dans `build()` : on veut simplement exécuter
    // la méthode `ajouterEndroit` du notifier sans abonner ce widget aux changements.
    ref
        .read(endroitsProvider.notifier)
        .ajouterEndroit(
          nomSaisi,
          _imageSelectionnee!,
          latitude: _latitude,
          longitude: _longitude,
          adresse: _adresse,
        );

    // `Navigator.pop` retire cet écran de la pile de navigation pour ramener
    // l'utilisateur vers `EndroitsInterface`, déjà mis à jour grâce à `ref.watch`.
    Navigator.of(context).pop();
  }

  /// Libère les ressources du [_nomController] à la fermeture de la page.
  ///
  /// Un [TextEditingController] conserve des écouteurs internes en mémoire :
  /// appeler `dispose()` est indispensable pour éviter les fuites mémoire
  /// lorsque l'utilisateur quitte le formulaire.
  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  /// Construit la structure visuelle du formulaire d'ajout.
  @override
  Widget build(BuildContext context) {
    // Scaffold fournit la structure standard d'une page Material (AppBar + body).
    return Scaffold(
      appBar: AppBar(title: const Text("Ajout d'un nouvel endroit")),
      // SingleChildScrollView rend le formulaire défilable pour éviter tout
      // débordement à l'écran lorsque le clavier virtuel est ouvert.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        // Column empile verticalement le champ texte, la photo, la carte et le bouton.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Champ de saisie relié à `_nomController` pour récupérer le nom de l'endroit.
            TextField(
              controller: _nomController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: "Nom de l'endroit",
                hintText: 'Ex. : Tour Eiffel, Plage de Fidjrossè...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit_location_alt_outlined),
              ),
            ),
            const SizedBox(height: 16),
            // Widget caméra : renvoie la photo via `_surPhotoSelectionnee`.
            ImagePrise(onPhotoSelectionnee: _surPhotoSelectionnee),
            const SizedBox(height: 16),
            // Widget GPS + mini-carte : renvoie la position via `_surLocalisationSelectionnee`.
            LocalisationPrise(
              onLocalisationSelectionnee: _surLocalisationSelectionnee,
            ),
            const SizedBox(height: 20),
            // Bouton principal déclenchant la validation et l'enregistrement.
            ElevatedButton.icon(
              onPressed: _enregistrerEndroit,
              icon: const Icon(Icons.save),
              label: const Text("Enregistrer l'endroit"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
