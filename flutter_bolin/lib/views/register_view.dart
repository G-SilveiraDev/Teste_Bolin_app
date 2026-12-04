import 'package:flutter/material.dart';

import '../factory/button_factory.dart';
import '../factory/input_factory.dart';
import '../factory/page_factory.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../viewmodels/auth_view_model.dart';
import 'widgets/common_widgets.dart';
import 'widgets/view_model_builder.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  Future<void> _signUp(BuildContext context, AuthViewModel vm) async {
    FocusScope.of(context).unfocus();
    final ok = await vm.signUp();
    if (ok && context.mounted) PageFactory.toPools(context);
  }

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
                const ScreenHeader(label: 'Nova conta'),
                const SizedBox(height: AppSpacing.large),
                const Text('Criar conta', style: AppTextStyles.headingLarge),
                const SizedBox(height: AppSpacing.small),
                const Text(
                  'Cadastre-se para criar e participar de bolões.',
                  style: AppTextStyles.subtitle,
                ),
                const SizedBox(height: AppSpacing.large),
                InputFactory.text(
                  label: 'Nome',
                  hint: 'Seu nome completo',
                  labelAbove: true,
                  onChanged: vm.setName,
                  errorText: vm.nameError,
                  isEnabled: !vm.isSubmitting,
                ),
                const SizedBox(height: AppSpacing.componentGap),
                InputFactory.email(
                  label: 'E-mail',
                  hint: 'voce@exemplo.com',
                  labelAbove: true,
                  onChanged: vm.setEmail,
                  errorText: vm.emailError,
                  isEnabled: !vm.isSubmitting,
                ),
                const SizedBox(height: AppSpacing.componentGap),
                InputFactory.password(
                  label: 'Senha',
                  hint: 'Mínimo de 6 caracteres',
                  labelAbove: true,
                  onChanged: vm.setPassword,
                  errorText: vm.passwordError,
                  isEnabled: !vm.isSubmitting,
                ),
                FormErrorText(vm.formError),
                const SizedBox(height: AppSpacing.large),
                ButtonFactory.primary(
                  text: 'Criar conta',
                  isLoading: vm.isSubmitting,
                  onPressed: () => _signUp(context, vm),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
