import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rede_campo_online/core/models/states.dart';
import 'package:rede_campo_online/core/ui/widgets/dialogs/entity_picker_dialog.dart';

void main() {
  final items = [States(id: 1, name: 'Acre'), States(id: 16, name: 'Paraná')];

  /// Abre o diálogo e devolve o Future com o resultado.
  Future<Future<States?>> open(WidgetTester tester, {States? selected}) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final result = EntityPickerDialog.show<States>(
      context: tester.element(find.byType(Scaffold)),
      title: 'Estado',
      items: items,
      itemId: (state) => state.id,
      itemLabel: (state) => state.name ?? '-',
      selected: selected,
    );
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('preselects by id and returns the instance from the list',
      (tester) async {
    final result = await open(tester, selected: States(id: 16));

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(await result, same(items.last));
  });

  testWidgets('cannot confirm without a selection', (tester) async {
    final result = await open(tester);

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Estado'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(await result, isNull);
  });

  testWidgets('filters by label and tells when nothing matches',
      (tester) async {
    await open(tester);

    Future<void> search(String query) async {
      await tester.enterText(find.byType(TextField), query);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
    }

    await search('PARA');
    expect(find.text('Paraná'), findsOneWidget);
    expect(find.text('Acre'), findsNothing);

    await search('xyz');
    expect(find.text('Nenhum resultado encontrado'), findsOneWidget);
  });
}
