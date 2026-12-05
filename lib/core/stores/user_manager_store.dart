import 'package:mobx/mobx.dart';

import '../models/auth_token.dart';
import '../repositories/token_repository.dart';

part 'user_manager_store.g.dart';

class UserManagerStore = UserManagerStoreBase with _$UserManagerStore;

abstract class UserManagerStoreBase with Store {
  static const _invalidCredentialsMessage =
      'E-mail ou senha incorretos. Confira os dados e tente novamente.';

  final _tokenRepository = TokenRepository();

  @readonly
  AuthResponse? _authData;

  @readonly
  bool _loading = false;

  @readonly
  String? _errorMessage;

  /// True enquanto o usuário possui sessão ativa com token válido.
  @computed
  bool get isLoggedIn => _authData != null;

  /// Atalhos para a UI responsiva.
  @computed
  String get userName => _authData?.user?.name ?? '';

  @computed
  String get userEmail => _authData?.user?.email ?? '';

  @computed
  int? get userId => _authData?.user?.id;

  @computed
  String get roleName => _authData?.user?.memberRole?.name ?? '';

  @computed
  String get organizationName => _authData?.user?.organization?.name ?? '';

  @action
  void setLoading(bool value) => _loading = value;

  @action
  void setError(String? message) => _errorMessage = message;

  /// Realiza o login e persiste o token.
  @action
  Future<bool> login(String email, String password) async {
    setLoading(true);
    _errorMessage = null;

    try {
      final result = await _tokenRepository.loginAPI(email, password);

      if (result != null) {
        _authData = result;
        setLoading(false);
        return true;
      }
      setError(_invalidCredentialsMessage);
    } catch (e) {
      setError(_invalidCredentialsMessage);
    } finally {
      setLoading(false);
    }
    return false;
  }

  /// Verifica se há um token válido salvo e restaura a sessão.
  @action
  Future<bool> checkSession() async {
    setLoading(true);

    bool valid = false;

    try {
      valid = await _tokenRepository.verifyToken();
      if (valid) {
        _authData = await _tokenRepository.getStoredAuthData();
        valid = _authData != null;
      }
    } catch (e) {
      setError('Erro ao recuperar Token de Login.');
    } finally {
      setLoading(false);
    }

    return valid;
  }

  /// Realiza o logout limpando estado e storage.
  @action
  Future<void> logout() async {
    setLoading(true);
    await _tokenRepository.exit();

    // Não deixa dados sensíveis em memória.
    _authData = null;
    setError(null);
    setLoading(false);
  }

  @action
  void clearError() => _errorMessage = null;
}
