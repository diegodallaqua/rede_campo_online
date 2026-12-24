import '../global/constants/api_constants.dart';
import '../network/api_client.dart';
import '../models/states.dart';

class StatesRepository {
  final _api = const ApiClient();

  Future<List<States>> findAll() => _api.getList(
        statesURL,
        States.fromMap,
        query: {'take': 100},
        errorMessage: 'Erro ao buscar Estados',
      );
}
