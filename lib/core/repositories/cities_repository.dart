import '../global/constants/api_constants.dart';
import '../network/api_client.dart';
import '../models/cities.dart';

class CitiesRepository {
  final _api = const ApiClient();

  // Há estados com mais de 100 cidades (o limite de `take` da API).
  Future<List<Cities>> findByState(int stateId) => _api.getAllPages(
        citiesURL,
        Cities.fromMap,
        query: {'state_id': stateId},
        errorMessage: 'Erro ao buscar Cidades',
      );
}
