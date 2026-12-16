import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/src/features/weather/application/providers.dart';
import 'package:weather_app/src/features/weather/presentation/city_search_box.dart';

void main() {
  Future<ProviderContainer> pumpSearchBox(WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: CitySearchBox())),
      ),
    );
    return container;
  }

  testWidgets('affiche la ville par défaut dans le champ', (tester) async {
    final container = await pumpSearchBox(tester);

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.controller?.text, 'London');
    expect(container.read(cityProvider), 'London');
  });

  testWidgets('le bouton search met à jour cityProvider', (tester) async {
    final container = await pumpSearchBox(tester);

    await tester.enterText(find.byType(TextField), 'Paris');
    await tester.tap(find.text('search'));
    await tester.pump();

    expect(container.read(cityProvider), 'Paris');
  });

  testWidgets('la validation au clavier met aussi à jour cityProvider', (
    tester,
  ) async {
    final container = await pumpSearchBox(tester);

    await tester.enterText(find.byType(TextField), 'Casablanca');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(container.read(cityProvider), 'Casablanca');
  });
}
