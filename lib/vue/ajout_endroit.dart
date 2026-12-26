import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/endroits_provider.dart';
import '../widgets/image_prise.dart';
import '../widgets/localisation_prise.dart';

/// Page de formulaire permettant à l'utilisateur d'ajouter un nouvel endroit favori.
///
/// Elle étend [ConsumerStatefulWidget] afin de combiner :
/// - un état local (nom saisi, photo capturée, coordonnées GPS et adresse) ;
/// - l'accès au provider Riverpod ([endroitsProvider]) pour enregistrer l'endroit.
class AjoutEndroit extends ConsumerStatefulWidget {
  /// Constructeur de la page [AjoutEndroit].
  const AjoutEndroit({super.key});

  @override
  ConsumerState<AjoutEndroit> createState() => _AjoutEndroitState();
}

/// État associé à la page [AjoutEndroit].
class _AjoutEndroitState extends ConsumerState<AjoutEndroit> {
  /// Contrôleur du champ de texte permettant de saisir le nom de l'endroit.
  final _nomController = TextEditingController();

  /// Photo reçue depuis le widget [ImagePrise].
  File? _imageSelectionnee;

  /// Latitude GPS reçue depuis le widget [LocalisationPrise].
  double? _latitude;

  /// Longitude GPS reçue depuis le widget [LocalisationPrise].
  double? _longitude;

  /// Adresse lisible reçue depuis le widget [LocalisationPrise].
  String? _adresse;

  /// Callback passé à [ImagePrise] pour stocker la photo sélectionnée.
  void _surPhotoSelectionnee(File image) {
    setState(() {
      _imageSelectionnee = image;
    });
  }

  /// Callback passé à [LocalisationPrise] pour stocker la position et l'adresse.
  void _surLocalisationSelectionnee(double lat, double lng, String adresse) {
    setState(() {
      _latitude = lat;
      _longitude = lng;
      _adresse = adresse;
    });
  }

  /// Valide les champs obligatoires (nom et photo), enregistre le nouvel endroit
  /// via [endroitsProvider], puis ferme la page pour revenir à la liste.
  void _enregistrerEndroit() {
    final nomSaisi = _nomController.text.trim();

    // Vérification du nom obligatoire.
    if (nomSaisi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir le nom de l’endroit.'),
        ),
      );
      return;
    }

    // Vérification de la photo obligatoire.
    if (_imageSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez prendre une photo de l’endroit.'),
        ),
      );
      return;
    }

    // Appel du Notifier Riverpod en lecture ponctuelle (`ref.read`) pour ajouter l'endroit.
    ref.read(endroitsProvider.notifier).ajouterEndroit(
          nomSaisi,
          _imageSelectionnee!,
          latitude: _latitude,
          longitude: _longitude,
          adresse: _adresse,
        );

    // Retour vers l'écran principal après l'enregistrement.
    Navigator.of(context).pop();
  }

  /// Libère les ressources du [TextEditingController] lorsque la page est fermée
  /// afin d'éviter toute fuite mémoire.
  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajout d'un nouvel endroit"),
      ),
      // SingleChildScrollView évite les débordements lorsque le clavier est affiché.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Champ de saisie du nom de l'endroit.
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
            // Widget dédié à la capture photo via la caméra.
            ImagePrise(onPhotoSelectionnee: _surPhotoSelectionnee),
            const SizedBox(height: 16),
            // Widget dédié à la géolocalisation GPS et à la mini-carte Google Maps.
            LocalisationPrise(
              onLocalisationSelectionnee: _surLocalisationSelectionnee,
            ),
            const SizedBox(height: 20),
            // Bouton principal de validation et d'enregistrement.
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
