import 'package:flutter/material.dart';
import 'package:rede_campo_online/core/ui/forms/selection_field.dart';
import 'package:rede_campo_online/core/ui/widgets/dialogs/entity_picker_dialog.dart';

/// Campo de seleção única que abre um EntityPickerDialog com busca.
class EntityPickerField<T> extends StatelessWidget {
  const EntityPickerField({
    super.key,
    required this.label,
    required this.icon,
    required this.items,
    required this.itemId,
    required this.itemLabel,
    required this.selected,
    required this.onChanged,
    this.itemSubtitle,
    this.onClear,
    this.searchHint = 'Pesquisar',
    this.emptyLabel = 'Nenhum item selecionado',
    this.emptyMessage = 'Nenhum item disponível.',
    this.errorText,
  });

  final String label;
  final IconData icon;
  final List<T> items;
  final int? Function(T item) itemId;
  final String Function(T item) itemLabel;
  final String? Function(T item)? itemSubtitle;
  final T? selected;
  final void Function(T) onChanged;

  /// Se informado, o campo é opcional e ganha botão de limpar.
  final VoidCallback? onClear;
  final String searchHint;
  final String emptyLabel;
  final String emptyMessage;
  final String? errorText;

  Future<void> _openDialog(BuildContext context) async {
    final result = await EntityPickerDialog.show<T>(
      context: context,
      title: label,
      items: items,
      itemId: itemId,
      itemLabel: itemLabel,
      itemSubtitle: itemSubtitle,
      selected: selected,
      searchHint: searchHint,
      emptyMessage: emptyMessage,
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final item = selected;

    return SelectionField(
      label: label,
      icon: icon,
      value: item == null ? null : itemLabel(item),
      onSelect: () => _openDialog(context),
      onClear: onClear,
      emptyLabel: emptyLabel,
      errorText: errorText,
    );
  }
}
