import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/account_and_help_controllers.dart';
import '../../core/auth_controller.dart';
import '../../core/config.dart';
import '../../core/consent_controller.dart';
import '../../core/locale_controller.dart';
import '../../core/onboarding_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/business_switcher_sheet.dart';

/// Account screen (design P1-25c): edit profile, business switcher, notification toggle,
/// immediate language switch (en, hi, gu, mr), active devices (list + revoke), logout,
/// Privacy/Terms in-app browser, and in-app Delete account with OTP re-confirm.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(accountControllerProvider.notifier).load();
      }
    });
  }

  String _legalUrl(String path) {
    final base = AppConfig.apiBaseUrl;
    final parsed = Uri.tryParse(base);
    if (parsed != null && parsed.hasScheme && parsed.host.isNotEmpty) {
      return parsed.replace(path: path, query: null, fragment: null).toString();
    }
    return '';
  }

  Future<void> _openLegal(String path) async {
    final url = _legalUrl(path);
    if (url.isEmpty) return;
    await ref.read(inAppBrowserProvider).openUrl(url);
  }

  Future<void> _openDeleteDialog() async {
    final l10n = AppLocalizations.of(context);
    final otpCtrl = TextEditingController();
    final auth = ref.read(authControllerProvider);
    final profilePhone = ref.read(onboardingControllerProvider).profile?.phoneE164 ?? '';
    final phone = auth.phoneE164.isNotEmpty ? auth.phoneE164 : profilePhone;

    await showDialog<void>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final acct = ref.watch(accountControllerProvider);
          final authState = ref.watch(authControllerProvider);
          return AlertDialog(
            title: Text(l10n.accountDeleteTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.accountDeleteGraceBody, style: AppTypeScale.bodyMuted),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    label: l10n.accountDeleteSendOtpCta,
                    isLoading: authState.isSubmitting,
                    onPressed: phone.isEmpty
                        ? null
                        : () => ref.read(authControllerProvider.notifier).requestOtp(phone),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: l10n.accountDeleteOtpLabel,
                    controller: otpCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  if (acct.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      acct.errorMessage!,
                      style: AppTypeScale.caption.copyWith(color: AppColors.danger),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: TextButton.styleFrom(
                  minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                ),
                child: Text(l10n.cancelCta),
              ),
              TextButton(
                onPressed: acct.isDeleting
                    ? null
                    : () async {
                        final ok = await ref
                            .read(accountControllerProvider.notifier)
                            .confirmDeleteAccount(otpCode: otpCtrl.text);
                        if (ok && ctx.mounted) {
                          Navigator.of(ctx).pop();
                        }
                      },
                style: TextButton.styleFrom(
                  minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                ),
                child: Text(
                  l10n.accountDeleteConfirmCta,
                  style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          );
        },
      ),
    );
    otpCtrl.dispose();
  }

  static String _localeLabel(String code) {
    return switch (code) {
      'en' => 'English',
      'hi' => 'हिन्दी',
      'gu' => 'ગુજરાતી',
      'mr' => 'मराठी',
      _ => code,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final acct = ref.watch(accountControllerProvider);
    final consent = ref.watch(consentControllerProvider);
    final locale = ref.watch(localeControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(l10n.greetingByName(auth.userName), style: AppTypeScale.heading),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(l10n.accountEditProfile, style: AppTypeScale.label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/profile'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.storefront_outlined),
                    title: Text(l10n.businessSwitcherTitle, style: AppTypeScale.label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => BusinessSwitcherSheet.show(
                      context,
                      onAddBusiness: () => context.push('/profile'),
                      onEditBusiness: (_) => context.push('/profile'),
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined),
                    title: Text(l10n.accountNotifications, style: AppTypeScale.label),
                    value: acct.notificationsEnabled,
                    onChanged: (v) =>
                        ref.read(accountControllerProvider.notifier).setNotificationsEnabled(v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    key: const Key('settings_toggle_analytics'),
                    secondary: const Icon(Icons.insights_outlined),
                    title: Text(l10n.consentAnalyticsLabel, style: AppTypeScale.label),
                    subtitle: Text(l10n.consentAnalyticsDesc, style: AppTypeScale.caption),
                    value: consent.analyticsEnabled,
                    onChanged: (v) =>
                        ref.read(consentControllerProvider.notifier).setAnalyticsEnabled(v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    key: const Key('settings_toggle_crash'),
                    secondary: const Icon(Icons.bug_report_outlined),
                    title: Text(l10n.consentCrashLabel, style: AppTypeScale.label),
                    subtitle: Text(l10n.consentCrashDesc, style: AppTypeScale.caption),
                    value: consent.crashReportsEnabled,
                    onChanged: (v) =>
                        ref.read(consentControllerProvider.notifier).setCrashReportsEnabled(v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.accountLanguageLabel, style: AppTypeScale.label),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final code in kSupportedLocaleCodes)
                        ChoiceChip(
                          label: Text(_localeLabel(code)),
                          selected: locale.languageCode == code,
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          onSelected: (_) =>
                              ref.read(localeControllerProvider.notifier).setLocaleCode(code),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.accountActiveDevices, style: AppTypeScale.label),
            const SizedBox(height: AppSpacing.xs),
            if (acct.isLoadingSessions && acct.sessions.isEmpty)
              const AppSkeleton(height: 64)
            else if (acct.sessions.isEmpty)
              AppCard(
                child: Text(l10n.emptyTitle, style: AppTypeScale.bodyMuted),
              )
            else
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < acct.sessions.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.devices_outlined),
                        title: Text(
                          acct.sessions[i].device ?? acct.sessions[i].platform ?? acct.sessions[i].id,
                          style: AppTypeScale.body,
                        ),
                        subtitle: Text(
                          acct.sessions[i].appVersion ?? '',
                          style: AppTypeScale.caption,
                        ),
                        trailing: TextButton(
                          onPressed: () => ref
                              .read(accountControllerProvider.notifier)
                              .revokeSession(acct.sessions[i].id),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              AppSpacing.minTouchTarget,
                              AppSpacing.minTouchTarget,
                            ),
                          ),
                          child: Text(
                            l10n.accountRevokeCta,
                            style: const TextStyle(color: AppColors.danger),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(l10n.accountPrivacyCta, style: AppTypeScale.label),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _openLegal('/privacy'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(l10n.accountTermsCta, style: AppTypeScale.label),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _openLegal('/terms'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SecondaryButton(
              label: l10n.accountLogoutCta,
              onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: _openDeleteDialog,
              style: TextButton.styleFrom(
                minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
              ),
              child: Text(
                l10n.accountDeleteCta,
                style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700),
              ),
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
    );
  }
}
