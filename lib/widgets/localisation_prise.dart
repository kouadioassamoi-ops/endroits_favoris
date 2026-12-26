import 'package:material_ui/material_ui.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Widget avec état permettant de récupérer la position GPS de l'utilisateur
/// et de l'afficher sur une mini-carte Google Maps accompagnée de son adresse.
///
/// Il s'appuie sur :
/// - `geolocator` pour vérifier les permissions et obtenir la position GPS ;
/// - `geocoding` pour convertir les coordonnées en adresse lisible ;
/// - `google_maps_flutter` pour afficher la mini-carte et le marqueur.
class LocalisationPrise extends StatefulWidget {
  /// Fonction de rappel appelée dès que la localisation est récupérée avec succès.
  ///
  /// Elle transmet la latitude, la longitude et l'adresse lisible au widget parent.
  final void Function(double lat, double lng, String adresse)
      onLocalisationSelectionnee;

  /// Constructeur du widget [LocalisationPrise].
  const LocalisationPrise({
    super.key,
    required this.onLocalisationSelectionnee,
  });

  @override
  State<LocalisationPrise> createState() => _LocalisationPriseState();
}

/// État interne associé au widget [LocalisationPrise].
class _LocalisationPriseState extends State<LocalisationPrise> {
  /// Latitude GPS obtenue (`null` tant qu'aucune position n'est récupérée).
  double? _latitude;

  /// Longitude GPS obtenue (`null` tant qu'aucune position n'est récupérée).
  double? _longitude;

  /// Adresse lisible dérivée des coordonnées GPS (ex. : « Paris, France »).
  String? _adresse;

  /// Indique si une recherche de localisation est actuellement en cours.
  bool _chargement = false;

  /// Contrôleur optionnel de la mini-carte afin de recentrer la caméra
  /// si l'utilisateur actualise sa position.
  GoogleMapController? _mapController;

  /// Affiche un message informatif ou d'erreur en bas de l'écran via [SnackBar].
  void _afficherMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Construit une adresse courte et lisible (ex. : « Ville, Pays »)
  /// à partir d'un [Placemark] retourné par le service de géocodage.
  String _formaterAdresse(Placemark lieu, double lat, double lng) {
    final segments = <String>[
      if (lieu.locality != null && lieu.locality!.trim().isNotEmpty)
        lieu.locality!.trim(),
      if (lieu.country != null && lieu.country!.trim().isNotEmpty)
        lieu.country!.trim(),
    ];

    if (segments.isNotEmpty) {
      return segments.join(', ');
    }

    // Repli sur d'autres champs utiles si ville/pays ne sont pas renseignés.
    final repli = lieu.administrativeArea ?? lieu.name;
    if (repli != null && repli.trim().isNotEmpty) {
      return repli.trim();
    }

    // Dernier recours : affichage des coordonnées arrondies.
    return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  /// Vérifie le service GPS et les permissions, récupère la position actuelle,
  /// la convertit en adresse lisible puis notifie le widget parent.
  Future<void> _obtenirLocalisation() async {
    setState(() {
      _chargement = true;
    });

    try {
      // 1. Vérifie que le service de localisation (GPS) est activé sur l'appareil.
      final serviceActive = await Geolocator.isLocationServiceEnabled();
      if (!serviceActive) {
        _afficherMessage(
          'Le GPS est désactivé. Veuillez activer la localisation sur votre appareil.',
        );
        return;
      }

      // 2. Vérifie l'état actuel de la permission de localisation.
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        // Demande la permission à l'utilisateur si elle n'a pas encore été accordée.
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _afficherMessage(
            'Permission de localisation refusée. Impossible de récupérer votre position.',
          );
          return;
        }
      }

      // Cas où l'utilisateur a refusé définitivement l'accès à la localisation.
      if (permission == LocationPermission.deniedForever) {
        _afficherMessage(
          'Permission refusée définitivement. Activez-la dans les paramètres du téléphone.',
        );
        return;
      }

      // 3. Récupère les coordonnées GPS actuelles avec une précision élevée.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // 4. Convertit les coordonnées en adresse lisible via geocoding v5.
      // En cas d'échec réseau ou d'absence de géocodeur (ex. émulateur sans réseau),
      // on utilise les coordonnées brutes comme adresse de secours.
      var adresse =
          '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      try {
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
        // Le géocodage inverse peut échouer hors ligne : on conserve l'adresse de secours.
      }

      if (!mounted) {
        return;
      }

      // 5. Met à jour l'état local pour afficher la mini-carte et l'adresse.
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _adresse = adresse;
      });

      // Déplace la caméra si la mini-carte était déjà affichée (actualisation).
      await _mapController?.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(position.latitude, position.longitude),
        ),
      );

      // 6. Transmet la position et l'adresse au widget parent.
      widget.onLocalisationSelectionnee(
        position.latitude,
        position.longitude,
        adresse,
      );
    } catch (erreur) {
      _afficherMessage('Erreur lors de la localisation : $erreur');
    } finally {
      if (mounted) {
        setState(() {
          _chargement = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final couleurBordure = Theme.of(context).colorScheme.outlineVariant;
    final aPosition = _latitude != null && _longitude != null;

    Widget apercu;
    if (_chargement) {
      // Indicateur affiché pendant la récupération du signal GPS et du géocodage.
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

      // Mini-carte Google Maps affichant la position sélectionnée avec un marqueur.
      apercu = GoogleMap(
        initialCameraPosition: CameraPosition(
          target: positionCible,
          zoom: 15,
        ),
        onMapCreated: (controller) {
          _mapController = controller;
        },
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
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
      );
    } else {
      // État initial : invitation à récupérer la localisation GPS.
      apercu = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_on_outlined, size: 36),
          SizedBox(height: 8),
          Text('Aucune localisation sélectionnée'),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Zone d'aperçu à hauteur fixe contenant le chargement, la mini-carte ou le texte vide.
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
        // Affiche l'adresse lisible sous la carte dès qu'elle est disponible.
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
        // Bouton permettant de lancer ou d'actualiser la récupération de la position GPS.
        TextButton.icon(
          onPressed: _chargement ? null : _obtenirLocalisation,
          icon: Icon(aPosition ? Icons.refresh : Icons.my_location),
          label: Text(
            aPosition ? 'Actualiser ma localisation' : 'Obtenir ma localisation',
          ),
        ),
      ],
    );
  }
}
