import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth_controller.dart';
import '../../core/onboarding_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'brand_memory_helpers.dart';

/// Brand memory screen: tone, caption style, and the locked "Never blame customers" rule.
class BrandMemoryScreen extends ConsumerStatefulWidget {
  const BrandMemoryScreen({super.key, this.onSaved});

  final VoidCallback? onSaved;

  @override
  ConsumerState<BrandMemoryScreen> createState() => _BrandMemoryScreenState();
}

class _BrandMemoryScreenState extends ConsumerState<BrandMemoryScreen> {
  String _tone = 'warm';
  String _captionStyle = 'clean_bottom';
  String? _hydratedForBusinessId;

  void _hydrateFromState(OnboardingState state) {
    final active = state.activeBusiness;
    if (active == null || _hydratedForBusinessId == active.id) return;
    final items = state.memoryFor(active.id);
    for (final item in items) {
      if (item.key == 'tone') {
        final v = readMemoryString(item, 'value');
        if (v.isNotEmpty) _tone = v;
      } else if (item.key == 'caption_style') {
        final p = readMemoryString(item, 'preset');
        if (p.isNotEmpty) _captionStyle = p;
      }
    }
    _hydratedForBusinessId = active.id;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final state = ref.watch(onboardingControllerProvider);
    _hydrateFromState(state);

    final displayName = state.profile?.firstName?.trim().isNotEmpty == true
        ? state.profile!.firstName!.trim()
        : auth.userName;
    final active = state.activeBusiness;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.brandMemoryTitle)),
      body: SafeArea(
        child: active == null
            ? EmptyState(title: l10n.emptyTitle, body: l10n.noBusinessesYet)
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.greetingByName(displayName), style: AppTypeScale.heading),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.brandMemorySubtitle, style: AppTypeScale.bodyMuted),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.memoryToneLabel, style: AppTypeScale.label),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              _ChoicePill(
                                label: l10n.toneWarm,
                                selected: _tone == 'warm',
                                onTap: () => setState(() => _tone = 'warm'),
                              ),
                              _ChoicePill(
                                label: l10n.toneFriendly,
                                selected: _tone == 'friendly',
                                onTap: () => setState(() => _tone = 'friendly'),
                              ),
                              _ChoicePill(
                                label: l10n.toneProfessional,
                                selected: _tone == 'professional',
                                onTap: () => setState(() => _tone = 'professional'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(l10n.memoryCaptionStyleLabel, style: AppTypeScale.label),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              _ChoicePill(
                                label: l10n.captionCleanBottom,
                                selected: _captionStyle == 'clean_bottom',
                                onTap: () => setState(() => _captionStyle = 'clean_bottom'),
                              ),
                              _ChoicePill(
                                label: l10n.captionWarmPill,
                                selected: _captionStyle == 'warm_pill',
                                onTap: () => setState(() => _captionStyle = 'warm_pill'),
                              ),
                              _ChoicePill(
                                label: l10n.captionCrispCard,
                                selected: _captionStyle == 'crisp_card',
                                onTap: () => setState(() => _captionStyle = 'crisp_card'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Row(
                        children: [
                          const Icon(Icons.lock_outline, color: AppColors.accent),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.memoryRulesTitle, style: AppTypeScale.caption),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.ruleNeverBlameCustomers,
                                  style: AppTypeScale.label,
                                ),
                              ],
                            ),
                          ),
                          BrandChip(
                            label: l10n.lockedRuleLabel,
                            color: AppColors.accent,
                            softColor: AppColors.accentSoft,
                          ),
                        ],
                      ),
                    ),
                    if (state.errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        state.errorMessage!,
                        style: AppTypeScale.bodyMuted.copyWith(color: AppColors.danger),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(
                      label: l10n.saveMemoryCta,
                      isLoading: state.isSaving,
                      onPressed: () async {
                        final ok = await ref
                            .read(onboardingControllerProvider.notifier)
                            .saveBrandMemory(
                              businessId: active.id,
                              tone: _tone,
                              captionStyle: _captionStyle,
                            );
                        if (ok && context.mounted) {
                          AppToast.show(context, message: l10n.savedToast);
                          widget.onSaved?.call();
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.reassuranceLine,
                      style: AppTypeScale.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.okSoft,
      labelStyle: AppTypeScale.label.copyWith(
        color: selected ? AppColors.ok : AppColors.ink,
      ),
      side: BorderSide(color: selected ? AppColors.ok : AppColors.line),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      onSelected: (_) => onTap(),
    );
  }
}
