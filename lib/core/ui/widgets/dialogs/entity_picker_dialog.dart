import 'package:flutter/material.dart';
import 'package:rede_campo_online/core/ui/widgets/admin/admin_dialog_scaffold.dart';
import 'package:rede_campo_online/core/ui/widgets/entity_picker_list.dart';

/// Diálogo de seleção única com busca, no layout do ResearchAreasDialog.
class EntityPickerDialog<T> extends StatefulWidget {
  const EntityPickerDialog({
    super.key,
    required this.title,
    required this.items,
    required this.itemId,
    required this.itemLabel,
    this.itemSubtitle,
    this.selected,
    this.searchHint = 'Pesquisar',
    this.emptyMessage = 'Nenhum item disponível.',
  });

  final String title;
  final List<T> items;
  final int? Function(T item) itemId;
  final String Function(T item) itemLabel;
  final String? Function(T item)? itemSubtitle;
  final T? selected;
  final String searchHint;
  final String emptyMessage;

  /// Exibe o Dialog e retorna a seleção confirmada, ou null se cancelado.
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required int? Function(T item) itemId,
    required String Function(T item) itemLabel,
    String? Function(T item)? itemSubtitle,
    T? selected,
    String searchHint = 'Pesquisar',
    String emptyMessage = 'Nenhum item disponível.',
  }) {
    return showDialog<T>(
      context: context,
      builder: (_) => EntityPickerDialog<T>(
        title: title,
        items: items,
        itemId: itemId,
        itemLabel: itemLabel,
        itemSubtitle: itemSubtitle,
        selected: selected,
        searchHint: searchHint,
        emptyMessage: emptyMessage,
      ),
    );
  }

  @override
  State<EntityPickerDialog<T>> createState() => _EntityPickerDialogState<T>();
}

class _EntityPickerDialogState<T> extends State<EntityPickerDialog<T>> {
  T? _selected;

  @override
  void initState() {
    super.initState();
    // Usa a instância da lista igual à seleção (comparação por id).
    final selected = widget.selected;
    if (selected != null) {
      final selectedId = widget.itemId(selected);
      _selected = widget.items.cast<T?>().firstWhere(
            (item) => item != null && widget.itemId(item) == selectedId,
            orElse: () => selected,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = EntityPickerList<T>(
      items: widget.items,
      itemId: widget.itemId,
      itemLabel: widget.itemLabel,
      itemSubtitle: widget.itemSubtitle,
      selected: _selected,
      onChanged: (item) => setState(() => _selected = item),
      searchHint: widget.searchHint,
      emptyMessage: widget.emptyMessage,
    );

    return AdminDialogScaffold(
      title: widget.title,
      onConfirm:
          _selected != null ? () => Navigator.of(context).pop(_selected) : null,
      content: widget.items.isEmpty
          ? list
          : SizedBox(
              // Tamanho fixo: não encolhe ao filtrar.
              height: MediaQuery.sizeOf(context).height * 0.6,
              width: 400,
              child: list,
            ),
    );
  }
}
