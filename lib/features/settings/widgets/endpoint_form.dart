import 'package:ai_vs_ai/data/provider_presets.dart';
import 'package:ai_vs_ai/features/settings/widgets/endpoint_fields.dart';
import 'package:ai_vs_ai/models/provider_preset.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EndpointForm extends StatefulWidget {
  const EndpointForm({required this.fields, required this.title, super.key});

  final EndpointFields fields;
  final String title;

  @override
  State<EndpointForm> createState() => _EndpointFormState();
}

class _EndpointFormState extends State<EndpointForm> {
  ProviderPreset? _selectedPreset;

  @override
  void initState() {
    super.initState();
    final String url = widget.fields.baseUrl.text.trim();
    for (final ProviderPreset preset in providerPresets) {
      if (preset.baseUrl == url) _selectedPreset = preset;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        _buildPresets(),
        if (_selectedPreset?.keyUrl != null) _buildKeyLink(),
        const SizedBox(height: 16),
        _buildField(widget.fields.baseUrl, "Base URL", TextInputType.url),
        const SizedBox(height: 12),
        _buildField(
          widget.fields.apiKey,
          "API key",
          TextInputType.text,
          obscure: true,
        ),
        const SizedBox(height: 12),
        _buildField(widget.fields.model, "Model", TextInputType.text),
      ],
    );
  }

  Widget _buildPresets() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final ProviderPreset preset in providerPresets)
          Semantics(
            label: "Use ${preset.name} preset",
            button: true,
            excludeSemantics: true,
            child: ChoiceChip(
              label: Text(preset.name),
              selected: _selectedPreset == preset,
              onSelected: (_) => _applyPreset(preset),
            ),
          ),
      ],
    );
  }

  Widget _buildKeyLink() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextButton.icon(
        icon: const Icon(Icons.open_in_new_rounded, size: 18),
        label: Text("Get a free ${_selectedPreset!.name} key"),
        onPressed: () => launchUrl(
          Uri.parse(_selectedPreset!.keyUrl!),
          mode: LaunchMode.externalApplication,
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    TextInputType keyboardType, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(labelText: label),
    );
  }

  void _applyPreset(ProviderPreset preset) {
    setState(() {
      _selectedPreset = preset;
      widget.fields.baseUrl.text = preset.baseUrl;
      widget.fields.model.text = preset.model;
    });
  }
}
