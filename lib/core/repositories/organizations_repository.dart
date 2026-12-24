import '../global/constants/api_constants.dart';
import '../network/api_client.dart';
import '../models/organizations.dart';
import 'addresses_repository.dart';
import 'image_upload_repository.dart';

class OrganizationsRepository {
  final _api = const ApiClient();
  final _addressesRepository = AddressesRepository();
  final _imageUploadRepository = ImageUploadRepository();

  Future<List<Organizations>> findAll() => _api.getList(
        organizationsURL,
        Organizations.fromMap,
        query: {'take': 100},
        errorMessage: 'Erro ao buscar Organizações',
      );

  /// Cria a organização e, antes, o que a API exige pronto: a logo enviada e o
  /// endereço. Ambos ficam em [organization]: tentar de novo não os duplica.
  ///
  /// Sem id próprio ainda, a logo é enviada com o de quem cadastra ([userId]),
  /// como a foto de perfil.
  Future<Organizations> create(
    Organizations organization, {
    required int userId,
  }) async {
    const error = 'Erro ao criar Organização';

    final logoFile = organization.logoFile;
    if (organization.logo == null && logoFile != null) {
      final upload = await _imageUploadRepository.uploadImage(
        file: logoFile,
        entityType: 'organization',
        entityId: userId,
      );
      organization.logo = upload.bestUrl;
    }

    final address = organization.address;
    if (address != null && address.id == null) {
      address.id = (await _addressesRepository.create(address)).id;
    }

    final map = await _api.post(
      organizationsURL,
      organization.toMap(),
      errorMessage: error,
    );
    if (map == null) throw error;
    return Organizations.fromMap(map);
  }
}
