import 'package:flutter/material.dart';

import '../factory/button_factory.dart';
import '../factory/input_factory.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../viewmodels/auth_view_model.dart';
import 'widgets/common_widgets.dart';
import 'widgets/view_model_builder.dart';

/// Placeholder: envio simulado do link de recuperação.
class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<AuthViewModel>(
      create: (factory) => factory.auth(),
      builder: (context, vm) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: AppSpacing.screenVertical,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ScreenHeader(label: 'Recuperar senha'),
                const SizedBox(height: AppSpacing.large),
                const Text('Esqueceu a senha?',
                    style: AppTextStyles.headingLarge),
                const SizedBox(height: AppSpacing.small),
                const Text(
                  'Informe seu e-mail e enviaremos um link para '
                  'redefinir sua senha.',
                  style: AppTextStyles.subtitle,
                ),
                const SizedBox(height: AppSpacing.large),
                if (vm.resetSent)
                  const InfoNote(
                    icon: Icons.mark_email_read_outlined,
                    text: 'Se o e-mail estiver cadastrado, você receberá '
                        'as instruções em instantes.',
                  )
                else ...[
                  InputFactory.email(
                    label: 'E-mail',
                    hint: 'voce@exemplo.com',
                    labelAbove: true,
                    onChanged: vm.setEmail,
                    errorText: vm.emailError,
                    isEnabled: !vm.isSubmitting,
                  ),
                  FormErrorText(vm.formError),
                  const SizedBox(height: AppSpacing.large),
                  ButtonFactory.primary(
                    text: 'Enviar link',
                    isLoading: vm.isSubmitting,
                    onPressed: vm.sendPasswordReset,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
