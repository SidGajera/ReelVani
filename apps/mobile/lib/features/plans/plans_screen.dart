import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/account_and_help_controllers.dart';
import '../../core/auth_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Plans screen (provider-neutral, billing OFF in pilot).
/// Shows current plan, usage this month, limits, and watermark rule.
/// Upgrade opens a Talk to us support ticket (no payment screens).
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(studioHomeProvider.notifier).load();
      }
    });
  }

  Future<void> _openTalkToUs() async {
    final l10n = AppLocalizations.of(context);
    final msgCtrl = TextEditingController();
    final submit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.plansTalkToUsCta),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.plansPilotNote, style: AppTypeScale.bodyMuted),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.helpMessageLabel,
              controller: msgCtrl,
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
            ),
            child: Text(l10n.cancelCta),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
            ),
            child: Text(l10n.helpSubmitTicketCta),
          ),
        ],
      ),
    );
    final note = msgCtrl.text.trim();
    msgCtrl.dispose();
    if (submit != true || !mounted) return;

    final created = await ref.read(helpControllerProvider.notifier).createTicket(
          sectionCode: 'billing',
          subject: l10n.plansTalkToUsCta,
          message: note.isEmpty ? l10n.plansPilotNote : note,
        );
    if (!mounted) return;
    if (created != null) {
      AppToast.show(context, message: l10n.helpTicketCreated);
      context.push('/help');
    } else {
      AppToast.show(context, message: l10n.errorGenericBody, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final home = ref.watch(studioHomeProvider);
    final usage = home.usage;
    final helpState = ref.watch(helpControllerProvider);

    final planLabel = usage?.planCode ?? 'free';
    final limit = usage?.limit;
    final used = usage?.used ?? 0;
    final remaining = limit == null ? null : (limit - used).clamp(0, limit);
    final watermarkFree = usage?.watermarkFree ?? false;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.plansTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(studioHomeProvider.notifier).load(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.greetingByName(auth.userName), style: AppTypeScale.bodyMuted),
                const SizedBox(height: AppSpacing.md),
                if (home.isLoading && usage == null)
                  const AppSkeleton(height: 140)
                else
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                l10n.plansCurrentLabel(planLabel.toUpperCase()),
                                style: AppTypeScale.heading,
                              ),
                            ),
                            BrandChip(
                              label: planLabel.toUpperCase(),
                              color: watermarkFree ? AppColors.ok : AppColors.accent,
                              softColor: watermarkFree ? AppColors.okSoft : AppColors.accentSoft,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          remaining == null
                              ? l10n.generateQuotaUnlimited
                              : l10n.generateQuotaLeft(remaining),
                          style: AppTypeScale.body,
                        ),
                        if (usage != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '$used / ${limit ?? '∞'} · ${usage.maxMinutesPerVideo} min max',
                            style: AppTypeScale.caption.copyWith(color: AppColors.ink2),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Icon(
                              watermarkFree ? Icons.verified_outlined : Icons.info_outline,
                              size: 18,
                              color: watermarkFree ? AppColors.ok : AppColors.ink2,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                watermarkFree
                                    ? l10n.plansWatermarkFree
                                    : l10n.plansWatermarkFreePlan,
                                style: AppTypeScale.bodyMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.plansPilotNote, style: AppTypeScale.bodyMuted),
                      const SizedBox(height: AppSpacing.md),
                      PrimaryButton(
                        label: l10n.plansTalkToUsCta,
                        isLoading: helpState.isSubmitting,
                        onPressed: _openTalkToUs,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.reassuranceLine,
                  style: AppTypeScale.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
