import 'package:flutter/material.dart';

import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/models/crypto_mode.dart';
import 'package:file_crypto/theme/app_theme.dart';

enum _PasswordStrength { weak, fair, strong }

/// Material 3 password prompt dialog with lifecycle-safe controllers.
///
/// In [CryptoMode.encrypt], includes a strength meter and confirm-password
/// validation to prevent irreversible typos.
class PasswordDialog extends StatefulWidget {
  final CryptoMode mode;
  final int fileCount;

  const PasswordDialog({
    super.key,
    required this.mode,
    required this.fileCount,
  });

  static Future<String?> show(
    BuildContext context, {
    required CryptoMode mode,
    required int fileCount,
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PasswordDialog(mode: mode, fileCount: fileCount),
    );
  }

  @override
  State<PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<PasswordDialog> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _confirmFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _passwordError;
  String? _confirmError;

  bool get _isEncrypt => widget.mode == CryptoMode.encrypt;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    _confirmFocusNode.dispose();
    super.dispose();
  }

  _PasswordStrength _evaluateStrength(String password) {
    if (password.length < 8) return _PasswordStrength.weak;
    int variety = 0;
    if (RegExp(r'[a-z]').hasMatch(password)) variety++;
    if (RegExp(r'[A-Z]').hasMatch(password)) variety++;
    if (RegExp(r'[0-9]').hasMatch(password)) variety++;
    if (RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) variety++;

    if (password.length >= 12 && variety >= 3) {
      return _PasswordStrength.strong;
    }
    if (password.length >= 8 && variety >= 2) {
      return _PasswordStrength.fair;
    }
    return _PasswordStrength.weak;
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    String? pwErr;
    String? cfErr;

    if (password.isEmpty) {
      pwErr = l10n.passwordEmptyError;
    } else if (_isEncrypt && password != confirm) {
      cfErr = l10n.passwordMismatchError;
    }

    if (pwErr != null || cfErr != null) {
      setState(() {
        _passwordError = pwErr;
        _confirmError = cfErr;
      });
      return;
    }

    Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final cryptoColors = context.cryptoColors;
    final accent = cryptoColors.accentFor(widget.mode);

    final passwordText = _passwordController.text;
    final strength =
        passwordText.isEmpty ? null : _evaluateStrength(passwordText);

    return AlertDialog(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cryptoColors.containerFor(widget.mode),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.vpn_key_rounded, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _isEncrypt ? l10n.setPasswordTitle : l10n.enterPasswordTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('password_field'),
              controller: _passwordController,
              autofocus: true,
              obscureText: _obscurePassword,
              textInputAction:
                  _isEncrypt ? TextInputAction.next : TextInputAction.done,
              onChanged: (_) {
                setState(() {
                  _passwordError = null;
                  if (_confirmError != null &&
                      _passwordController.text == _confirmController.text) {
                    _confirmError = null;
                  }
                });
              },
              onSubmitted: (_) {
                if (_isEncrypt) {
                  _confirmFocusNode.requestFocus();
                } else {
                  _submit();
                }
              },
              decoration: InputDecoration(
                labelText: l10n.passwordLabel,
                hintText: _isEncrypt
                    ? l10n.encryptPasswordHint
                    : l10n.decryptPasswordHint,
                errorText: _passwordError,
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),
            ),
            if (_isEncrypt && strength != null) ...[
              const SizedBox(height: 10),
              _buildStrengthMeter(context, l10n, strength),
            ],
            if (_isEncrypt) ...[
              const SizedBox(height: 14),
              TextField(
                key: const ValueKey('confirm_password_field'),
                controller: _confirmController,
                focusNode: _confirmFocusNode,
                obscureText: _obscureConfirm,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_confirmError != null) {
                    setState(() => _confirmError = null);
                  }
                },
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.confirmPasswordLabel,
                  hintText: l10n.confirmPasswordHint,
                  errorText: _confirmError,
                  prefixIcon:
                      const Icon(Icons.verified_user_outlined, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() => _obscureConfirm = !_obscureConfirm);
                    },
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              l10n.selectedFilesHint(widget.fileCount),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('password_submit_button'),
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
          ),
          onPressed: _submit,
          child: Text(_isEncrypt ? l10n.actionEncrypt : l10n.actionDecrypt),
        ),
      ],
    );
  }

  Widget _buildStrengthMeter(
    BuildContext context,
    AppLocalizations l10n,
    _PasswordStrength strength,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final int activeSegments;
    final Color barColor;
    final String label;

    switch (strength) {
      case _PasswordStrength.weak:
        activeSegments = 1;
        barColor = colorScheme.error;
        label = l10n.passwordStrengthWeak;
      case _PasswordStrength.fair:
        activeSegments = 2;
        barColor = Colors.amber.shade700;
        label = l10n.passwordStrengthFair;
      case _PasswordStrength.strong:
        activeSegments = 3;
        barColor = context.cryptoColors.encryptAccent;
        label = l10n.passwordStrengthStrong;
    }

    return Row(
      children: [
        for (int i = 0; i < 3; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 4,
              decoration: BoxDecoration(
                color: i < activeSegments
                    ? barColor
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          if (i < 2) const SizedBox(width: 6),
        ],
        const SizedBox(width: 10),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: barColor,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
