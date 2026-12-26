import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'vue/endroits_interface.dart';

/// Point d'entrée principal de l'application Flutter.
///
/// Le widget racine [MonApplication] est obligatoirement encapsulé dans un
/// [ProviderScope] afin d'initialiser Riverpod v2 et de rendre tous les
/// providers accessibles dans l'ensemble de l'arbre de widgets.
void main() {
  runApp(
    const ProviderScope(
      child: MonApplication(),
    ),
  );
}

/// Widget racine de l'application « Gestion d'endroits favoris ».
///
/// Il configure Material 3, le thème de base et définit [EndroitsInterface]
/// comme écran d'accueil.
class MonApplication extends StatelessWidget {
  /// Constructeur de [MonApplication].
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mes endroits préférés',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
        ),
      ),
      home: const EndroitsInterface(),
    );
  }
}
