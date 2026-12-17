import 'package:ai_vs_ai/data/provider_store.dart';
import 'package:ai_vs_ai/features/settings/widgets/endpoint_fields.dart';
import 'package:ai_vs_ai/features/settings/widgets/endpoint_form.dart';
import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:ai_vs_ai/models/provider_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.store = const ProviderStore()});

  final ProviderStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final EndpointFields _a = EndpointFields(null);
  final EndpointFields _b = EndpointFields(null);
  bool _isLoaded = false;
  bool _useSameForBoth = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final ProviderConfig? a = await widget.store.load(DebateSide.a);
    final ProviderConfig? b = await widget.store.load(DebateSide.b);
    if (!mounted) return;
    setState(() {
      _fill(_a, a);
      _fill(_b, b);
      _useSameForBoth = b == null;
      _isLoaded = true;
    });
  }

  void _fill(EndpointFields fields, ProviderConfig? config) {
    fields.baseUrl.text = config?.baseUrl ?? "";
    fields.apiKey.text = config?.apiKey ?? "";
    fields.model.text = config?.model ?? "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI endpoints")),
      body: SafeArea(
        child: _isLoaded
            ? _buildForm()
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildForm() {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      children: [
        Text(
          "Any OpenAI-compatible endpoint works. $_keyPrivacy",
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        _buildCard(
          EndpointForm(
            fields: _a,
            title: _useSameForBoth ? "Both sides" : "Side A",
          ),
        ),
        const SizedBox(height: 12),
        _buildSameSwitch(),
        if (!_useSameForBoth) ...[
          const SizedBox(height: 12),
          _buildCard(EndpointForm(fields: _b, title: "Side B")),
        ],
        if (_error != null) _buildError(),
        const SizedBox(height: 24),
        _buildSaveButton(),
      ],
    );
  }

  String get _keyPrivacy => kIsWeb
      ? "Your key stays in this browser and is sent only to the URL you enter."
      : "Your key is stored securely on this device and sent only to the URL you enter.";

  Widget _buildCard(Widget child) {
    return Card(
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }

  Widget _buildSameSwitch() {
    return Semantics(
      label: "Use the same endpoint for both sides",
      child: SwitchListTile(
        title: const Text("Same model for both sides"),
        subtitle: const Text("Turn off to compare two different models"),
        value: _useSameForBoth,
        onChanged: (value) => setState(() => _useSameForBoth = value),
      ),
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        _error!,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Semantics(
      button: true,
      label: "Save endpoints",
      excludeSemantics: true,
      child: FilledButton(onPressed: _save, child: const Text("Save")),
    );
  }

  Future<void> _save() async {
    final String? error = _validate();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    await widget.store.save(DebateSide.a, _a.isEmpty ? null : _a.config);
    await widget.store.save(
      DebateSide.b,
      _useSameForBoth || _b.isEmpty ? null : _b.config,
    );
    if (mounted) Navigator.of(context).pop();
  }

  String? _validate() {
    final bool isAIncomplete = !_a.isEmpty && !_a.config.isComplete;
    final bool isBIncomplete =
        !_useSameForBoth && !_b.isEmpty && !_b.config.isComplete;
    if (isAIncomplete || isBIncomplete) {
      return "Fill in the URL, key and model, or clear all three to use the demo.";
    }
    return null;
  }
}
