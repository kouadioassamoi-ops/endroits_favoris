import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

/// Widget avec état permettant à l'utilisateur de prendre une photo avec la caméra.
///
/// Tant qu'aucune photo n'a été capturée, un bouton s'affiche.
/// Une fois la photo prise, son aperçu apparaît et un simple appui dessus
/// permet de reprendre une nouvelle photo.
class ImagePrise extends StatefulWidget {
  /// Fonction de rappel (callback) appelée dès qu'une photo est sélectionnée.
  ///
  /// Elle transmet le [File] capturé au widget parent (le formulaire d'ajout).
  final void Function(File image) onPhotoSelectionnee;

  /// Constructeur du widget [ImagePrise].
  const ImagePrise({
    super.key,
    required this.onPhotoSelectionnee,
  });

  @override
  State<ImagePrise> createState() => _ImagePriseState();
}

/// État interne associé au widget [ImagePrise].
class _ImagePriseState extends State<ImagePrise> {
  /// Photo actuellement prise avec la caméra (`null` avant la première capture).
  File? _photoSelectionnee;

  /// Ouvre la caméra de l'appareil de manière asynchrone pour prendre une photo.
  ///
  /// La largeur de l'image est limitée à 600 pixels afin de réduire la mémoire utilisée.
  /// Si l'utilisateur confirme la capture, le fichier est converti en [File],
  /// l'interface est mise à jour via [setState] et le callback parent est invoqué.
  Future<void> _prendrePhoto() async {
    final imagePicker = ImagePicker();

    try {
      final photoPrise = await imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 600,
      );

      // Si l'utilisateur a annulé la prise de vue, on interrompt la méthode.
      if (photoPrise == null) {
        return;
      }

      // Convertit le XFile retourné par image_picker en File dart:io.
      final fichierImage = File(photoPrise.path);

      // Vérifie que le widget est toujours monté avant d'appeler setState.
      if (!mounted) {
        return;
      }

      setState(() {
        _photoSelectionnee = fichierImage;
      });

      // Transmet la photo au widget parent.
      widget.onPhotoSelectionnee(fichierImage);
    } catch (erreur) {
      // Affiche un message clair si la caméra est indisponible ou refusée.
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Impossible d'ouvrir la caméra : $erreur"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final couleurBordure = Theme.of(context).colorScheme.outlineVariant;

    // Contenu affiché selon qu'une photo a déjà été prise ou non.
    Widget contenu = TextButton.icon(
      onPressed: _prendrePhoto,
      icon: const Icon(Icons.camera_alt),
      label: const Text('Prendre une photo'),
    );

    if (_photoSelectionnee != null) {
      // Un appui sur l'aperçu permet de relancer la caméra et remplacer la photo.
      contenu = GestureDetector(
        onTap: _prendrePhoto,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              _photoSelectionnee!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
            // Discret bandeau en bas pour indiquer qu'un appui reprend la photo.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.black54,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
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

    // Cadre de taille fixe offrant une zone visuelle cohérente dans le formulaire.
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
