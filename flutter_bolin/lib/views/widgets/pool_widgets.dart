import 'package:flutter/material.dart';

import 'package:bolin_core/bolin_core.dart';
import '../../factory/avatar_factory.dart';
import '../../factory/card_factory.dart';
import '../../factory/status_factory.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../view_model/status_view_model.dart';

/// Card da lista "Meus Bolões", montado com o CardFactory do DS.
class PoolCard extends StatelessWidget {
  final Pool pool;
  final DateTime now;
  final VoidCallback onTap;

  const PoolCard({
    super.key,
    required this.pool,
    required this.now,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final deadlinePrefix =
        pool.isDeadlinePassed(now) ? 'Encerrou' : 'Encerra';

    return CardFactory.create(
      onTap: onTap,
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.surfaceSecondary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        ),
        child: Icon(
          pool.isClosed ? Icons.flag_outlined : Icons.emoji_events_outlined,
          size: 18,
          color: AppColors.textPrimary,
        ),
      ),
      title: pool.title,
      subtitle: pool.summary,
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.schedule,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xSmall),
              Expanded(
                child: Text(
                  '$deadlinePrefix ${Formatters.dateTime(pool.deadline)}',
                  style: AppTextStyles.bodySmall,
                ),
              ),
              if (pool.isClosed)
                StatusFactory.finished()
              else if (pool.awaitingWinner(now))
                StatusFactory.create(
                  text: 'Aguardando vencedor',
                  type: StatusType.pending,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          Text('PRÊMIO TOTAL', style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.xSmall),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  Formatters.currency(pool.totalPrize),
                  style: AppTextStyles.moneyMedium,
                ),
              ),
              Text(
                Formatters.participants(pool.participantsCount),
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Linha de participante: avatar, nome, palpite e valor.
class BetTile extends StatelessWidget {
  final Bet bet;
  final bool isMine;
  final bool isWinner;

  const BetTile({
    super.key,
    required this.bet,
    this.isMine = false,
    this.isWinner = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
      child: Row(
        children: [
          AvatarFactory.create(
            initials: bet.userInitials,
            size: 36,
            highlighted: isWinner,
          ),
          const SizedBox(width: AppSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        isMine ? '${bet.userName} (você)' : bet.userName,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isWinner) ...[
                      const SizedBox(width: AppSpacing.xSmall),
                      const Icon(
                        Icons.emoji_events,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(bet.prediction, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Text(
            Formatters.currency(bet.amount),
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
