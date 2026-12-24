import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:rede_campo_online/core/models/academic_work_types.dart';
import 'package:rede_campo_online/core/models/organizations.dart';
import 'package:rede_campo_online/features/admin/publications/models/publication_type.dart';
import 'package:rede_campo_online/features/admin/publications/stores/admin_create_publication_store.dart';
import 'package:rede_campo_online/features/publications/models/publications.dart';

import '../../../../support/fake_api.dart';
import '../../../../support/fixtures.dart';

/// Id devolvido ao criar em cada rota.
const _createdIds = {
  '/addresses/': 10,
  '/organizations/': 20,
  '/publications/': 40,
};

http.Response _respond(http.Request request) {
  if (request.method == 'GET') return pageResponse(request, const []);
  if (request.url.path == '/images/upload/') return uploadResponse();
  return createdResponse(request, _createdIds[request.url.path]);
}

AdminCreatePublicationStore _academicWorkStore() =>
    AdminCreatePublicationStore(Publications())
      ..setTitle('Solos do oeste do Paraná')
      ..setAbstract('Resumo')
      ..setPublicationDate(DateTime(2026, 1, 10))
      ..setPublicationType(PublicationType.academicWork)
      ..setNumberOfPages('80')
      ..setAcademicWorkType(AcademicWorkType(id: 2, name: 'Dissertação'))
      ..setDefenseDate(DateTime(2025, 12, 1));

void main() {
  setUpAll(() => setUpSession(userId: 9));

  group('AdminCreatePublicationStore organization', () {
    test('is required for an academic work, and a new one is accepted',
        () async {
      await FakeApi(_respond).run(() async {
        final store = _academicWorkStore();
        expect(store.organizationValid, isFalse);

        store.setOrganization(newOrganization());
        expect(store.isFormValid, isTrue);
      });
    });

    test('is fully created before the publication', () async {
      final api = FakeApi(_respond);

      await api.run(() async {
        final store = _academicWorkStore()..setOrganization(newOrganization());

        await store.createPublication();

        expect(store.error, isNull);
        expect(store.savedOrUpdatedOrDeleted, isTrue);
        expect(api.writes, [
          'POST /images/upload/',
          'POST /addresses/',
          'POST /organizations/',
          'POST /publications/',
          'POST /academic-works/',
        ]);
        expect(api.uploadFieldsOf('/images/upload/')['entityId'], '9');
        expect(api.bodyOf('/organizations/')['address_id'], 10);
        expect(api.bodyOf('/academic-works/')['organization_id'], 20);
      });
    });

    test('a failure creating it does not leave a publication behind', () async {
      var failing = true;
      final api = FakeApi((request) {
        if (failing && request.url.path == '/organizations/') {
          if (request.method == 'POST') {
            return jsonResponse({'message': 'Falhou'}, status: 500);
          }
        }
        return _respond(request);
      });

      await api.run(() async {
        final store = _academicWorkStore()..setOrganization(newOrganization());

        await store.createPublication();
        expect(store.error, 'Falhou');
        final attempt = [
          'POST /images/upload/',
          'POST /addresses/',
          'POST /organizations/',
        ];
        expect(api.writes, attempt);

        failing = false;
        await store.createPublication();
        expect(store.savedOrUpdatedOrDeleted, isTrue);
        expect(api.writes, [
          ...attempt,
          'POST /organizations/',
          'POST /publications/',
          'POST /academic-works/',
        ]);
      });
    });

    test('is not created when the type changes to one without it', () async {
      final api = FakeApi(_respond);

      await api.run(() async {
        final store = _academicWorkStore()
          ..setOrganization(newOrganization())
          ..setPublicationType(PublicationType.article)
          ..setJournalName('Revista Rural');

        await store.createPublication();

        expect(api.writes, ['POST /publications/', 'POST /articles/']);
      });
    });

    test('is created when editing, and a registered one is only linked',
        () async {
      final api = FakeApi(_respond);

      await api.run(() async {
        final store = AdminCreatePublicationStore(Publications(
          id: 7,
          title: 'Solos do oeste do Paraná',
          abstract: 'Resumo',
          publication_date: DateTime(2026, 1, 10),
          publication_type: 'academic_work',
          details: {
            'organization': {'id': 3, 'name': 'UTFPR'},
            'academic_work_type': {'id': 2, 'name': 'Dissertação'},
            'number_of_pages': 80,
            'defense_date': '2025-12-01',
          },
        ));

        await store.editPublication();
        expect(api.writes, ['PUT /publications/7', 'PUT /academic-works/7']);
        expect(api.bodyOf('/academic-works/7')['organization_id'], 3);

        api.requests.clear();
        store.setOrganization(newOrganization());
        await store.editPublication();
        expect(api.writes, [
          'POST /images/upload/',
          'POST /addresses/',
          'POST /organizations/',
          'PUT /publications/7',
          'PUT /academic-works/7',
        ]);
        expect(api.bodyOf('/academic-works/7')['organization_id'], 20);
      });
    });

    test('a registered one creates no address or organization', () async {
      final api = FakeApi(_respond);

      await api.run(() async {
        final store = _academicWorkStore()
          ..setOrganization(Organizations(id: 3, name: 'UTFPR'));

        await store.createPublication();

        expect(api.writes, ['POST /publications/', 'POST /academic-works/']);
      });
    });
  });
}
