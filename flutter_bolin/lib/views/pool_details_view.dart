import 'package:flutter/material.dart';

import 'package:bolin_core/bolin_core.dart';
import '../factory/button_factory.dart';
import '../factory/input_factory.dart';
import '../factory/page_factory.dart';
import '../factory/status_factory.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../viewmodels/pool_details_view_model.dart';
import 'widgets/common_widgets.dart';
import 'widgets/pool_widgets.dart';
import 'widgets/view_model_builder.dart';

class PoolDetailsView extends StatelessWidget {
  final String poolId;

  const PoolDetailsView({super.key, required this.poolId});

  Future<void> _placeBet(BuildContext context, PoolDetailsViewModel vm) async {
    FocusScope.of(context).unfocus();
    final wasUpdate = vm.hasBet;
    final ok = await vm.placeBet();
    if (!ok || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(wasUpdate ? 'Aposta atualizada!' : 'Aposta registrada!'),
      ),
    );
  }

  Future<void> _manage(BuildContext context, PoolDetailsViewModel vm) async {
    final closed = await PageFactory.toClosePool(context, poolId);
    if (closed == true) await vm.load();
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PoolDetailsViewModel>(
      create: (factory) => factory.poolDetails(poolId),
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
                child: ScreenHeader(label: 'Detalhes do bolão'),
              ),
              Expanded(
                child: AsyncContent(
                  status: vm.status,
                  error: vm.error,
                  onRetry: vm.load,
                  loadingTitle: 'Carregando bolão...',
                  builder: (context) => _Content(
                    vm: vm,
                    pool: vm.pool!,
                    onPlaceBet: () => _placeBet(context, vm),
                    onManage: () => _manage(context, vm),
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
  final PoolDetailsViewModel vm;
  final Pool pool;
  final VoidCallback onPlaceBet;
  final VoidCallback onManage;

  const _Content({
    required this.vm,
    required this.pool,
    required this.onPlaceBet,
    required this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    final bets = vm.bets;
    final winnerId = pool.winnerBetId;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.medium,
        AppSpacing.screenHorizontal,
        AppSpacing.screenVertical,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'ORGANIZADO POR ${pool.organizerName.toUpperCase()}',
                style: AppTextStyles.caption,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              Formatters.shortDateTime(pool.deadline),
              style: AppTextStyles.caption,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.small),
        Text(pool.title, style: AppTextStyles.headingLarge),
        const SizedBox(height: AppSpacing.xSmall),
        Text(pool.description, style: AppTextStyles.bodySmall),
        const SizedBox(height: AppSpacing.large),
        PrizeCard(
          label: 'Prêmio total',
          amount: Formatters.currency(pool.totalPrize),
          icon: Icons.emoji_events_outlined,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        if (vm.acceptsBets)
          _BetForm(vm: vm, onSubmit: onPlaceBet)
        else if (vm.isClosed)
          _WinnerBanner(pool: pool)
        else
          const InfoNote(
            icon: Icons.hourglass_bottom,
            text: 'Apostas encerradas. Aguardando o organizador '
                'confirmar o vencedor.',
          ),
        const SizedBox(height: AppSpacing.sectionGap),
        SectionTitle(
          title: 'Participantes',
          trailing: Formatters.bets(bets.length),
        ),
        const SizedBox(height: AppSpacing.xSmall),
        if (bets.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.medium),
            child: Text(
              'Nenhuma aposta ainda. Seja o primeiro!',
              style: AppTextStyles.bodySmall,
            ),
          ),
        for (var i = 0; i < bets.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          BetTile(
            bet: bets[i],
            isMine: vm.isMine(bets[i]),
            isWinner: bets[i].id == winnerId,
          ),
        ],
        if (vm.canManage) ...[
          const SizedBox(height: AppSpacing.medium),
          Center(
            child: ButtonFactory.text(
              text: 'Gerenciar bolão',
              icon: Icons.tune,
              onPressed: onManage,
            ),
          ),
        ] else if (vm.showManageHint) ...[
          const SizedBox(height: AppSpacing.medium),
          const FootnoteText(
            icon: Icons.schedule,
            text: 'Você poderá definir o vencedor após o prazo.',
          ),
        ],
      ],
    );
  }
}

class _BetForm extends StatelessWidget {
  final PoolDetailsViewModel vm;
  final VoidCallback onSubmit;

  const _BetForm({required this.vm, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          vm.hasBet ? 'Sua aposta' : 'Faça sua aposta',
          style: AppTextStyles.title,
        ),
        const SizedBox(height: AppSpacing.medium),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: InputFactory.text(
                label: 'Seu palpite',
                hint: 'Digite seu palpite',
                labelAbove: true,
                initialValue: vm.initialPrediction,
                onChanged: vm.setPrediction,
                errorText: vm.predictionError,
                isEnabled: !vm.isSubmitting,
              ),
            ),
            const SizedBox(width: AppSpacing.medium),
            Expanded(
              flex: 2,
              child: InputFactory.number(
                label: 'Valor (R\$)',
                hint: '0,00',
                labelAbove: true,
                initialValue: vm.initialAmount,
                onChanged: vm.setAmount,
                errorText: vm.amountError,
                isEnabled: !vm.isSubmitting,
              ),
            ),
          ],
        ),
        FormErrorText(vm.formError),
        const SizedBox(height: AppSpacing.regular),
        ButtonFactory.primary(
          text: vm.hasBet ? 'Atualizar aposta' : 'Confirmar aposta',
          isLoading: vm.isSubmitting,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}

class _WinnerBanner extends StatelessWidget {
  final Pool pool;

  const _WinnerBanner({required this.pool});

  @override
  Widget build(BuildContext context) {
    final winner = pool.winnerBet;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events, color: AppColors.primary),
          const SizedBox(width: AppSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  winner == null ? 'Bolão encerrado' : winner.userName,
                  style: AppTextStyles.title,
                ),
                if (winner != null)
                  Text(winner.prediction, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          StatusFactory.finished(),
        ],
      ),
    );
  }
}
