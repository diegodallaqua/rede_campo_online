import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:rede_campo_online/core/models/organizations.dart';
import 'package:rede_campo_online/core/ui/forms/organization_field.dart';

import '../../../../support/fake_api.dart';

http.Response _respond(http.Request request) {
  if (request.url.path == '/states/') {
    return pageResponse(request, [
      {'id': 1, 'name': 'Acre'},
      {'id': 16, 'name': 'Paraná'},
    ]);
  }
  final isParana = request.url.queryParameters['state_id'] == '16';
  return pageResponse(request, [
    {
      'id': isParana ? 160 : 10,
      'name': isParana ? 'Santa Helena' : 'Rio Branco',
      'state':
          isParana ? {'id': 16, 'name': 'Paraná'} : {'id': 1, 'name': 'Acre'},
    },
  ]);
}

/// Formulário mínimo com o campo de organização.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  Organizations? selected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: OrganizationField(
        organizations: [
          Organizations(id: 1, name: 'UTFPR'),
          Organizations(id: 2, name: 'IDR-Paraná'),
        ],
        selected: selected,
        onChanged: (value) => setState(() => selected = value),
      ),
    );
  }
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

/// Botão "Selecionar"/"Alterar" ao lado do rótulo de um campo.
Finder _action(String label) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Row)),
      matching: find.byWidgetPredicate((widget) => widget is TextButton),
    );

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Abre o diálogo do campo [label], escolhe [option] e confirma.
Future<void> _pick(WidgetTester tester, String label, String option) async {
  await _tap(tester, _action(label));
  await _tap(tester, find.text(option));
  await _tap(tester, find.text('Confirmar').last);
}

Organizations? _selected(WidgetTester tester) =>
    tester.state<_HostState>(find.byType(_Host)).selected;

void main() {
  Future<void> openDialog(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Seletor de imagens do sistema: sempre escolhe este arquivo.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/image_picker'),
      (_) async => 'logo.png',
    );
    await tester.pumpWidget(const MaterialApp(home: _Host()));
    await _tap(tester, find.text('Selecionar'));
  }

  Future<void> fillNew(WidgetTester tester, {required String name}) async {
    await tester.enterText(_field('Nome'), name);
    await _tap(tester, _action('Logo'));
    await _pick(tester, 'Estado', 'Paraná');
    await _pick(tester, 'Cidade', 'Santa Helena');
    await tester.enterText(_field('CEP'), '85892-000');
    await tester.enterText(_field('Rua'), 'Rua Cerejeira');
    await tester.enterText(_field('Número'), '661');
    await tester.enterText(_field('Bairro'), 'São Luiz');
  }

  testWidgets('returns a registered organization', (tester) async {
    await FakeApi(_respond).run(() async {
      await openDialog(tester);

      await _tap(tester, find.text('IDR-Paraná'));
      await _tap(tester, find.text('Confirmar'));

      expect(_selected(tester)?.id, 2);
      expect(find.text('IDR-Paraná'), findsOneWidget);
    });
  });

  testWidgets('returns a new organization with its address', (tester) async {
    await FakeApi(_respond).run(() async {
      await openDialog(tester);
      await _tap(tester, find.text('Nova'));
      expect(find.text('Cidade'), findsNothing);

      await fillNew(tester, name: 'Cooperativa Nova');
      await _tap(tester, find.text('Confirmar'));

      final organization = _selected(tester);
      expect(organization?.id, isNull);
      expect(organization?.name, 'Cooperativa Nova');
      expect(organization?.logo, isNull);
      expect(organization?.logoFile?.name, 'logo.png');
      expect(organization?.address?.toMap(), {
        'city_id': 160,
        'street': 'Rua Cerejeira',
        'neighborhood': 'São Luiz',
        'number': 661,
        'cep': '85892-000',
        'complement': '',
      });
    });
  });

  testWidgets('lists only the cities of the chosen state', (tester) async {
    await FakeApi(_respond).run(() async {
      await openDialog(tester);
      await _tap(tester, find.text('Nova'));

      await _pick(tester, 'Estado', 'Acre');
      await _tap(tester, _action('Cidade'));

      expect(find.text('Rio Branco'), findsOneWidget);
      expect(find.text('Santa Helena'), findsNothing);
    });
  });

  testWidgets('stays open and shows errors when invalid', (tester) async {
    await FakeApi(_respond).run(() async {
      await openDialog(tester);
      await _tap(tester, find.text('Nova'));
      await tester.enterText(_field('Nome'), 'utfpr');

      await _tap(tester, find.text('Confirmar'));

      expect(find.text('Revise os campos destacados.'), findsOneWidget);
      expect(find.text('Organização já cadastrada'), findsOneWidget);
      expect(find.text('Campo obrigatório'), findsWidgets);
      expect(_selected(tester), isNull);
    });
  });

  testWidgets('requires a logo, which can be removed', (tester) async {
    await FakeApi(_respond).run(() async {
      await openDialog(tester);
      await _tap(tester, find.text('Nova'));
      await fillNew(tester, name: 'Cooperativa Nova');

      await _tap(tester, find.byIcon(Icons.delete_outline_rounded));
      await _tap(tester, find.text('Confirmar'));

      expect(find.text('Nenhuma imagem selecionada'), findsOneWidget);
      expect(find.text('Campo obrigatório'), findsOneWidget);
      expect(_selected(tester), isNull);
    });
  });

  testWidgets('reopens an unsaved organization for editing', (tester) async {
    await FakeApi(_respond).run(() async {
      await openDialog(tester);
      await _tap(tester, find.text('Nova'));
      await fillNew(tester, name: 'Cooperativa Nova');
      await _tap(tester, find.text('Confirmar'));

      await _tap(tester, find.text('Alterar'));
      expect(find.text('logo.png'), findsOneWidget);
      expect(find.text('Santa Helena'), findsOneWidget);
      await tester.enterText(_field('Nome'), 'Cooperativa Corrigida');
      await _tap(tester, find.text('Confirmar'));

      expect(_selected(tester)?.name, 'Cooperativa Corrigida');
      expect(_selected(tester)?.logoFile?.name, 'logo.png');
      expect(_selected(tester)?.address?.street, 'Rua Cerejeira');
    });
  });
}
