import 'package:flutter/material.dart';
import '../theme/custom_colors.dart';
import 'custom_chip.dart';

/// Chips que cabem na largura; o excedente vira um chip "...".
class CustomChipsRow extends StatelessWidget {
  final List<String> labels;
  final Color color;
  final double spacing;

  const CustomChipsRow({
    super.key,
    required this.labels,
    this.color = CustomColors.pine_shadow,
    this.spacing = 5,
  });

  static const String _overflowLabel = '...';

  // Mesmos valores usados por [CustomChip].
  static const TextStyle _chipTextStyle = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  static const double _chipHorizontalPadding = 12; // 6 de cada lado

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) return const SizedBox.shrink();

    final textScaler = MediaQuery.textScalerOf(context);
    // O [Text] do chip herda o DefaultTextStyle (fonte, letterSpacing do
    // tema); medir sem ele subestima a largura e estoura a linha.
    final style = DefaultTextStyle.of(context).style.merge(_chipTextStyle);

    double chipWidth(String label) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        textScaler: textScaler,
      )..layout();
      return painter.width.ceilToDouble() + _chipHorizontalPadding;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final overflowWidth = chipWidth(_overflowLabel);

        int visibleCount = 0;
        double used = 0;

        for (var i = 0; i < labels.length; i++) {
          final needed = used + (i == 0 ? 0 : spacing) + chipWidth(labels[i]);
          final hasMoreAfter = i < labels.length - 1;
          // Reserva espaço para o "..." se sobrarem chips.
          final withIndicator =
              hasMoreAfter ? needed + spacing + overflowWidth : needed;

          if (withIndicator > maxWidth) break;

          used = needed;
          visibleCount++;
        }

        // Nada coube: mostra só o primeiro chip, truncado.
        if (visibleCount == 0) visibleCount = 1;

        final hasHidden = visibleCount < labels.length;

        // Flexible: qualquer diferença residual de medição trunca o texto
        // com reticências em vez de estourar a linha.
        return Row(
          children: [
            for (var i = 0; i < visibleCount; i++) ...[
              if (i > 0) SizedBox(width: spacing),
              Flexible(child: CustomChip(label: labels[i], color: color)),
            ],
            if (hasHidden) ...[
              SizedBox(width: spacing),
              CustomChip(label: _overflowLabel, color: color),
            ],
          ],
        );
      },
    );
  }
}
