import 'package:mobx/mobx.dart';

import '../models/addresses.dart';
import '../models/cities.dart';
import '../models/states.dart';
import '../repositories/cities_repository.dart';
import '../repositories/states_repository.dart';
import '../utils/validators.dart';

part 'address_form_store.g.dart';

/// Formulário de um novo endereço: estado, cidades desse estado e demais
/// campos.
class AddressFormStore = AddressFormStoreBase with _$AddressFormStore;

abstract class AddressFormStoreBase with Store {
  /// [address] preenche o formulário, para corrigir um endereço não salvo.
  AddressFormStoreBase([Addresses? address]) {
    _state = address?.city?.state;
    _city = address?.city;
    _cep = address?.cep ?? '';
    _street = address?.street ?? '';
    _number = address?.number?.toString() ?? '';
    _neighborhood = address?.neighborhood ?? '';
    _complement = address?.complement ?? '';
    loadStates();
    loadCities();
  }

  final _statesRepository = StatesRepository();
  final _citiesRepository = CitiesRepository();

  final availableStates = ObservableList<States>();
  final availableCities = ObservableList<Cities>();

  Future<void> loadStates() async {
    try {
      final states = await _statesRepository.findAll();
      runInAction(() {
        availableStates
          ..clear()
          ..addAll(states);
      });
    } catch (_) {}
  }

  @readonly
  bool _loadingCities = false;

  /// Carrega as cidades do estado selecionado.
  @action
  Future<void> loadCities() async {
    final state = _state;
    if (state == null) return;
    _loadingCities = true;

    var cities = <Cities>[];
    try {
      cities = await _citiesRepository.findByState(state.id!);
    } catch (_) {}

    // Estado trocado durante a busca: descarta a resposta antiga.
    if (_state != state) return;
    availableCities
      ..clear()
      ..addAll(cities);
    _loadingCities = false;
  }

  @readonly
  States? _state;

  // Mantém a cidade se o mesmo estado for confirmado de novo.
  @action
  void setState(States value) {
    _state = value;
    if (_city?.state?.id != value.id) _city = null;
    loadCities();
  }

  @computed
  bool get stateValid => _state != null;

  String? get stateError {
    if (!showErrors || stateValid) return null;
    return 'Campo obrigatório';
  }

  @readonly
  Cities? _city;

  @action
  void setCity(Cities value) => _city = value;

  @computed
  bool get cityValid => _city != null;

  String? get cityError {
    if (!showErrors || cityValid) return null;
    return 'Campo obrigatório';
  }

  @readonly
  String _cep = '';

  @action
  void setCep(String value) => _cep = value;

  @computed
  bool get cepValid => isCep(_cep);

  String? get cepError {
    if (!showErrors || cepValid) return null;
    if (_cep.trim().isEmpty) return 'Campo obrigatório';
    return 'Informe um CEP válido (00000-000)';
  }

  @readonly
  String _street = '';

  @action
  void setStreet(String value) => _street = value;

  @computed
  bool get streetValid => requiredTextError(_street, max: 150) == null;

  String? get streetError =>
      showErrors ? requiredTextError(_street, max: 150) : null;

  @readonly
  String _number = '';

  @action
  void setNumber(String value) => _number = value;

  @computed
  bool get numberValid {
    final number = int.tryParse(_number.trim());
    return number != null && number >= 0;
  }

  String? get numberError {
    if (!showErrors || numberValid) return null;
    return 'Informe o número (0 se não houver)';
  }

  @readonly
  String _neighborhood = '';

  @action
  void setNeighborhood(String value) => _neighborhood = value;

  @computed
  bool get neighborhoodValid =>
      requiredTextError(_neighborhood, max: 150) == null;

  String? get neighborhoodError =>
      showErrors ? requiredTextError(_neighborhood, max: 150) : null;

  @readonly
  String _complement = '';

  @action
  void setComplement(String value) => _complement = value;

  @computed
  bool get complementValid => _complement.trim().length <= 150;

  String? get complementError {
    if (!showErrors || complementValid) return null;
    return 'Máximo de 150 caracteres';
  }

  @observable
  bool showErrors = false;

  @action
  void invalidSendPressed() => showErrors = true;

  @computed
  bool get isFormValid =>
      stateValid &&
      cityValid &&
      cepValid &&
      streetValid &&
      numberValid &&
      neighborhoodValid &&
      complementValid;

  /// Endereço preenchido, ainda sem id. Exige [isFormValid].
  Addresses buildAddress() => Addresses(
        city: _city,
        street: _street.trim(),
        neighborhood: _neighborhood.trim(),
        number: int.parse(_number.trim()),
        cep: _cep.trim(),
        complement: _complement.trim(),
      );
}
