import '../../features/members/models/members.dart';
import '../../features/publications/models/publications.dart';
import 'contributor_roles.dart';
import 'external_author.dart';

class Contributors {
  Contributors({
    this.publication,
    this.member,
    this.contributor_role,
    this.external_author,
    this.order,
  });

  Publications? publication;
  Members? member;
  ContributorRoles? contributor_role;
  ExternalAuthors? external_author;
  int? order;

  @override
  String toString() {
    return 'Contributors{publication: $publication, member: $member, contributor_role: $contributor_role, external_author: $external_author, order: $order}';
  }

  factory Contributors.fromMap(Map<String, dynamic> map) {
    return Contributors(
      publication: map.containsKey('publication') && map['publication'] != null
          ? Publications.fromMap(map['publication'] ?? {})
          : null,
      member: map.containsKey('member') && map['member'] != null
          ? Members.fromMap(map['member'] ?? {})
          : null,
      contributor_role:
          map.containsKey('contributor_role') && map['contributor_role'] != null
              ? ContributorRoles.fromMap(map['contributor_role'] ?? {})
              : null,
      external_author:
          map.containsKey('external_author') && map['external_author'] != null
              ? ExternalAuthors.fromMap(map['external_author'] ?? {})
              : null,
      order: (map['author_order'] ?? 0) as int,
    );
  }

  /// Papel exibido ao público; autores externos levam o sufixo "Externo"
  /// (ex.: "Coorientador Externo").
  String? get displayRole =>
      roleLabelFor(contributor_role?.name, isExternal: external_author != null);

  static String? roleLabelFor(String? role, {required bool isExternal}) {
    final trimmed = role?.trim();
    final hasRole = trimmed != null && trimmed.isNotEmpty;
    if (!isExternal) return hasRole ? trimmed : null;
    return hasRole ? '$trimmed Externo' : 'Externo';
  }

  Map<String, dynamic> toMap() => {
        'publication_id': publication?.id,
        'member_id': member?.id,
        'contributor_role_id': contributor_role?.id,
        'external_author_id': external_author?.id,
        'author_order': order,
      };
}
