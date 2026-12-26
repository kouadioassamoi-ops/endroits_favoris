// Fichier : lib/widgets/localisation_prise.dart
// Rôle : widget réutilisable chargé d'obtenir la position GPS de l'utilisateur,
// de la traduire en adresse lisible (géocodage inverse) et d'afficher une
// mini-carte Google Maps avec un marqueur dans le formulaire d'ajout.

import 'package:material_ui/material_ui.dart'; // Widgets Material 3 (import moderne de Flutter 3.47+).
import 'package:geocoding/geocoding.dart'; // Package geocoding : convertit les coordonnées GPS en adresse lisible.
import 'package:geolocator/geolocator.dart'; // Package geolocator : vérifie les permissions et récupère le GPS.
import 'package:google_maps_flutter/google_maps_flutter.dart'; // Package Google Maps : affiche la mini-carte et le marqueur.

/// Widget de récupération et d'aperçu de la localisation GPS.
///
/// Il étend [StatefulWidget] car son affichage évolue selon plusieurs états
/// locaux : attente (`_chargement`), absence de position ou mini-carte avec
/// les coordonnées et l'adresse récupérées.
class LocalisationPrise extends StatefulWidget {
  /// Fonction de rappel (callback) fournie par le widget parent (`AjoutEndroit`).
  ///
  /// Elle transmet la latitude (`lat`), la longitude (`lng`) et l'[adresse]
  /// lisible au parent dès que la géolocalisation réussit.
  final void Function(double lat, double lng, String adresse)
  onLocalisationSelectionnee;

  /// Constructeur de [LocalisationPrise].
  ///
  /// Paramètre :
  /// - [onLocalisationSelectionnee] : callback obligatoire appelé après récupération du GPS.
  const LocalisationPrise({
    super.key,
    required this.onLocalisationSelectionnee,
  });

  @override
  State<LocalisationPrise> createState() => _LocalisationPriseState();
}

/// Classe d'état associée à [LocalisationPrise].
class _LocalisationPriseState extends State<LocalisationPrise> {
  /// Latitude GPS récupérée.
  /// Nullable (`double?`) car aucune position n'est connue avant le clic utilisateur.
  double? _latitude;

  /// Longitude GPS récupérée.
  /// Nullable (`double?`) pour la même raison que [_latitude].
  double? _longitude;

  /// Adresse lisible issue du géocodage inverse (ex. : « Paris, France »).
  /// Nullable (`String?`) tant qu'aucune localisation n'a été obtenue.
  String? _adresse;

  /// Indique si la recherche GPS est en cours.
  /// Permet d'afficher un indicateur de chargement et de désactiver le bouton
  /// pour éviter les clics multiples simultanés.
  bool _chargement = false;

  /// Contrôleur natif de la mini-carte Google Maps.
  /// Nullable (`GoogleMapController?`) car la carte n'est créée qu'une fois la
  /// première position GPS disponible (callback `onMapCreated`).
  GoogleMapController? _mapController;

  /// Affiche un message temporaire en bas de l'écran via un [SnackBar].
  ///
  /// Paramètre :
  /// - [message] : texte informatif ou d'erreur destiné à l'utilisateur.
  void _afficherMessage(String message) {
    // Sécurité : n'utilise pas `context` si le widget a déjà quitté l'écran.
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Construit une adresse courte et lisible (ex. : « Ville, Pays ») à partir
  /// d'un objet [Placemark] renvoyé par le package `geocoding`.
  ///
  /// Paramètres :
  /// - [lieu] : résultat du géocodage inverse ;
  /// - [lat] et [lng] : coordonnées utilisées en secours si aucun nom de lieu n'existe.
  ///
  /// Retourne la chaîne d'adresse prête à être affichée.
  String _formaterAdresse(Placemark lieu, double lat, double lng) {
    // Ne conserve que la ville et le pays lorsqu'ils sont renseignés et non vides.
    final segments = <String>[
      if (lieu.locality != null && lieu.locality!.trim().isNotEmpty)
        lieu.locality!.trim(),
      if (lieu.country != null && lieu.country!.trim().isNotEmpty)
        lieu.country!.trim(),
    ];

    if (segments.isNotEmpty) {
      return segments.join(', ');
    }

    // Repli sur la région administrative ou le nom du lieu si la ville/le pays manquent.
    final repli = lieu.administrativeArea ?? lieu.name;
    if (repli != null && repli.trim().isNotEmpty) {
      return repli.trim();
    }

    // Dernier recours : affichage des coordonnées arrondies à 4 décimales.
    return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  /// Vérifie le GPS et les permissions, récupère la position actuelle,
  /// la convertit en adresse lisible, met à jour la mini-carte et notifie le parent.
  ///
  /// Ne retourne rien (`Future<void>`).
  Future<void> _obtenirLocalisation() async {
    // Active immédiatement l'indicateur de chargement avant les appels asynchrones.
    setState(() {
      _chargement = true;
    });

    try {
      // Étape 1 : vérifie que le service de localisation (GPS) est activé sur l'appareil.
      // Sans cela, aucune position ne peut être récupérée.
      final serviceActive = await Geolocator.isLocationServiceEnabled();
      if (!serviceActive) {
        _afficherMessage(
          'Le GPS est désactivé. Veuillez activer la localisation sur votre appareil.',
        );
        return;
      }

      // Étape 2 : vérifie la permission accordée à l'application par Android/iOS.
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        // Si la permission n'est pas encore accordée, on affiche la boîte de dialogue système.
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _afficherMessage(
            'Permission de localisation refusée. Impossible de récupérer votre position.',
          );
          return;
        }
      }

      // Si l'utilisateur a choisi « Ne plus demander », l'application ne peut plus
      // redemander la permission : il doit la réactiver manuellement dans les réglages.
      if (permission == LocationPermission.deniedForever) {
        _afficherMessage(
          'Permission refusée définitivement. Activez-la dans les paramètres du téléphone.',
        );
        return;
      }

      // Étape 3 : interroge le capteur GPS pour obtenir la position actuelle
      // avec une précision élevée (`LocationAccuracy.high`).
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Étape 4 : géocodage inverse (coordonnées GPS → adresse lisible).
      // On prépare d'abord les coordonnées en adresse de secours au cas où le
      // téléphone serait hors ligne ou que le service de géocodage échouerait.
      var adresse =
          '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      try {
        // `geocoding` v5 expose `placemarkFromCoordinates` sur une instance de `Geocoding`.
        final placemarks = await Geocoding().placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          adresse = _formaterAdresse(
            placemarks.first,
            position.latitude,
            position.longitude,
          );
        }
      } catch (_) {
        // En cas d'échec réseau ou d'émulateur sans géocodeur, on garde les coordonnées.
      }

      // Vérifie que le widget est toujours affiché avant de modifier son état.
      if (!mounted) {
        return;
      }

      // Étape 5 : `setState()` met à jour les variables locales et redessine
      // le widget pour afficher la mini-carte Google Maps et l'adresse.
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _adresse = adresse;
      });

      // Si la mini-carte existait déjà (cas d'une actualisation), on recentre
      // sa caméra vers les nouvelles coordonnées.
      await _mapController?.animateCamera(
        CameraUpdate.newLatLng(LatLng(position.latitude, position.longitude)),
      );

      // Étape 6 : appelle le callback pour transmettre la localisation au formulaire parent.
      widget.onLocalisationSelectionnee(
        position.latitude,
        position.longitude,
        adresse,
      );
    } catch (erreur) {
      _afficherMessage('Erreur lors de la localisation : $erreur');
    } finally {
      // Le bloc `finally` s'exécute même en cas de `return` anticipé ou d'erreur :
      // il garantit que l'indicateur de chargement s'arrête toujours.
      if (mounted) {
        setState(() {
          _chargement = false;
        });
      }
    }
  }

  /// Libère le contrôleur natif de la carte lorsque le widget est détruit,
  /// afin d'éviter toute fuite mémoire côté plateforme Android/iOS.
  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  /// Construit l'aperçu (chargement, mini-carte Google Maps ou état vide),
  /// l'adresse éventuelle et le bouton d'obtention/actualisation de la position.
  @override
  Widget build(BuildContext context) {
    final couleurBordure = Theme.of(context).colorScheme.outlineVariant;
    final aPosition = _latitude != null && _longitude != null;

    Widget apercu;
    if (_chargement) {
      // Pendant la recherche GPS : indicateur rotatif + message d'attente.
      apercu = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text('Récupération de la localisation...'),
        ],
      );
    } else if (aPosition) {
      final positionCible = LatLng(_latitude!, _longitude!);

      // GoogleMap affiche la carte interactive centrée sur les coordonnées GPS.
      apercu = GoogleMap(
        initialCameraPosition: CameraPosition(target: positionCible, zoom: 15),
        // Enregistre le contrôleur dès que la carte native est prête.
        onMapCreated: (controller) {
          _mapController = controller;
        },
        // Marker place une épingle visible sur la position exacte de l'utilisateur.
        markers: {
          Marker(
            markerId: const MarkerId('position_selectionnee'),
            position: positionCible,
            infoWindow: InfoWindow(
              title: 'Position enregistrée',
              snippet: _adresse,
            ),
          ),
        },
        // Désactive les boutons superflus dans cette petite carte d'aperçu.
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
      );
    } else {
      // État initial avant toute récupération GPS.
      apercu = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_on_outlined, size: 36),
          SizedBox(height: 8),
          Text('Aucune localisation sélectionnée'),
        ],
      );
    }

    // Column empile verticalement la zone d'aperçu, l'adresse et le bouton.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Container de hauteur fixe (200 px) : indispensable dans un
        // SingleChildScrollView car GoogleMap a besoin d'une hauteur bornée.
        Container(
          height: 200,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(width: 1, color: couleurBordure),
            borderRadius: BorderRadius.circular(12),
          ),
          child: apercu,
        ),
        // Affiche la ligne d'adresse sous la carte uniquement si elle est disponible.
        if (_adresse != null && !_chargement) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.place,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 6),
              // Expanded évite un débordement horizontal si l'adresse est longue.
              Expanded(
                child: Text(
                  _adresse!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        // Bouton désactivé (`onPressed: null`) pendant le chargement pour éviter
        // de lancer deux requêtes GPS en parallèle.
        TextButton.icon(
          onPressed: _chargement ? null : _obtenirLocalisation,
          icon: Icon(aPosition ? Icons.refresh : Icons.my_location),
          label: Text(
            aPosition
                ? 'Actualiser ma localisation'
                : 'Obtenir ma localisation',
          ),
        ),
      ],
    );
  }
}
