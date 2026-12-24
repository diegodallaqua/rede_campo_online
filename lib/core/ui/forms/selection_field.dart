import 'package:flutter/material.dart';
import 'package:rede_campo_online/core/ui/forms/form_field_shell.dart';
import 'package:rede_campo_online/core/ui/theme/custom_colors.dart';

/// Campo de seleção única: mostra o valor escolhido ou o estado vazio.
/// Abrir o diálogo de seleção fica a cargo de [onSelect].
class SelectionField extends StatelessWidget {
  const SelectionField({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.onSelect,
    this.onClear,
    this.emptyLabel = 'Nenhum item selecionado',
    this.errorText,
  });

  final String label;
  final IconData icon;

  /// Texto do item escolhido, ou null sem seleção.
  final String? value;
  final VoidCallback onSelect;

  /// Se informado, o campo é opcional e ganha botão de limpar.
  final VoidCallback? onClear;
  final String emptyLabel;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormFieldShell(
          label: label,
          actionIcon: Icons.tune_rounded,
          actionLabel: value == null ? 'Selecionar' : 'Alterar',
          onAction: onSelect,
          child: value == null
              ? FormFieldEmptyState(
                  icon: icon,
                  message: emptyLabel,
                  hasError: hasError,
                )
              : FormFieldContentBox(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  borderColor: hasError
                      ? CustomColors.danger_red
                      : CustomColors.soft_border,
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: 18,
                        color: CustomColors.midnight_slate.withOpacity(0.38),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          value!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: CustomColors.midnight_slate,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (onClear != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: onClear,
                          icon: const Icon(Icons.close_rounded, size: 18),
                          tooltip: 'Remover seleção',
                          color: CustomColors.muted_text,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
        if (hasError) FieldErrorText(message: errorText!),
      ],
    );
  }
}
