import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:rede_campo_online/app/router.dart';
import 'package:rede_campo_online/core/global/injection.dart';
import 'package:rede_campo_online/core/ui/buttons/custom_button.dart';
import 'package:rede_campo_online/core/ui/forms/custom_text_field.dart';
import 'package:rede_campo_online/core/ui/theme/custom_colors.dart';
import 'package:rede_campo_online/core/utils/formatters.dart';
import 'package:rede_campo_online/features/login/stores/login_store.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final loginStore = getIt<LoginStore>();

  @override
  void initState() {
    super.initState();
    loginStore.clearError();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await loginStore.submit(
      _emailController.text,
      _passwordController.text,
    );
    if (ok && mounted) context.go(AppRoutes.admin);
  }

  /// Esconde o aviso de erro assim que o usuário corrige os dados.
  void _clearErrorOnEdit() {
    if (loginStore.errorMessage != null) loginStore.clearError();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            label: 'E-mail',
            controller: _emailController,
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _clearErrorOnEdit(),
            validator: (value) {
              final v = value?.trim() ?? '';
              if (v.isEmpty) return 'Informe o e-mail';
              if (!v.isEmailValid()) return 'E-mail inválido';
              return null;
            },
          ),
          const SizedBox(height: 16),
          Observer(
            builder: (_) => CustomTextField(
              label: 'Senha',
              controller: _passwordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: loginStore.obscurePassword,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              suffixIcon: IconButton(
                icon: Icon(
                  loginStore.obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: CustomColors.midnight_slate.withOpacity(0.45),
                  size: 20,
                ),
                onPressed: loginStore.togglePasswordVisibility,
              ),
              onChanged: (_) => _clearErrorOnEdit(),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Informe a senha';
                return null;
              },
              onFieldSubmitted: (_) {
                if (!loginStore.loading) _handleSubmit();
              },
            ),
          ),
          Observer(
            builder: (_) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, -0.15),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: loginStore.errorMessage == null
                        ? const SizedBox(
                            key: ValueKey('no-error'),
                            width: double.infinity,
                          )
                        : Padding(
                            key: ValueKey(loginStore.errorMessage),
                            padding: const EdgeInsets.only(top: 16),
                            child: _LoginErrorBanner(
                              message: loginStore.errorMessage!,
                              onDismiss: loginStore.clearError,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 28),
                if (loginStore.loading)
                  const Center(
                    child: CircularProgressIndicator(
                      color: CustomColors.copper_spice,
                      strokeWidth: 2.5,
                    ),
                  )
                else
                  CustomButton(
                    width: double.infinity,
                    color: CustomColors.copper_spice,
                    text: 'Entrar',
                    textColor: Colors.white,
                    borderRadius: 10,
                    function: _handleSubmit,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Aviso de falha no login: título curto, explicação e botão para fechar.
class _LoginErrorBanner extends StatelessWidget {
  const _LoginErrorBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        decoration: BoxDecoration(
          color: CustomColors.danger_surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: CustomColors.danger_red.withOpacity(0.25),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: CustomColors.danger_red.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                color: CustomColors.danger_red,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Não foi possível entrar',
                      style: TextStyle(
                        color: CustomColors.danger_red,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: TextStyle(
                        color: CustomColors.midnight_slate.withOpacity(0.8),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              tooltip: 'Fechar aviso',
              visualDensity: VisualDensity.compact,
              splashRadius: 16,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: CustomColors.midnight_slate.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
