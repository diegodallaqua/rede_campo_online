import '../../features/members/models/members.dart';

class AuthResponse {
  final String? token;
  final Members? user;

  AuthResponse({this.token, this.user});

  factory AuthResponse.fromMap(Map<String, dynamic> map) {
    return AuthResponse(
      token: map['token'] ?? '',
      user: map.containsKey('user') && map['user'] != null
          ? Members.fromMap(map['user'] ?? {})
          : null,
    );
  }

  /// Sessão salva no storage e relida por [fromMap]. `Members.toMap` é o corpo
  /// enviado à API, sem id nem o nome do papel; por isso entram aqui.
  Map<String, dynamic> toMap() => {
        'token': token,
        if (user != null)
          'user': {
            ...user!.toMap(),
            'id': user!.id,
            'member_role': user!.memberRole?.toMap(),
          },
      };

  @override
  String toString() => 'AuthResponse(user: $user)';
}
