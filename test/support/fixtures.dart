import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:rede_campo_online/core/global/injection.dart';
import 'package:rede_campo_online/core/models/addresses.dart';
import 'package:rede_campo_online/core/models/cities.dart';
import 'package:rede_campo_online/core/models/organizations.dart';
import 'package:rede_campo_online/core/stores/user_manager_store.dart';

import 'fake_api.dart';

/// Registra as dependências com o usuário de id [userId] autenticado.
Future<void> setUpSession({required int userId}) async {
  setupDependencies();
  final session = {
    'token': 'token',
    'user': {'id': userId},
  };
  await FakeApi((_) => jsonResponse(session))
      .run(() => getIt<UserManagerStore>().login('ana@exemplo.org', 'senha'));
}

/// Organização ainda não salva, como o `OrganizationDialog` a devolve.
Organizations newOrganization() => Organizations(
      name: 'Cooperativa Nova',
      logoFile: XFile.fromData(Uint8List.fromList([1, 2, 3]), path: 'logo.png'),
      address: Addresses(
        city: Cities(id: 5, name: 'Santa Helena'),
        street: 'Rua Cerejeira',
        neighborhood: 'São Luiz',
        number: 661,
        cep: '85892000',
        complement: '',
      ),
    );
