import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rede_campo_online/core/models/organizations.dart';
import 'package:rede_campo_online/core/stores/address_form_store.dart';
import 'package:rede_campo_online/core/ui/buttons/custom_segmented_button.dart';
import 'package:rede_campo_online/core/ui/forms/address_form.dart';
import 'package:rede_campo_online/core/ui/forms/custom_text_field.dart';
import 'package:rede_campo_online/core/ui/forms/form_field_shell.dart';
import 'package:rede_campo_online/core/ui/forms/image_upload_field.dart';
import 'package:rede_campo_online/core/ui/widgets/admin/admin_dialog_scaffold.dart';
import 'package:rede_campo_online/core/ui/widgets/entity_picker_list.dart';
import 'package:rede_campo_online/core/utils/validators.dart';

/// Diálogo de organização: seleciona uma cadastrada ou preenche uma nova com
/// endereço (ambos criados ao salvar o formulário que abriu o diálogo).
class OrganizationDialog extends StatefulWidget {
  const OrganizationDialog({
    super.key,
    required this.organizations,
    this.selected,
  });

  final List<Organizations> organizations;

  /// Seleção atual. Sem id, é uma nova ainda não salva e reabre para edição.
  final Organizations? selected;

  /// Exibe o Dialog e retorna a organização confirmada, ou null se cancelado.
  static Future<Organizations?> show({
    required BuildContext context,
    required List<Organizations> organizations,
    Organizations? selected,
  }) {
    return showDialog<Organizations>(
      context: context,
      builder: (_) => OrganizationDialog(
        organizations: organizations,
        selected: selected,
      ),
    );
  }

  @override
  State<OrganizationDialog> createState() => _OrganizationDialogState();
}

class _OrganizationDialogState extends State<OrganizationDialog> {
  late bool _isNew;
  bool _showErrors = false;

  // Cadastrada
  Organizations? _selected;

  // Nova
  late final TextEditingController _nameController;
  XFile? _logoFile;
  late final AddressFormStore _addressStore;

  @override
  void initState() {
    super.initState();
    final selected = widget.selected;
    final draft = selected?.id == null ? selected : null;
    _isNew = draft != null;
    _selected = _isNew ? null : selected;
    _nameController = TextEditingController(text: draft?.name);
    _logoFile = draft?.logoFile;
    _addressStore = AddressFormStore(draft?.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String? get _nameError {
    final name = _nameController.text.trim();
    final alreadyExists = widget.organizations
        .any((o) => o.name?.toLowerCase() == name.toLowerCase());
    return requiredTextError(name, max: 180) ??
        (alreadyExists ? 'Organização já cadastrada' : null);
  }

  // Obrigatória na API.
  String? get _logoError => _logoFile == null ? 'Campo obrigatório' : null;

  bool get _newIsValid =>
      _nameError == null && _logoError == null && _addressStore.isFormValid;

  void _confirm() {
    if (!_isNew) {
      Navigator.of(context).pop(_selected);
      return;
    }

    if (!_newIsValid) {
      setState(() => _showErrors = true);
      _addressStore.invalidSendPressed();
      return;
    }

    Navigator.of(context).pop(
      Organizations(
        name: _nameController.text.trim(),
        logoFile: _logoFile,
        address: _addressStore.buildAddress(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminDialogScaffold(
      title: 'Organização',
      onConfirm: _isNew || _selected != null ? _confirm : null,
      content: SizedBox(
        // Tamanho fixo: não muda ao alternar ou filtrar.
        height: MediaQuery.sizeOf(context).height * 0.6,
        width: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomSegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Cadastrada'),
                  icon: Icon(Icons.apartment_outlined, size: 16),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Nova'),
                  icon: Icon(Icons.add_business_outlined, size: 16),
                ),
              ],
              selected: _isNew,
              onChanged: (value) => setState(() => _isNew = value),
            ),
            const SizedBox(height: 12),
            Expanded(child: _isNew ? _buildNewForm() : _buildPicker()),
            // O formulário rola: o campo com erro pode estar fora da vista.
            if (_isNew && _showErrors)
              const FieldErrorText(message: 'Revise os campos destacados.'),
          ],
        ),
      ),
    );
  }

  Widget _buildPicker() {
    return EntityPickerList<Organizations>(
      items: widget.organizations,
      itemId: (organization) => organization.id,
      itemLabel: (organization) => organization.name ?? '-',
      selected: _selected,
      onChanged: (organization) => setState(() => _selected = organization),
      searchHint: 'Pesquisar organizações',
      emptyMessage: 'Nenhuma organização disponível.',
    );
  }

  Widget _buildNewForm() {
    return SingleChildScrollView(
      // Espaço para o rótulo flutuante do primeiro campo.
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            label: 'Nome',
            controller: _nameController,
            prefixIcon: Icons.apartment_outlined,
            textInputAction: TextInputAction.next,
            autovalidateMode: AutovalidateMode.always,
            validator: (_) => _showErrors ? _nameError : null,
          ),
          const SizedBox(height: 16),
          ImageUploadField(
            label: 'Logo',
            icon: Icons.image_outlined,
            pickedFile: _logoFile,
            onPick: (file) => setState(() => _logoFile = file),
            onRemove: () => setState(() => _logoFile = null),
            errorText: _showErrors ? _logoError : null,
          ),
          const SizedBox(height: 16),
          AddressForm(store: _addressStore),
        ],
      ),
    );
  }
}
