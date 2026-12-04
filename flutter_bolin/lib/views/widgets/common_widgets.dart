import 'package:flutter/material.dart';

import 'package:bolin_core/bolin_core.dart';
import '../../core/base_view_model.dart';
import '../../factory/feedback_factory.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Barra superior: voltar + rótulo à direita em caixa alta.
class ScreenHeader extends StatelessWidget {
  final String label;
  final VoidCallback? onBack;

  const ScreenHeader({super.key, required this.label, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Voltar',
          padding: EdgeInsets.zero,
          alignment: Alignment.centerLeft,
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: onBack ?? () => Navigator.of(context).maybePop(),
        ),
        const Spacer(),
        Text(label.toUpperCase(), style: AppTextStyles.caption),
      ],
    );
  }
}

/// Título de seção com contador opcional à direita.
class SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;

  const SectionTitle({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppTextStyles.title)),
        if (trailing != null) Text(trailing!, style: AppTextStyles.caption),
      ],
    );
  }
}

/// Card de destaque com o valor do prêmio.
class PrizeCard extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;
  final String? footerLeft;
  final String? footerRight;

  const PrizeCard({
    super.key,
    required this.label,
    required this.amount,
    required this.icon,
    this.footerLeft,
    this.footerRight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.bodySmall),
                    const SizedBox(height: AppSpacing.xSmall),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(amount, style: AppTextStyles.moneyLarge),
                    ),
                  ],
                ),
              ),
              Icon(icon, color: AppColors.textSecondary, size: 28),
            ],
          ),
          if (footerLeft != null || footerRight != null) ...[
            const SizedBox(height: AppSpacing.small),
            Row(
              children: [
                Expanded(
                  child: Text(footerLeft ?? '', style: AppTextStyles.caption),
                ),
                Text(footerRight ?? '', style: AppTextStyles.caption),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Aviso informativo (ícone + texto) em superfície neutra.
class InfoNote extends StatelessWidget {
  final String text;
  final IconData icon;

  const InfoNote({
    super.key,
    required this.text,
    this.icon = Icons.info_outline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.small),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}

/// Linha de rodapé com ícone + legenda centralizada.
class FootnoteText extends StatelessWidget {
  final String text;
  final IconData icon;

  const FootnoteText({
    super.key,
    required this.text,
    this.icon = Icons.lock_outline,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 12, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.xSmall),
        Flexible(
          child: Text(
            text,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

/// Mensagem de erro de formulário.
class FormErrorText extends StatelessWidget {
  final String? message;

  const FormErrorText(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.small),
      child: Text(
        message!,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
      ),
    );
  }
}

/// Alterna entre loading, erro (FeedbackComponent) e conteúdo
/// a partir do [ViewStatus] do ViewModel.
class AsyncContent extends StatelessWidget {
  final ViewStatus status;
  final AppException? error;
  final VoidCallback onRetry;
  final WidgetBuilder builder;
  final String loadingTitle;

  const AsyncContent({
    super.key,
    required this.status,
    required this.error,
    required this.onRetry,
    required this.builder,
    this.loadingTitle = 'Carregando...',
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ViewStatus.idle:
      case ViewStatus.loading:
        return _centered(FeedbackFactory.loading(title: loadingTitle));
      case ViewStatus.error:
        return _centered(_errorFeedback());
      case ViewStatus.success:
        return builder(context);
    }
  }

  Widget _errorFeedback() {
    final e = error ?? AppException.service();
    switch (e.type) {
      case AppErrorType.noConnection:
        return FeedbackFactory.noConnection(onRetry: onRetry);
      case AppErrorType.timeout:
        return FeedbackFactory.timeout(onRetry: onRetry);
      case AppErrorType.service:
        return FeedbackFactory.serviceError(onRetry: onRetry);
      case AppErrorType.validation:
      case AppErrorType.unauthorized:
      case AppErrorType.notFound:
        return FeedbackFactory.serviceError(
          title: 'Não foi possível abrir',
          message: e.message,
          onRetry: onRetry,
        );
    }
  }

  Widget _centered(Widget child) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        child: child,
      ),
    );
  }
}

/// Layout das telas de autenticação: conteúdo centralizado com largura
/// máxima. Em telas largas (web/desktop) o formulário ganha um cartão;
/// no celular ocupa a largura toda, como antes.
class CenteredFormLayout extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  /// A partir desta largura de tela o formulário é exibido em cartão.
  static const double cardBreakpoint = 600;

  const CenteredFormLayout({
    super.key,
    required this.child,
    this.maxWidth = 420,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= cardBreakpoint;

    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: isWide
          ? Container(
              padding: const EdgeInsets.all(AppSpacing.xLarge),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                border: Border.all(color: AppColors.border),
              ),
              child: child,
            )
          : child,
    );

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.screenVertical,
          ),
          child: content,
        ),
      ),
    );
  }
}
