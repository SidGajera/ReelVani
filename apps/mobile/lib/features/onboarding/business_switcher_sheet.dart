import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../core/onboarding_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'brand_memory_helpers.dart';

/// Header pill button that opens the Business Switcher bottom sheet.
class BusinessSwitcherHeaderButton extends ConsumerWidget {
  const BusinessSwitcherHeaderButton({
    super.key,
    required this.onAddBusiness,
    required this.onEditBusiness,
  });

  final VoidCallback onAddBusiness;
  final ValueChanged<BusinessResponse> onEditBusiness;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final active = state.activeBusiness;
    final tint = parseBrandHex(active?.brandTintHex);
    final label = active?.name ?? AppLocalizations.of(context).businessSwitcherTitle;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: () => BusinessSwitcherSheet.show(
          context,
          onAddBusiness: onAddBusiness,
          onEditBusiness: onEditBusiness,
        ),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypeScale.label,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, size: 20, color: AppColors.ink2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet listing all businesses with each business's own memory chips,
/// plus Add business, Edit business, and Archive business actions.
class BusinessSwitcherSheet extends ConsumerWidget {
  const BusinessSwitcherSheet({
    super.key,
    required this.onAddBusiness,
    required this.onEditBusiness,
  });

  final VoidCallback onAddBusiness;
  final ValueChanged<BusinessResponse> onEditBusiness;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onAddBusiness,
    required ValueChanged<BusinessResponse> onEditBusiness,
  }) {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet.show<void>(
      context: context,
      title: l10n.businessSwitcherTitle,
      child: BusinessSwitcherSheet(
        onAddBusiness: onAddBusiness,
        onEditBusiness: onEditBusiness,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingControllerProvider);
    final businesses = state.businesses;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 440),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (businesses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(l10n.noBusinessesYet, style: AppTypeScale.bodyMuted),
              ),
            for (final biz in businesses) ...[
              _BusinessSwitcherTile(
                business: biz,
                isActive: state.activeBusiness?.id == biz.id,
                memoryItems: state.memoryFor(biz.id),
                onSelect: () async {
                  await ref.read(onboardingControllerProvider.notifier).switchBusiness(biz.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
                onEdit: () {
                  Navigator.of(context).pop();
                  onEditBusiness(biz);
                },
                onArchive: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: Text(l10n.archiveConfirmTitle),
                      content: Text(l10n.archiveConfirmBody),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dCtx).pop(false),
                          child: Text(l10n.cancelCta),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(dCtx).pop(true),
                          child: Text(
                            l10n.archiveBusinessCta,
                            style: const TextStyle(color: AppColors.danger),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await ref.read(onboardingControllerProvider.notifier).archiveBusiness(biz.id);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(
              label: l10n.addBusinessCta,
              onPressed: () {
                Navigator.of(context).pop();
                onAddBusiness();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessSwitcherTile extends StatelessWidget {
  const _BusinessSwitcherTile({
    required this.business,
    required this.isActive,
    required this.memoryItems,
    required this.onSelect,
    required this.onEdit,
    required this.onArchive,
  });

  final BusinessResponse business;
  final bool isActive;
  final List<BrandMemoryItem> memoryItems;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tint = parseBrandHex(business.brandTintHex);

    return Container(
      decoration: BoxDecoration(
        color: isActive ? AppColors.okSoft : AppColors.bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: isActive ? tint : AppColors.line, width: isActive ? 1.5 : 1),
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(business.name, style: AppTypeScale.label),
                  ),
                  if (isActive)
                    Text(
                      l10n.activeBusinessBadge,
                      style: AppTypeScale.caption.copyWith(
                        color: tint,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              if (memoryItems.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final item in memoryItems)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: item.locked == true ? AppColors.accentSoft : AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (item.locked == true) ...[
                              const Icon(Icons.lock_outline, size: 12, color: AppColors.accent),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                formatMemoryChipLabel(l10n, item),
                                style: AppTypeScale.caption.copyWith(
                                  color: item.locked == true ? AppColors.accent : AppColors.ink2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: Text(l10n.editBusinessCta),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onArchive,
                    icon: const Icon(Icons.archive_outlined, size: 16, color: AppColors.danger),
                    label: Text(
                      l10n.archiveBusinessCta,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
