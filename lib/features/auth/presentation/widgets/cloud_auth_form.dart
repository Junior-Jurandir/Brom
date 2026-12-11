import 'package:brom/app/providers.dart';
import 'package:brom/data/sync/cloud_auth_service.dart';
import 'package:brom/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable email/password sign-in and sign-up form backed by [CloudAuthService].
class CloudAuthForm extends ConsumerStatefulWidget {
  const CloudAuthForm({
    this.onAuthenticated,
    this.secondaryActionBuilder,
    super.key,
  });

  /// Invoked after authentication and initial cloud sync succeed.
  final Future<void> Function()? onAuthenticated;

  /// Optional secondary action rendered below the primary submit button.
  final Widget Function(BuildContext context, bool submitting)?
  secondaryActionBuilder;

  @override
  ConsumerState<CloudAuthForm> createState() => _CloudAuthFormState();
}

class _CloudAuthFormState extends ConsumerState<CloudAuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    final auth = ref.read(cloudAuthServiceProvider);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      if (_isSignUp) {
        final result = await auth.signUp(email: email, password: password);
        if (!mounted) return;
        if (result.emailConfirmationRequired) {
          setState(() {
            _statusMessage = l10n.accountConfirmEmailInfo;
            _statusIsError = false;
          });
          return;
        }
      } else {
        await auth.signInWithPassword(email: email, password: password);
        if (!mounted) return;
      }

      await ref.read(cloudSyncControllerProvider.notifier).syncNow();
      if (!mounted) return;
      await widget.onAuthenticated?.call();
    } on CloudAuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = e.message;
        _statusIsError = true;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = e.toString();
        _statusIsError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment<bool>(
              value: false,
              label: Text(l10n.accountSignInTab),
              icon: const Icon(Icons.login),
            ),
            ButtonSegment<bool>(
              value: true,
              label: Text(l10n.accountSignUpTab),
              icon: const Icon(Icons.person_add_outlined),
            ),
          ],
          selected: {_isSignUp},
          onSelectionChanged: _submitting
              ? null
              : (selection) {
                  setState(() {
                    _isSignUp = selection.first;
                    _statusMessage = null;
                  });
                },
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: l10n.accountEmailLabel,
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty || !trimmed.contains('@')) {
                        return l10n.accountValidationEmailRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(l10n),
                    decoration: InputDecoration(
                      labelText: l10n.accountPasswordLabel,
                      helperText: _isSignUp ? l10n.accountPasswordHint : null,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if ((value ?? '').length < 6) {
                        return l10n.accountValidationPasswordShort;
                      }
                      return null;
                    },
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _statusMessage!,
                      style: TextStyle(
                        color: _statusIsError ? colors.error : colors.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _submitting ? null : () => _submit(l10n),
                    icon: _submitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _isSignUp ? Icons.person_add : Icons.cloud_sync,
                          ),
                    label: Text(
                      _isSignUp
                          ? l10n.accountSignUpAction
                          : l10n.accountSignInAction,
                    ),
                  ),
                  if (widget.secondaryActionBuilder != null) ...[
                    const SizedBox(height: 8),
                    widget.secondaryActionBuilder!(context, _submitting),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
