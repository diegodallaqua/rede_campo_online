import 'package:flutter/material.dart';
import 'package:rede_campo_online/core/ui/theme/custom_colors.dart';
import 'package:rede_campo_online/core/ui/widgets/custom_search_bar.dart';

/// Lista de seleção única com busca, usada nos diálogos de seleção.
/// Com itens, exige altura limitada pelo pai.
class EntityPickerList<T> extends StatefulWidget {
  const EntityPickerList({
    super.key,
    required this.items,
    required this.itemId,
    required this.itemLabel,
    this.itemSubtitle,
    required this.selected,
    required this.onChanged,
    this.searchHint = 'Pesquisar',
    this.emptyMessage = 'Nenhum item disponível.',
  });

  final List<T> items;
  final int? Function(T item) itemId;
  final String Function(T item) itemLabel;
  final String? Function(T item)? itemSubtitle;
  final T? selected;
  final void Function(T item) onChanged;
  final String searchHint;
  final String emptyMessage;

  @override
  State<EntityPickerList<T>> createState() => _EntityPickerListState<T>();
}

class _EntityPickerListState<T> extends State<EntityPickerList<T>> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() => _searchQuery = query.trim().toLowerCase());
  }

  List<T> get _filteredItems {
    if (_searchQuery.isEmpty) return widget.items;
    return widget.items
        .where((item) =>
            widget.itemLabel(item).toLowerCase().contains(_searchQuery))
        .toList();
  }

  // Compara por id: a seleção pode ser outra instância do mesmo registro.
  bool _isSelected(T item) {
    final selected = widget.selected;
    return selected != null && widget.itemId(item) == widget.itemId(selected);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Text(
        widget.emptyMessage,
        style: const TextStyle(
            color: CustomColors.neutral_gray, fontSize: 14, height: 1.5),
      );
    }

    final items = _filteredItems;

    return Column(
      children: [
        CustomSearchBar(
          controller: _searchController,
          onSubmitted: _onSearch,
          hintText: widget.searchHint,
          borderColor: CustomColors.soft_border,
          textColor: CustomColors.midnight_slate,
          hintColor: CustomColors.midnight_slate.withOpacity(0.45),
          iconColor: CustomColors.midnight_slate.withOpacity(0.45),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: items.isEmpty
              ? SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Nenhum resultado encontrado',
                    style: TextStyle(
                      fontSize: 14,
                      color: CustomColors.midnight_slate.withOpacity(0.45),
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, index) => _buildOption(items[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildOption(T item) {
    final subtitle = widget.itemSubtitle?.call(item);

    return RadioListTile<T>(
      value: item,
      groupValue: _isSelected(item) ? item : null,
      onChanged: (_) => widget.onChanged(item),
      contentPadding: EdgeInsets.zero,
      dense: true,
      activeColor: CustomColors.copper_spice,
      title: Text(
        widget.itemLabel(item),
        style: const TextStyle(
          fontSize: 14,
          color: CustomColors.midnight_slate,
        ),
      ),
      subtitle: (subtitle != null && subtitle.isNotEmpty)
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: CustomColors.midnight_slate.withOpacity(0.5),
              ),
            )
          : null,
    );
  }
}
