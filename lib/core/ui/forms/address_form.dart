import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:rede_campo_online/core/models/cities.dart';
import 'package:rede_campo_online/core/models/states.dart';
import 'package:rede_campo_online/core/stores/address_form_store.dart';
import 'package:rede_campo_online/core/ui/forms/custom_text_field.dart';
import 'package:rede_campo_online/core/ui/forms/entity_picker_field.dart';
import 'package:rede_campo_online/core/ui/widgets/small_loading_indicator.dart';

/// Campos de um novo endereço. Estado e cidade são escolhidos em diálogos; a
/// cidade só aparece depois do estado.
class AddressForm extends StatefulWidget {
  const AddressForm({super.key, required this.store});

  final AddressFormStore store;

  @override
  State<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<AddressForm> {
  AddressFormStore get _store => widget.store;

  late final _cepController = TextEditingController(text: _store.cep);
  late final _streetController = TextEditingController(text: _store.street);
  late final _numberController = TextEditingController(text: _store.number);
  late final _neighborhoodController =
      TextEditingController(text: _store.neighborhood);
  late final _complementController =
      TextEditingController(text: _store.complement);

  @override
  void dispose() {
    _cepController.dispose();
    _streetController.dispose();
    _numberController.dispose();
    _neighborhoodController.dispose();
    _complementController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EntityPickerField<States>(
            label: 'Estado',
            icon: Icons.map_outlined,
            items: _store.availableStates.toList(),
            itemId: (state) => state.id,
            itemLabel: (state) => state.name ?? '-',
            selected: _store.state,
            onChanged: _store.setState,
            searchHint: 'Pesquisar estados',
            emptyLabel: 'Nenhum estado selecionado',
            emptyMessage: 'Nenhum estado disponível.',
            errorText: _store.stateError,
          ),
          if (_store.state != null) ...[
            const SizedBox(height: 16),
            if (_store.loadingCities)
              const Center(child: SmallLoadingIndicator())
            else
              EntityPickerField<Cities>(
                label: 'Cidade',
                icon: Icons.location_city_outlined,
                items: _store.availableCities.toList(),
                itemId: (city) => city.id,
                itemLabel: (city) => city.name ?? '-',
                selected: _store.city,
                onChanged: _store.setCity,
                searchHint: 'Pesquisar cidades',
                emptyLabel: 'Nenhuma cidade selecionada',
                emptyMessage: 'Nenhuma cidade disponível.',
                errorText: _store.cityError,
              ),
          ],
          const SizedBox(height: 16),
          CustomTextField(
            label: 'CEP',
            controller: _cepController,
            prefixIcon: Icons.markunread_mailbox_outlined,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onChanged: _store.setCep,
            autovalidateMode: AutovalidateMode.always,
            validator: (_) => _store.cepError,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Rua',
            controller: _streetController,
            prefixIcon: Icons.signpost_outlined,
            textInputAction: TextInputAction.next,
            onChanged: _store.setStreet,
            autovalidateMode: AutovalidateMode.always,
            validator: (_) => _store.streetError,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Número',
            controller: _numberController,
            prefixIcon: Icons.numbers_rounded,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onChanged: _store.setNumber,
            autovalidateMode: AutovalidateMode.always,
            validator: (_) => _store.numberError,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Bairro',
            controller: _neighborhoodController,
            prefixIcon: Icons.holiday_village_outlined,
            textInputAction: TextInputAction.next,
            onChanged: _store.setNeighborhood,
            autovalidateMode: AutovalidateMode.always,
            validator: (_) => _store.neighborhoodError,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Complemento (opcional)',
            controller: _complementController,
            prefixIcon: Icons.short_text_rounded,
            textInputAction: TextInputAction.done,
            onChanged: _store.setComplement,
            autovalidateMode: AutovalidateMode.always,
            validator: (_) => _store.complementError,
          ),
        ],
      ),
    );
  }
}
