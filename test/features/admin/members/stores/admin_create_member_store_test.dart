import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:rede_campo_online/core/models/member_roles.dart';
import 'package:rede_campo_online/core/models/organizations.dart';
import 'package:rede_campo_online/features/admin/members/stores/admin_create_member_store.dart';
import 'package:rede_campo_online/features/members/models/members.dart';

import '../../../../support/fake_api.dart';
import '../../../../support/fixtures.dart';

/// Id devolvido ao criar em cada rota.
const _createdIds = {'/addresses/': 10, '/organizations/': 20, '/members/': 30};

http.Response _respond(http.Request request) {
  if (request.method == 'GET') return pageResponse(request, const []);
  if (request.url.path == '/images/upload/') return uploadResponse();
  return createdResponse(request, _createdIds[request.url.path]);
}

AdminCreateMemberStore _filledStore() => AdminCreateMemberStore(Members())
  ..setName('Ana')
  ..setEmail('ana@exemplo.org')
  ..setPassword('segredo1')
  ..setDescription('Pesquisadora')
  ..setMemberRole(MemberRoles(id: 1, name: 'Pesquisador'));

void main() {
  setUpAll(() => setUpSession(userId: 9));

  group('AdminCreateMemberStore organization', () {
    test('is required, and a new one without id is accepted', () async {
      await FakeApi(_respond).run(() async {
        final store = _filledStore();
        expect(store.isFormValid, isFalse);

        store.setOrganization(newOrganization());
        expect(store.isFormValid, isTrue);
      });
    });

    test('sends the logo, then creates address, organization and member',
        () async {
      final api = FakeApi(_respond);

      await api.run(() async {
        final store = _filledStore()..setOrganization(newOrganization());
        await pumpEventQueue();

        await store.createMember();

        expect(store.error, isNull);
        expect(store.savedOrUpdatedOrDeleted, isTrue);
        expect(api.writes, [
          'POST /images/upload/',
          'POST /addresses/',
          'POST /organizations/',
          'POST /members/',
        ]);
        expect(api.uploadFieldsOf('/images/upload/'), {
          'entityType': 'organization',
          'entityId': '9',
        });
        expect(api.bodyOf('/addresses/')['city_id'], 5);
        expect(api.bodyOf('/organizations/'), {
          'address_id': 10,
          'name': 'Cooperativa Nova',
          'logo': 'https://cdn.exemplo.org/large.webp',
        });
        expect(api.bodyOf('/members/')['organization_id'], 20);
      });
    });

    test('a registered organization creates only the member', () async {
      final api = FakeApi(_respond);

      await api.run(() async {
        final store = _filledStore()
          ..setOrganization(Organizations(id: 3, name: 'UTFPR'));

        await store.createMember();

        expect(api.writes, ['POST /members/']);
        expect(api.bodyOf('/members/')['organization_id'], 3);
      });
    });

    test('retrying after a failure does not duplicate what was created',
        () async {
      var failingPath = '/organizations/';
      final api = FakeApi((request) {
        if (request.method == 'POST' && request.url.path == failingPath) {
          return jsonResponse({'message': 'Falhou'}, status: 409);
        }
        return _respond(request);
      });

      await api.run(() async {
        final store = _filledStore()..setOrganization(newOrganization());
        await pumpEventQueue();

        await store.createMember();
        expect(store.error, 'Falhou');
        expect(store.savedOrUpdatedOrDeleted, isFalse);

        failingPath = '/members/';
        await store.createMember();
        expect(store.availableOrganizations.map((o) => o.id), [20]);

        failingPath = '';
        await store.createMember();
        expect(store.savedOrUpdatedOrDeleted, isTrue);

        expect(api.writes, [
          'POST /images/upload/',
          'POST /addresses/',
          'POST /organizations/',
          'POST /organizations/',
          'POST /members/',
          'POST /members/',
        ]);
      });
    });

    test('a failed logo upload creates nothing', () async {
      final api = FakeApi((request) => request.url.path == '/images/upload/'
          ? jsonResponse({'message': 'File too large'}, status: 413)
          : _respond(request));

      await api.run(() async {
        final store = _filledStore()..setOrganization(newOrganization());

        await store.createMember();

        expect(store.error, contains('upload da imagem'));
        expect(api.writes, ['POST /images/upload/']);
      });
    });
  });

  group('AdminCreateMemberStore password', () {
    /// Confere o erro de cada senha; null significa senha válida.
    Future<void> expectErrors(Members member, Map<String, String?> cases) =>
        FakeApi(_respond).run(() async {
          final store = AdminCreateMemberStore(member)..invalidSendPressed();

          cases.forEach((password, error) {
            store.setPassword(password);
            expect(store.passwordError, error, reason: '"$password"');
            expect(store.passwordValid, error == null, reason: '"$password"');
          });
        });

    test('must have from 8 to 100 characters', () async {
      await expectErrors(Members(), {
        '': 'Campo obrigatório',
        'a' * 7: 'Mínimo de 8 caracteres',
        'a' * 8: null,
        'a' * 100: null,
        'a' * 101: 'Máximo de 100 caracteres',
      });
    });

    test('ignores leading and trailing spaces when counting', () async {
      await expectErrors(Members(), {
        ' ' * 8: 'Mínimo de 8 caracteres',
        ' ${'a' * 7} ': 'Mínimo de 8 caracteres',
        ' ${'a' * 8} ': null,
        ' ${'a' * 100} ': null,
        'abc defg': null,
      });
    });

    test('is optional when editing, but validated if filled', () async {
      await expectErrors(Members(id: 1), {
        '': null,
        'a' * 7: 'Mínimo de 8 caracteres',
        'a' * 8: null,
      });
    });
  });
}
