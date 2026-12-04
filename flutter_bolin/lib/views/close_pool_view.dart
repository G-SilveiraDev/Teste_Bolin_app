import 'package:flutter/material.dart';

import 'package:bolin_core/bolin_core.dart';
import '../factory/button_factory.dart';
import '../factory/selection_factory.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../viewmodels/close_pool_view_model.dart';
import 'widgets/common_widgets.dart';
import 'widgets/view_model_builder.dart';

class ClosePoolView extends StatelessWidget {
  final String poolId;

  const ClosePoolView({super.key, required this.poolId});

  Future<void> _confirm(BuildContext context, ClosePoolViewModel vm) async {
    final winner = vm.selectedBet;
    final pool = vm.pool;
    if (winner == null || pool == null) return;

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Confirmar vencedor?',
          style: AppTextStyles.headingSmall,
        ),
        content: Text(
          '${winner.userName} receberá '
          '${Formatters.currency(pool.totalPrize)}. '
          'Esta ação não pode ser desfeita.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          ButtonFactory.text(
            text: 'Cancelar',
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
          ButtonFactory.primary(
            text: 'Confirmar',
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ],
      ),
    );
    if (accepted != true || !context.mounted) return;

    final ok = await vm.confirm();
    if (!ok || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Prêmio transferido para ${winner.userName}.')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ClosePoolViewModel>(
      create: (factory) => factory.closePool(poolId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.regular,
                  AppSpacing.screenHorizontal,
                  0,
                ),
                child: ScreenHeader(label: 'Administrador'),
              ),
              Expanded(
                child: AsyncContent(
                  status: vm.status,
                  error: vm.error,
                  onRetry: vm.load,
                  builder: (context) => _Content(
                    vm: vm,
                    pool: vm.pool!,
                    onConfirm: () => _confirm(context, vm),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final ClosePoolViewModel vm;
  final Pool pool;
  final VoidCallback onConfirm;

  const _Content({
    required this.vm,
    required this.pool,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final blocked = vm.blockedReason;
    final selected = vm.selectedBet;
    final bets = vm.bets;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.medium,
              AppSpacing.screenHorizontal,
              AppSpacing.regular,
            ),
            children: [
              const Text('Encerrar Bolão', style: AppTextStyles.headingLarge),
              const SizedBox(height: AppSpacing.xSmall),
              Text(
                '${pool.title} · ${pool.summary}',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: AppSpacing.large),
              PrizeCard(
                label: 'Total a distribuir',
                amount: Formatters.currency(pool.totalPrize),
                icon: Icons.verified_user_outlined,
                footerLeft: Formatters.participants(pool.participantsCount),
                footerRight: 'Prazo: ${Formatters.dateTime(pool.deadline)}',
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              const Text('Selecione o vencedor', style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.xSmall),
              const Text(
                'Confira o resultado antes de transferir o prêmio.',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.medium),
              if (blocked != null) ...[
                InfoNote(icon: Icons.block, text: blocked),
                const SizedBox(height: AppSpacing.medium),
              ],
              for (final bet in bets) ...[
                SelectionFactory.bet(
                  name: bet.userName,
                  prediction: bet.prediction,
                  initials: bet.userInitials,
                  isSelected: bet.id == vm.selectedBetId,
                  isEnabled: blocked == null && !vm.isSubmitting,
                  onTap: () => vm.select(bet.id),
                ),
                const SizedBox(height: AppSpacing.small),
              ],
            ],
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selected == null
                          ? 'Nenhum vencedor selecionado'
                          : 'Vencedor: ${selected.userName}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                  Text(
                    Formatters.currency(pool.totalPrize),
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              FormErrorText(vm.formError),
              const SizedBox(height: AppSpacing.medium),
              ButtonFactory.primary(
                text: 'Confirmar vencedor e transferir',
                icon: Icons.north_east,
                isEnabled: vm.canConfirm,
                isLoading: vm.isSubmitting,
                onPressed: onConfirm,
              ),
              const SizedBox(height: AppSpacing.medium),
              const FootnoteText(
                text: 'Transferência única. Esta ação não pode ser desfeita.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
