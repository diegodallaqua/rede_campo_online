/// URL http(s) com host. Bloqueia esquemas como `javascript:` e `data:`.
bool isHttpUrl(String value) {
  final uri = Uri.tryParse(value.trim());
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

/// ISBN-10 ou ISBN-13, com ou sem hífens/espaços.
bool isIsbn(String value) => RegExp(r'^(\d{9}[\dXx]|\d{13})$')
    .hasMatch(value.replaceAll(RegExp(r'[\s-]'), ''));

/// CEP com 8 dígitos, com ou sem hífen.
bool isCep(String value) => RegExp(r'^\d{5}-?\d{3}$').hasMatch(value.trim());

/// Erro de um texto obrigatório de 2 a [max] caracteres, ou null se válido.
String? requiredTextError(String value, {required int max}) {
  final length = value.trim().length;
  if (length == 0) return 'Campo obrigatório';
  if (length < 2) return 'Mínimo de 2 caracteres';
  if (length > max) return 'Máximo de $max caracteres';
  return null;
}
