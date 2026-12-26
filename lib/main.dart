// Fichier : lib/main.dart
// Rôle : point d'entrée de l'application Flutter. Il initialise Riverpod avec
// `ProviderScope`, configure le thème Material 3 et lance l'écran d'accueil
// `EndroitsInterface`.

import 'package:material_ui/material_ui.dart'; // Widgets Material 3 (import moderne de Flutter 3.47+).
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Package Riverpod : fournit ProviderScope.

import 'vue/endroits_interface.dart'; // Écran principal affiché au démarrage de l'application.

/// Fonction principale appelée automatiquement au lancement de l'application.
///
/// Ne retourne rien (`void`). Elle enveloppe obligatoirement [MonApplication]
/// dans un [ProviderScope] : ce widget crée le conteneur qui stocke l'état de
/// tous les providers Riverpod (`endroitsProvider`, etc.) et les rend
/// accessibles à n'importe quel écran de l'application.
void main() {
  runApp(const ProviderScope(child: MonApplication()));
}

/// Widget racine de l'application « Gestion d'endroits favoris ».
///
/// Il étend [StatelessWidget] car la configuration globale de l'application
/// (titre, thème Material 3 et écran d'accueil) ne change pas pendant l'exécution.
class MonApplication extends StatelessWidget {
  /// Constructeur de [MonApplication].
  const MonApplication({super.key});

  /// Construit le widget [MaterialApp] qui englobe tous les écrans de l'app.
  @override
  Widget build(BuildContext context) {
    // MaterialApp fournit la navigation (Navigator), le thème visuel global
    // et la prise en charge des composants Material Design 3.
    return MaterialApp(
      title: 'Mes endroits préférés',
      // Masque le bandeau « DEBUG » dans le coin supérieur droit.
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Active les composants et styles modernes de Material Design 3.
        useMaterial3: true,
        // Génère automatiquement une palette cohérente à partir d'une couleur de base.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      // Premier écran affiché à l'ouverture de l'application.
      home: const EndroitsInterface(),
    );
  }
}
