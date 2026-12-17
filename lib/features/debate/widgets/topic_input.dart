import 'package:flutter/material.dart';

class TopicInput extends StatelessWidget {
  const TopicInput({
    required this.controller,
    required this.isEnabled,
    required this.onSubmitted,
    super.key,
  });

  static const suggestions = [
    "Remote work vs office",
    "Cats vs dogs",
    "Is AI good for jobs?",
    "Pineapple on pizza",
  ];

  final TextEditingController controller;
  final bool isEnabled;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          textField: true,
          label: "Debate topic",
          child: TextField(
            controller: controller,
            enabled: isEnabled,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => onSubmitted(),
            decoration: const InputDecoration(hintText: "Pick a topic"),
          ),
        ),
        if (isEnabled) _buildSuggestions(),
      ],
    );
  }

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final String topic in suggestions)
            Semantics(
              button: true,
              label: "Use topic $topic",
              excludeSemantics: true,
              child: ActionChip(
                label: Text(topic),
                onPressed: () {
                  controller.text = topic;
                  onSubmitted();
                },
              ),
            ),
        ],
      ),
    );
  }
}
