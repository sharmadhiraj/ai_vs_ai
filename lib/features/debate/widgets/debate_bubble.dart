import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:ai_vs_ai/models/debate_turn.dart';
import 'package:flutter/material.dart';

class DebateBubble extends StatelessWidget {
  const DebateBubble({required this.turn, required this.modelLabel, super.key});

  final DebateTurn turn;
  final String modelLabel;

  bool get _isLeft => turn.side == DebateSide.a;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color background = _isLeft
        ? colors.primaryContainer
        : colors.tertiaryContainer;
    final Color foreground = _isLeft
        ? colors.onPrimaryContainer
        : colors.onTertiaryContainer;
    final String text = turn.text.isEmpty ? "..." : turn.text;
    return Align(
      alignment: _isLeft ? Alignment.centerLeft : Alignment.centerRight,
      child: Semantics(
        label: "${turn.side.label} says: $text",
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.82,
          ),
          child: Column(
            crossAxisAlignment: _isLeft
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            children: [
              _buildLabel(context),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: _bubbleRadius(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Text(
                    text,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: foreground),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context) {
    final String model = modelLabel.isEmpty ? "" : " · $modelLabel";
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
      child: Text(
        "${turn.side.label}$model",
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }

  BorderRadius _bubbleRadius() {
    const Radius round = Radius.circular(20);
    const Radius tail = Radius.circular(4);
    return BorderRadius.only(
      topLeft: round,
      topRight: round,
      bottomLeft: _isLeft ? tail : round,
      bottomRight: _isLeft ? round : tail,
    );
  }
}
