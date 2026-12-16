import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/gestures.dart';

import '../../../app/app_routes.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/application/third_party_requester_session_bloc.dart';
import '../../auth/domain/session_failure.dart';
import '../../auth/domain/third_party_requester_registration.dart';
import 'requester_copy.dart';
import 'requester_widgets.dart';

class RequesterRegistrationPage extends StatefulWidget {
  const RequesterRegistrationPage({super.key});

  @override
  State<RequesterRegistrationPage> createState() =>
      _RequesterRegistrationPageState();
}

class _RequesterRegistrationPageState extends State<RequesterRegistrationPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = RequesterCopy.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RequesterHeader(title: copy.createAccount),
            Expanded(
              child:
                  BlocConsumer<
                    ThirdPartyRequesterSessionBloc,
                    ThirdPartyRequesterSessionState
                  >(
                    listener: (context, state) {
                      if (state is RequesterAccountRegistered) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(copy.accountCreated)),
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is RequesterAccountRegistered) {
                        return Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const RequesterHeroIcon(
                                icon: Icons.mark_email_read_outlined,
                              ),
                              const SizedBox(height: 24),
                              Text(
                                copy.accountCreated,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                copy.signInNext,
                                style: Theme.of(context).textTheme.bodyLarge,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 28),
                              AppButton(
                                label: copy.signIn,
                                onPressed: () => Navigator.pushReplacementNamed(
                                  context,
                                  AppRoutes.requesterSignIn,
                                  arguments: _email.text.trim(),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      final busy = state is RequesterAccountSubmitting;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const RequesterHeroIcon(
                              icon: Icons.volunteer_activism_outlined,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              copy.intro,
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 26),
                            AppCard(
                              child: Form(
                                key: _form,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    RequesterFieldLabel(copy.name),
                                    AppTextField(
                                      controller: _name,
                                      label: copy.name,
                                      labelAbove: true,
                                      textInputAction: TextInputAction.next,
                                      validator: (value) =>
                                          (value?.trim().isEmpty ?? true)
                                          ? copy.nameRequired
                                          : null,
                                    ),
                                    const SizedBox(height: 16),
                                    RequesterFieldLabel(copy.email),
                                    AppTextField(
                                      controller: _email,
                                      label: copy.email,
                                      labelAbove: true,
                                      keyboardType: TextInputType.emailAddress,
                                      textDirection: TextDirection.ltr,
                                      textInputAction: TextInputAction.next,
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      validator: (value) => _emailValid(value)
                                          ? null
                                          : copy.emailInvalid,
                                    ),
                                    const SizedBox(height: 16),
                                    RequesterFieldLabel(copy.password),
                                    AppTextField(
                                      controller: _password,
                                      label: copy.password,
                                      hintText: copy.passwordHint,
                                      labelAbove: true,
                                      textDirection: TextDirection.ltr,
                                      obscureText: true,
                                      textInputAction: TextInputAction.done,
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      validator: (value) =>
                                          _requesterPasswordValid(value)
                                          ? null
                                          : copy.passwordShort,
                                    ),
                                    if (state is RequesterSignedOut &&
                                        state.failure != null) ...[
                                      const SizedBox(height: 14),
                                      RequesterInlineMessage(
                                        text: _sessionMessage(
                                          copy,
                                          state.failure!,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            AppButton(
                              label: copy.create,
                              isLoading: busy,
                              onPressed: () {
                                if (!_form.currentState!.validate()) return;
                                context
                                    .read<ThirdPartyRequesterSessionBloc>()
                                    .add(
                                      RequesterRegistrationSubmitted(
                                        ThirdPartyRequesterRegistration(
                                          displayName: _name.text,
                                          email: _email.text,
                                          password: _password.text,
                                        ),
                                      ),
                                    );
                              },
                            ),
                            const SizedBox(height: 8),
                            _AccountFooter(
                              prompt: copy.alreadyAccount,
                              action: copy.signIn,
                              onPressed: busy
                                  ? null
                                  : () => Navigator.pushReplacementNamed(
                                      context,
                                      AppRoutes.requesterSignIn,
                                      arguments: _email.text.trim(),
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class RequesterSignInPage extends StatefulWidget {
  const RequesterSignInPage({this.initialEmail, super.key});
  final String? initialEmail;

  @override
  State<RequesterSignInPage> createState() => _RequesterSignInPageState();
}

class _RequesterSignInPageState extends State<RequesterSignInPage> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail ?? '');
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = RequesterCopy.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RequesterHeader(title: copy.signIn),
            Expanded(
              child:
                  BlocConsumer<
                    ThirdPartyRequesterSessionBloc,
                    ThirdPartyRequesterSessionState
                  >(
                    listener: (context, state) {
                      if (state is RequesterSignedIn) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.requesterHome,
                          (_) => false,
                        );
                      }
                    },
                    builder: (context, state) {
                      final busy = state is RequesterSigningIn;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const RequesterHeroIcon(
                              icon: Icons.lock_open_rounded,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              copy.intro,
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 28),
                            AppCard(
                              child: Form(
                                key: _form,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    RequesterFieldLabel(copy.email),
                                    AppTextField(
                                      controller: _email,
                                      label: copy.email,
                                      labelAbove: true,
                                      keyboardType: TextInputType.emailAddress,
                                      textDirection: TextDirection.ltr,
                                      textInputAction: TextInputAction.next,
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      validator: (value) => _emailValid(value)
                                          ? null
                                          : copy.emailInvalid,
                                    ),
                                    const SizedBox(height: 16),
                                    RequesterFieldLabel(copy.password),
                                    AppTextField(
                                      controller: _password,
                                      label: copy.password,
                                      labelAbove: true,
                                      textDirection: TextDirection.ltr,
                                      obscureText: true,
                                      textInputAction: TextInputAction.done,
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      validator: (value) =>
                                          (value?.isNotEmpty ?? false)
                                          ? null
                                          : copy.passwordShort,
                                    ),
                                    if (state is RequesterSignedOut &&
                                        state.failure != null) ...[
                                      const SizedBox(height: 14),
                                      RequesterInlineMessage(
                                        text: _sessionMessage(
                                          copy,
                                          state.failure!,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            AppButton(
                              label: copy.signIn,
                              isLoading: busy,
                              onPressed: () {
                                if (!_form.currentState!.validate()) return;
                                context
                                    .read<ThirdPartyRequesterSessionBloc>()
                                    .add(
                                      RequesterSignInSubmitted(
                                        email: _email.text,
                                        password: _password.text,
                                      ),
                                    );
                              },
                            ),
                            const SizedBox(height: 8),
                            _AccountFooter(
                              prompt: copy.noAccount,
                              action: copy.createAccount,
                              onPressed: busy
                                  ? null
                                  : () => Navigator.pushReplacementNamed(
                                      context,
                                      AppRoutes.requesterRegister,
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountFooter extends StatefulWidget {
  const _AccountFooter({
    required this.prompt,
    required this.action,
    required this.onPressed,
  });

  final String prompt;
  final String action;
  final VoidCallback? onPressed;

  @override
  State<_AccountFooter> createState() => _AccountFooterState();
}

class _AccountFooterState extends State<_AccountFooter> {
  late final TapGestureRecognizer _actionRecognizer;

  @override
  void initState() {
    super.initState();
    _actionRecognizer = TapGestureRecognizer()..onTap = widget.onPressed;
  }

  @override
  void didUpdateWidget(covariant _AccountFooter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _actionRecognizer.onTap = widget.onPressed;
  }

  @override
  void dispose() {
    _actionRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final separator = Directionality.of(context) == TextDirection.rtl
        ? '\u00a0'
        : ' ';
    final promptStyle = theme.textTheme.bodyMedium;
    final actionStyle = promptStyle?.copyWith(color: theme.colorScheme.primary);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Center(
        child: Text.rich(
          TextSpan(
            style: promptStyle,
            children: [
              TextSpan(text: widget.prompt),
              TextSpan(text: separator),
              TextSpan(
                text: widget.action,
                style: actionStyle,
                recognizer: _actionRecognizer,
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

bool _emailValid(String? value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '');

bool _requesterPasswordValid(String? value) =>
    value != null &&
    value.length >= 12 &&
    RegExp(r'[A-Z]').hasMatch(value) &&
    RegExp(r'[a-z]').hasMatch(value) &&
    RegExp(r'\d').hasMatch(value) &&
    RegExp(r'[^A-Za-z0-9]').hasMatch(value);

String _sessionMessage(RequesterCopy copy, SessionFailureType failure) =>
    switch (failure) {
      SessionFailureType.invalidCredentials => copy.invalidCredentials,
      SessionFailureType.denied => copy.forbidden,
      SessionFailureType.sessionExpired ||
      SessionFailureType.unauthenticated => copy.sessionExpired,
      SessionFailureType.apiUnavailable => copy.serviceUnavailable,
      _ => copy.genericError,
    };
