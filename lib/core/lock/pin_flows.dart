import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';

/// PIN dialogs shared by the editor and the settings screen.
///
/// The PIN itself never leaves this class: it is passed to
/// [SettingsRepository], which stores only a salted hash.
class PinFlows {
  const PinFlows(this._settings);

  final SettingsRepository _settings;

  /// Asks for a new PIN (twice) when none exists yet. Returns true when a PIN
  /// is available afterwards.
  Future<bool> ensurePin(BuildContext context, AppLocalizations l10n) async {
    final settings = await _settings.read();
    if (settings.hasPin) return true;
    if (!context.mounted) return false;
    return createPin(context, l10n);
  }

  Future<bool> createPin(BuildContext context, AppLocalizations l10n) async {
    final pin = await _askPin(
      context,
      l10n,
      title: l10n.pinCreateTitle,
      helper: l10n.pinCreateBody,
    );
    if (pin == null) return false;
    if (!context.mounted) return false;

    final confirmation = await _askPin(context, l10n, title: l10n.pinConfirmTitle);
    if (confirmation == null) return false;

    if (confirmation != pin) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.pinMismatch)));
      }
      return false;
    }

    await _settings.setPin(pin);
    return true;
  }

  /// Returns the entered PIN without verifying it, for flows that verify in a
  /// bloc (the editor does).
  Future<String?> askPin(BuildContext context, AppLocalizations l10n, {String? title}) {
    return _askPin(context, l10n, title: title ?? l10n.pinTitle);
  }

  Future<bool> verifyPin(BuildContext context, AppLocalizations l10n) async {
    final pin = await _askPin(context, l10n, title: l10n.pinTitle);
    if (pin == null) return false;
    return _settings.verifyPin(pin);
  }

  Future<String?> _askPin(
    BuildContext context,
    AppLocalizations l10n, {
    required String title,
    String? helper,
  }) {
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => _PinDialog(title: title, helper: helper, l10n: l10n),
    );
  }
}

class _PinDialog extends StatefulWidget {
  const _PinDialog({required this.title, required this.l10n, this.helper});

  final String title;
  final String? helper;
  final AppLocalizations l10n;

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.length < 4 || value.length > 6) {
      setState(() => _error = widget.l10n.pinInvalid);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.helper != null) ...[
            Text(widget.helper!, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _controller,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              errorText: _error,
              counterText: '',
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.l10n.save)),
      ],
    );
  }
}
