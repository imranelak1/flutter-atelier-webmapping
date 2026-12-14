import 'package:exercice_map_simple/main.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Les cinq exercices sont accessibles sur téléphone sans charger de tuiles',
    (t) async {
      await t.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(const Atlas(tiles: false));
      expect(
        t.widget<FlutterMap>(find.byType(FlutterMap)).options.initialCenter,
        casa,
      );
      expect(find.byType(MarkerLayer), findsNothing);
      for (final count in [1, 3, 2, 1]) {
        await t.tap(find.byTooltip('Suivant'));
        await t.pumpAndSettle();
        expect(
          t.widget<MarkerLayer>(find.byType(MarkerLayer)).markers.length,
          count,
        );
        if (count == 3) {
          for (final label in ['Casa', 'Rabat', 'Marrakech']) {
            expect(find.text(label), findsOneWidget);
          }
        }
        if (count == 2) {
          await t.tap(find.bySemanticsLabel('Rabat'));
          await t.pumpAndSettle();
          expect(find.text('Ville sélectionnée · Rabat'), findsOneWidget);
        }
      }
      expect(find.byType(MosquePin), findsOneWidget);
      await t.tap(find.byTooltip('Recommencer'));
      await t.pumpAndSettle();
      expect(find.byType(MarkerLayer), findsNothing);
    },
  );
}
