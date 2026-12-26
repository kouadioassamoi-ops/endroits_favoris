import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:endroits_favoris/main.dart';
import 'package:endroits_favoris/modele/endroit.dart';
import 'package:endroits_favoris/providers/endroits_provider.dart';

void main() {
  testWidgets("Affiche l'état vide et le bouton d'ajout au démarrage", (
    WidgetTester tester,
  ) async {
    // Monte l'application encapsulée dans ProviderScope (requis par Riverpod).
    await tester.pumpWidget(
      const ProviderScope(
        child: MonApplication(),
      ),
    );

    // Vérifie le titre de l'AppBar, le message de liste vide et l'icône +.
    expect(find.text('Mes endroits préférés'), findsOneWidget);
    expect(find.text('Aucun endroit ajouté pour le moment'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  test('Endroit initialise un UUID unique et le getter aLocalisation', () {
    final fichierFactice = File('photo_test.jpg');
    final sansLocalisation = Endroit(
      nom: 'Lieu A',
      image: fichierFactice,
    );
    final avecLocalisation = Endroit(
      nom: 'Lieu B',
      image: fichierFactice,
      latitude: 48.8566,
      longitude: 2.3522,
      adresse: 'Paris, France',
    );

    expect(sansLocalisation.id, isNotEmpty);
    expect(avecLocalisation.id, isNotEmpty);
    expect(sansLocalisation.id, isNot(equals(avecLocalisation.id)));
    expect(sansLocalisation.aLocalisation, isFalse);
    expect(avecLocalisation.aLocalisation, isTrue);
  });

  test('EndroitsNotifier ajoute en tête et supprime par identifiant', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(endroitsProvider.notifier);
    final fichierFactice = File('photo_test.jpg');

    expect(container.read(endroitsProvider), isEmpty);

    notifier.ajouterEndroit('Premier', fichierFactice);
    notifier.ajouterEndroit(
      'Deuxième',
      fichierFactice,
      latitude: 6.3703,
      longitude: 2.3912,
      adresse: 'Cotonou, Bénin',
    );

    final liste = container.read(endroitsProvider);
    expect(liste.length, 2);
    // Le dernier endroit ajouté doit se trouver en tête de liste.
    expect(liste.first.nom, 'Deuxième');
    expect(liste.last.nom, 'Premier');

    // Suppression du premier élément de la liste.
    notifier.supprimerEndroit(liste.first.id);
    final listeApresSuppression = container.read(endroitsProvider);
    expect(listeApresSuppression.length, 1);
    expect(listeApresSuppression.first.nom, 'Premier');
  });
}
