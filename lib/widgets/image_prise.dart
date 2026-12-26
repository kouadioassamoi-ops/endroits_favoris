// Fichier : lib/widgets/image_prise.dart
// Rôle : widget réutilisable permettant à l'utilisateur de prendre une photo
// avec la caméra de son appareil et d'en afficher l'aperçu dans le formulaire
// d'ajout d'un endroit.

import 'dart:io'; // Fournit la classe File pour convertir le chemin de l'image en fichier local.

import 'package:material_ui/material_ui.dart'; // Widgets Material 3 (import moderne de Flutter 3.47+).
import 'package:image_picker/image_picker.dart'; // Package image_picker : accès à la caméra native.

/// Widget de prise de photo avec la caméra.
///
/// Il étend [StatefulWidget] (et non `StatelessWidget`) car il possède un état
/// local qui change au fil du temps : la photo capturée [_photoSelectionnee]
/// est d'abord nulle, puis elle est remplacée lorsqu'une photo est prise,
/// ce qui oblige le widget à se redessiner.
class ImagePrise extends StatefulWidget {
  /// Fonction de rappel (callback) fournie par le widget parent (`AjoutEndroit`).
  ///
  /// Elle permet à ce widget enfant de **remonter** la photo capturée vers
  /// son parent dès que l'utilisateur valide une prise de vue.
  final void Function(File image) onPhotoSelectionnee;

  /// Constructeur de [ImagePrise].
  ///
  /// Paramètre :
  /// - [onPhotoSelectionnee] : callback obligatoire invoqué après la capture.
  const ImagePrise({super.key, required this.onPhotoSelectionnee});

  @override
  State<ImagePrise> createState() => _ImagePriseState();
}

/// Classe d'état associée à [ImagePrise].
///
/// C'est ici que sont stockées les données susceptibles de changer et la
/// méthode [_prendrePhoto] qui appelle [setState] pour actualiser l'affichage.
class _ImagePriseState extends State<ImagePrise> {
  /// Fichier image de la dernière photo prise avec la caméra.
  /// Il est nullable (`File?`) car aucune photo n'existe encore avant le
  /// premier clic sur « Prendre une photo ».
  File? _photoSelectionnee;

  /// Ouvre la caméra de manière asynchrone pour capturer une photo.
  ///
  /// Ne retourne rien (`Future<void>`). Si l'utilisateur prend une photo,
  /// celle-ci est convertie en [File], enregistrée via [setState] pour afficher
  /// son aperçu, puis transmise au widget parent via `widget.onPhotoSelectionnee`.
  Future<void> _prendrePhoto() async {
    // Crée l'instance permettant de dialoguer avec l'application caméra du téléphone.
    final imagePicker = ImagePicker();

    try {
      // `await` met la méthode en pause jusqu'à ce que l'utilisateur prenne la photo
      // ou annule. `maxWidth: 600` redimensionne l'image pour économiser la mémoire.
      final photoPrise = await imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 600,
      );

      // Si l'utilisateur a fermé la caméra sans prendre de photo, on s'arrête là.
      if (photoPrise == null) {
        return;
      }

      // Convertit l'objet `XFile` retourné par `image_picker` en `File` (dart:io).
      final fichierImage = File(photoPrise.path);

      // Après une opération `await`, le widget a pu être retiré de l'écran :
      // vérifier `mounted` évite un crash si l'utilisateur a quitté la page.
      if (!mounted) {
        return;
      }

      // `setState()` informe Flutter que `_photoSelectionnee` a changé et
      // déclenche un nouvel appel à `build()` pour afficher la photo capturée.
      setState(() {
        _photoSelectionnee = fichierImage;
      });

      // Appelle le callback pour envoyer la photo au formulaire parent (`AjoutEndroit`).
      widget.onPhotoSelectionnee(fichierImage);
    } catch (erreur) {
      // En cas d'indisponibilité de la caméra ou d'erreur matérielle, on avertit
      // l'utilisateur proprement au lieu de laisser l'application planter.
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Impossible d'ouvrir la caméra : $erreur")),
      );
    }
  }

  /// Construit l'interface : un bouton tant qu'aucune photo n'est prise,
  /// ou l'aperçu cliquable de la photo une fois capturée.
  @override
  Widget build(BuildContext context) {
    final couleurBordure = Theme.of(context).colorScheme.outlineVariant;

    // État par défaut (aucune photo) : bouton avec icône caméra.
    Widget contenu = TextButton.icon(
      onPressed: _prendrePhoto,
      icon: const Icon(Icons.camera_alt),
      label: const Text('Prendre une photo'),
    );

    if (_photoSelectionnee != null) {
      // GestureDetector rend la photo interactive : appuyer dessus rappelle
      // `_prendrePhoto` afin de permettre de reprendre et remplacer la photo.
      contenu = GestureDetector(
        onTap: _prendrePhoto,
        // Stack empile le bandeau d'aide par-dessus l'image.
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image.file affiche le fichier photo local en recouvrant tout le cadre.
            Image.file(
              _photoSelectionnee!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
            // Bandeau semi-transparent en bas indiquant que l'aperçu est cliquable.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.black54,
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 10,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt, color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Appuyez pour reprendre la photo',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Container de hauteur fixe qui dessine le cadre arrondi autour du bouton
    // ou de la photo, avec `Clip.antiAlias` pour couper les coins de l'image.
    return Container(
      height: 250,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: couleurBordure),
        borderRadius: BorderRadius.circular(12),
      ),
      child: contenu,
    );
  }
}
