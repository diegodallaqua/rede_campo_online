import 'package:flutter/material.dart';
import 'package:rede_campo_online/core/models/organizations.dart';
import 'package:rede_campo_online/core/ui/forms/selection_field.dart';
import 'package:rede_campo_online/core/ui/widgets/dialogs/organization_dialog.dart';

/// Organização dos formulários do painel: cadastrada ou nova, pelo
/// [OrganizationDialog]. A nova chega em [onChanged] sem id, para ser criada
/// ao salvar.
class OrganizationField extends StatelessWidget {
  const OrganizationField({
    super.key,
    required this.organizations,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  final List<Organizations> organizations;
  final Organizations? selected;
  final void Function(Organizations) onChanged;
  final String? errorText;

  Future<void> _openDialog(BuildContext context) async {
    final result = await OrganizationDialog.show(
      context: context,
      organizations: organizations,
      selected: selected,
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    return SelectionField(
      label: 'Organização',
      icon: Icons.apartment_outlined,
      value: selected?.name,
      onSelect: () => _openDialog(context),
      emptyLabel: 'Nenhuma organização selecionada',
      errorText: errorText,
    );
  }
}
