import 'package:image_picker/image_picker.dart';

import 'addresses.dart';

class Organizations {
  Organizations({
    this.id,
    this.address,
    this.name,
    this.logo,
    this.logoFile,
  });

  int? id;
  Addresses? address;
  String? name;
  String? logo;
  // Imagem escolhida, enviada ao criar. Só no cliente; fora de
  // [fromMap]/[toMap].
  XFile? logoFile;

  @override
  String toString() {
    return 'Organizations{id: $id, address: $address, name: $name, logo: $logo}';
  }

  factory Organizations.fromMap(Map<String, dynamic> map) {
    return Organizations(
      id: map['id'],
      address: map.containsKey('address') && map['address'] != null
          ? Addresses.fromMap(map['address'] ?? {})
          : null,
      name: (map['name'] ?? '') as String,
      logo: (map['logo'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {
        if (address?.id != null) 'address_id': address!.id,
        'name': name,
        'logo': logo,
      };
}
