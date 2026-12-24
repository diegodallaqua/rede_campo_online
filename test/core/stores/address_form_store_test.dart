import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:rede_campo_online/core/models/addresses.dart';
import 'package:rede_campo_online/core/models/cities.dart';
import 'package:rede_campo_online/core/models/states.dart';
import 'package:rede_campo_online/core/stores/address_form_store.dart';

import '../../support/fake_api.dart';

final _acre = States(id: 1, name: 'Acre');
final _parana = States(id: 16, name: 'Paraná');

/// Cidades de um estado, no formato da API.
List<Map<String, Object>> _citiesOf(States state, int count) => [
      for (var i = 1; i <= count; i++)
        {
          'id': state.id! * 1000 + i,
          'name': '${state.name} $i',
          'state': {'id': state.id!, 'name': state.name!},
        },
    ];

http.Response _respond(http.Request request) {
  if (request.url.path == '/states/') {
    return pageResponse(request, [
      for (final state in [_acre, _parana])
        {'id': state.id!, 'name': state.name!},
    ]);
  }
  final stateId = request.url.queryParameters['state_id'];
  return pageResponse(
    request,
    stateId == '16' ? _citiesOf(_parana, 250) : _citiesOf(_acre, 2),
  );
}

void main() {
  group('AddressFormStore cities', () {
    test('loads states but no cities until a state is chosen', () async {
      final api = FakeApi(_respond);

      await api.run(() async {
        final store = AddressFormStore();
        await pumpEventQueue();

        expect(store.availableStates.map((s) => s.name), ['Acre', 'Paraná']);
        expect(store.availableCities, isEmpty);
        expect(api.requests.map((r) => r.url.path), ['/states/']);
      });
    });

    test('loads every page of the chosen state', () async {
      await FakeApi(_respond).run(() async {
        final store = AddressFormStore()..setState(_parana);
        expect(store.loadingCities, isTrue);
        await pumpEventQueue();

        expect(store.loadingCities, isFalse);
        expect(store.availableCities, hasLength(250));
        expect(
          store.availableCities.every((c) => c.state?.id == _parana.id),
          isTrue,
        );
      });
    });

    test('changing the state clears the city; confirming it again keeps it',
        () async {
      await FakeApi(_respond).run(() async {
        final store = AddressFormStore()..setState(_parana);
        await pumpEventQueue();
        store.setCity(store.availableCities.first);

        store.setState(_parana);
        await pumpEventQueue();
        expect(store.city?.name, 'Paraná 1');

        store.setState(_acre);
        expect(store.city, isNull);
        await pumpEventQueue();
        expect(store.availableCities.map((c) => c.name), ['Acre 1', 'Acre 2']);
      });
    });

    test('ignores a late response from the previous state', () async {
      final slowParana = Completer<void>();
      final api = FakeApi((request) async {
        if (request.url.queryParameters['state_id'] == '16') {
          await slowParana.future;
        }
        return _respond(request);
      });

      await api.run(() async {
        final store = AddressFormStore()..setState(_parana);
        await pumpEventQueue();
        store.setState(_acre);
        await pumpEventQueue();

        slowParana.complete();
        await pumpEventQueue();

        expect(store.availableCities.map((c) => c.name), ['Acre 1', 'Acre 2']);
        expect(store.loadingCities, isFalse);
      });
    });

    test('stops loading when the request fails', () async {
      final api = FakeApi((_) => jsonResponse({}, status: 500));

      await api.run(() async {
        final store = AddressFormStore()..setState(_parana);
        await pumpEventQueue();

        expect(store.loadingCities, isFalse);
        expect(store.availableCities, isEmpty);
      });
    });
  });

  group('AddressFormStore form', () {
    Addresses address() => Addresses(
          city: Cities(id: 16001, name: 'Paraná 1', state: _parana),
          street: 'Rua Cerejeira',
          neighborhood: 'São Luiz',
          number: 661,
          cep: '85892-000',
          complement: '',
        );

    test('hides errors until the first invalid submit', () async {
      await FakeApi(_respond).run(() async {
        final store = AddressFormStore();

        expect(store.isFormValid, isFalse);
        expect(store.stateError, isNull);

        store.invalidSendPressed();

        expect(store.stateError, 'Campo obrigatório');
        expect(store.cityError, 'Campo obrigatório');
        expect(store.cepError, 'Campo obrigatório');
        expect(store.streetError, 'Campo obrigatório');
        expect(store.numberError, 'Informe o número (0 se não houver)');
        expect(store.neighborhoodError, 'Campo obrigatório');
        expect(store.complementError, isNull);
      });
    });

    test('validates CEP and number formats', () async {
      await FakeApi(_respond).run(() async {
        final store = AddressFormStore(address());
        expect(store.isFormValid, isTrue);

        store.setCep('8589200');
        expect(store.cepValid, isFalse);
        store.setCep('85892000');
        expect(store.cepValid, isTrue);

        store.setNumber('12A');
        expect(store.numberValid, isFalse);
        store.setNumber('-1');
        expect(store.numberValid, isFalse);
        store.setNumber('0');
        expect(store.numberValid, isTrue);
      });
    });

    test('reopens filled and builds the edited address without an id',
        () async {
      await FakeApi(_respond).run(() async {
        final store = AddressFormStore(address()..id = 7);
        await pumpEventQueue();
        store.setStreet('  Rua Nova ');

        expect(store.availableCities, hasLength(250));
        final built = store.buildAddress();
        expect(built.id, isNull);
        expect(built.toMap(), {
          'city_id': 16001,
          'street': 'Rua Nova',
          'neighborhood': 'São Luiz',
          'number': 661,
          'cep': '85892-000',
          'complement': '',
        });
      });
    });
  });
}
