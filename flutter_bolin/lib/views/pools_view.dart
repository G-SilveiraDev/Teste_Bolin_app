import 'package:flutter/material.dart';

import '../core/app_info.dart';
import 'package:bolin_core/bolin_core.dart';
import '../factory/avatar_factory.dart';
import '../factory/page_factory.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../viewmodels/pools_view_model.dart';
import 'widgets/common_widgets.dart';
import 'widgets/pool_widgets.dart';
import 'widgets/view_model_builder.dart';

class PoolsView extends StatelessWidget {
  const PoolsView({super.key});

  Future<void> _openPool(
    BuildContext context,
    PoolsViewModel vm,
    Pool pool,
  ) async {
    await PageFactory.toPoolDetails(context, pool.id);
    await vm.refresh();
  }

  Future<void> _createPool(BuildContext context, PoolsViewModel vm) async {
    final created = await PageFactory.toCreatePool(context);
    if (created == null || !context.mounted) return;
    vm.refresh();
    await _openPool(context, vm, created);
  }

  Future<void> _openMenu(BuildContext context, PoolsViewModel vm) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(vm.user?.name ?? '', style: AppTextStyles.title),
              subtitle: Text(
                vm.user?.email ?? '',
                style: AppTextStyles.bodySmall,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: Text(
                'Sair',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.error,
                ),
              ),
              onTap: () => Navigator.pop(sheetContext, 'logout'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted) return;
    if (action == 'logout') {
      await vm.signOut();
      if (context.mounted) PageFactory.toLogin(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PoolsViewModel>(
      create: (factory) => factory.pools(),
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        floatingActionButton: FloatingActionButton(
          tooltip: 'Criar bolão',
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          onPressed: () => _createPool(context, vm),
          child: const Icon(Icons.add),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.screenVertical,
                  AppSpacing.screenHorizontal,
                  AppSpacing.regular,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BEM-VINDO, ${vm.greetingName.toUpperCase()}',
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: AppSpacing.xSmall),
                          const Text(
                            'Meus Bolões',
                            style: AppTextStyles.headingLarge,
                          ),
                        ],
                      ),
                    ),
                    AvatarFactory.profile(
                      initials: vm.userInitials,
                      onTap: () => _openMenu(context, vm),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AsyncContent(
                  status: vm.status,
                  error: vm.error,
                  onRetry: vm.load,
                  loadingTitle: 'Carregando bolões...',
                  builder: (context) => RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: vm.refresh,
                    child: _PoolList(
                      vm: vm,
                      onOpen: (pool) => _openPool(context, vm, pool),
                    ),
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

class _PoolList extends StatelessWidget {
  final PoolsViewModel vm;
  final ValueChanged<Pool> onOpen;

  const _PoolList({required this.vm, required this.onOpen});

  List<Widget> _section(String title, List<Pool> pools) {
    return [
      SectionTitle(title: title, trailing: Formatters.pools(pools.length)),
      const SizedBox(height: AppSpacing.medium),
      for (final pool in pools) ...[
        PoolCard(pool: pool, now: vm.now, onTap: () => onOpen(pool)),
        const SizedBox(height: AppSpacing.cardGap),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final active = vm.activePools;
    final closed = vm.closedPools;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        0,
        AppSpacing.screenHorizontal,
        AppSpacing.huge * 2,
      ),
      children: [
        if (vm.isEmpty)
          const InfoNote(
            icon: Icons.emoji_events_outlined,
            text: 'Você ainda não tem bolões. Toque em + para criar o '
                'primeiro e chamar a turma.',
          ),
        if (active.isNotEmpty) ..._section('Em andamento', active),
        if (closed.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.medium),
          ..._section('Encerrados', closed),
        ],
        const SizedBox(height: AppSpacing.large),
        const Text(AppInfo.tagline, style: AppTextStyles.caption),
      ],
    );
  }
}
