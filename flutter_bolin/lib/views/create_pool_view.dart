import 'package:flutter/material.dart';

import '../factory/button_factory.dart';
import '../factory/input_factory.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../viewmodels/create_pool_view_model.dart';
import 'widgets/common_widgets.dart';
import 'widgets/view_model_builder.dart';

class CreatePoolView extends StatelessWidget {
  const CreatePoolView({super.key});

  /// Abre os seletores nativos de data e hora (responsabilidade da View)
  /// e repassa o resultado ao ViewModel.
  Future<void> _pickDeadline(
    BuildContext context,
    CreatePoolViewModel vm,
  ) async {
    final initial = vm.suggestedDeadline;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: vm.firstSelectableDate,
      lastDate: vm.firstSelectableDate.add(const Duration(days: 365)),
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;

    vm.setDeadline(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  Future<void> _submit(BuildContext context, CreatePoolViewModel vm) async {
    FocusScope.of(context).unfocus();
    final pool = await vm.submit();
    if (pool != null && context.mounted) Navigator.of(context).pop(pool);
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CreatePoolViewModel>(
      create: (factory) => factory.createPool(),
      builder: (context, vm) => Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                    vertical: AppSpacing.screenVertical,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ScreenHeader(label: 'Novo bolão'),
                      const SizedBox(height: AppSpacing.large),
                      const Text(
                        'Criar Novo Bolão',
                        style: AppTextStyles.headingLarge,
                      ),
                      const SizedBox(height: AppSpacing.small),
                      const Text(
                        'Reúna a turma. Defina as regras. Que vença o '
                        'melhor palpite.',
                        style: AppTextStyles.subtitle,
                      ),
                      const SizedBox(height: AppSpacing.xLarge),
                      InputFactory.text(
                        label: 'Título do evento',
                        hint: 'Ex.: Grande Final',
                        labelAbove: true,
                        onChanged: vm.setTitle,
                        errorText: vm.titleError,
                        isEnabled: !vm.isSubmitting,
                      ),
                      const SizedBox(height: AppSpacing.componentGap),
                      InputFactory.multiline(
                        label: 'Descrição / Regras',
                        hint: 'Ex.: Quem vence a disputa? O palpite '
                            'exato leva o prêmio.',
                        labelAbove: true,
                        onChanged: vm.setDescription,
                        errorText: vm.descriptionError,
                        isEnabled: !vm.isSubmitting,
                      ),
                      const SizedBox(height: AppSpacing.componentGap),
                      InputFactory.dateTime(
                        label: 'Prazo',
                        hint: 'Selecione data e hora',
                        labelAbove: true,
                        value: vm.deadlineLabel,
                        errorText: vm.deadlineError,
                        isEnabled: !vm.isSubmitting,
                        onTap: () => _pickDeadline(context, vm),
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),
                      const InfoNote(
                        text: 'As apostas fecham no prazo escolhido. '
                            'Depois, você seleciona o vencedor e '
                            'transfere o prêmio.',
                      ),
                      FormErrorText(vm.formError),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.small,
                  AppSpacing.screenHorizontal,
                  AppSpacing.regular,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ButtonFactory.primary(
                      text: 'Abrir Bolão',
                      icon: Icons.add,
                      isLoading: vm.isSubmitting,
                      onPressed: () => _submit(context, vm),
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    const FootnoteText(
                      text: 'Você mantém o controle do seu bolão.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
