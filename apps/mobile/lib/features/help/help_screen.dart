import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../core/account_and_help_controllers.dart';
import '../../core/auth_controller.dart';
import '../../core/logo_picker.dart';
import '../../core/onboarding_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Help & Support (design P1-25): FAQ, create ticket with up to 3 attachments
/// uploaded through UploadService, ticket list with status chips, and thread
/// showing TicketMessagePublic messages only (no internal notes ever appear).
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  final TextEditingController _subjectCtrl = TextEditingController();
  final TextEditingController _messageCtrl = TextEditingController();
  final TextEditingController _replyCtrl = TextEditingController();
  final List<({String filename, Uint8List bytes, String mime})> _attachments = [];
  String _selectedSection = 'general';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(helpControllerProvider.notifier).load();
      }
    });
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    _replyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    if (_attachments.length >= 3) return;
    try {
      final picked = await ref.read(logoPickerServiceProvider).pickAndCropSquare(LogoSource.gallery);
      if (picked == null || !mounted) return;
      setState(() {
        _attachments.add((filename: picked.filename, bytes: picked.bytes, mime: picked.mime));
      });
    } catch (_) {
      if (!mounted) return;
      AppToast.show(context, message: AppLocalizations.of(context).errorGenericBody, isError: true);
    }
  }

  Future<void> _submitTicket() async {
    final l10n = AppLocalizations.of(context);
    final subject = _subjectCtrl.text.trim();
    final message = _messageCtrl.text.trim();
    if (subject.isEmpty || message.isEmpty) {
      AppToast.show(context, message: l10n.errorGenericBody, isError: true);
      return;
    }
    final created = await ref.read(helpControllerProvider.notifier).createTicket(
          sectionCode: _selectedSection,
          subject: subject,
          message: message,
          attachments: List.of(_attachments),
        );
    if (!mounted) return;
    if (created != null) {
      _subjectCtrl.clear();
      _messageCtrl.clear();
      setState(() => _attachments.clear());
      AppToast.show(context, message: l10n.helpTicketCreated);
    } else {
      AppToast.show(context, message: l10n.errorGenericBody, isError: true);
    }
  }

  void _openThreadSheet(BuildContext context, TicketSummaryResponse summary) {
    final l10n = AppLocalizations.of(context);
    ref.read(helpControllerProvider.notifier).openTicket(summary.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final detail = ref.watch(helpControllerProvider).selectedTicket;
          final messages = (detail != null && detail.id == summary.id)
              ? detail.messages.toList()
              : const <TicketMessagePublic>[];
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                top: AppSpacing.lg,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(summary.subject, style: AppTypeScale.heading)),
                      BrandChip(
                        label: summary.status,
                        color: AppColors.accent,
                        softColor: AppColors.accentSoft,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 260),
                    child: messages.isEmpty
                        ? const AppSkeleton(height: 64)
                        : ListView.separated(
                            shrinkWrap: true,
                            itemCount: messages.length,
                            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (_, i) {
                              final msg = messages[i];
                              final isCustomer = msg.senderType == 'customer';
                              return Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: isCustomer ? AppColors.bg : AppColors.accentSoft,
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      msg.senderType.toUpperCase(),
                                      style: AppTypeScale.caption.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: isCustomer ? AppColors.ink2 : AppColors.accent,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(msg.body, style: AppTypeScale.body),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: l10n.helpReplyHint,
                    controller: _replyCtrl,
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PrimaryButton(
                    label: l10n.helpReplyCta,
                    onPressed: () async {
                      final ok = await ref
                          .read(helpControllerProvider.notifier)
                          .reply(summary.id, _replyCtrl.text);
                      if (ok && mounted) _replyCtrl.clear();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final help = ref.watch(helpControllerProvider);

    final sectionItems = help.sections.isNotEmpty
        ? help.sections.map((s) => (code: s.code, label: s.label)).toList()
        : const [
            (code: 'general', label: 'General'),
            (code: 'billing', label: 'Plans & access'),
            (code: 'editing', label: 'Editing & export'),
          ];
    final currentCode = sectionItems.any((s) => s.code == _selectedSection)
        ? _selectedSection
        : sectionItems.first.code;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.helpTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(helpControllerProvider.notifier).load(),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text(l10n.greetingByName(auth.userName), style: AppTypeScale.bodyMuted),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.helpFaqTitle, style: AppTypeScale.heading),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ExpansionTile(
                      title: Text(l10n.helpFaqQ1, style: AppTypeScale.label),
                      childrenPadding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      children: [Text(l10n.helpFaqA1, style: AppTypeScale.bodyMuted)],
                    ),
                    const Divider(height: 1),
                    ExpansionTile(
                      title: Text(l10n.helpFaqQ2, style: AppTypeScale.label),
                      childrenPadding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      children: [Text(l10n.helpFaqA2, style: AppTypeScale.bodyMuted)],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.helpCreateTicketTitle, style: AppTypeScale.heading),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: currentCode,
                      decoration: InputDecoration(
                        labelText: l10n.helpCategoryLabel,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      items: [
                        for (final s in sectionItems)
                          DropdownMenuItem(value: s.code, child: Text(s.label)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedSection = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.helpSubjectLabel,
                      controller: _subjectCtrl,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.helpMessageLabel,
                      controller: _messageCtrl,
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(l10n.helpAttachmentsNote, style: AppTypeScale.caption),
                        ),
                        TextButton.icon(
                          onPressed: _attachments.length >= 3 ? null : _pickAttachment,
                          icon: const Icon(Icons.attach_file, size: 18),
                          label: Text('${_attachments.length}/3'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              AppSpacing.minTouchTarget,
                              AppSpacing.minTouchTarget,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_attachments.isNotEmpty) ...[
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          for (var i = 0; i < _attachments.length; i++)
                            InputChip(
                              label: Text(
                                _attachments[i].filename,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onDeleted: () => setState(() => _attachments.removeAt(i)),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    PrimaryButton(
                      label: l10n.helpSubmitTicketCta,
                      isLoading: help.isSubmitting,
                      onPressed: _submitTicket,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.helpMyTicketsTitle, style: AppTypeScale.heading),
              const SizedBox(height: AppSpacing.sm),
              if (help.isLoading && help.tickets.isEmpty)
                const AppSkeleton(height: 80)
              else if (help.tickets.isEmpty)
                EmptyState(title: l10n.emptyTitle, body: l10n.reassuranceLine)
              else
                for (final t in help.tickets) ...[
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(t.subject, style: AppTypeScale.label),
                      subtitle: Text(t.sectionCode, style: AppTypeScale.caption),
                      trailing: BrandChip(
                        label: t.status,
                        color: t.status == 'resolved' || t.status == 'closed'
                            ? AppColors.ok
                            : AppColors.accent,
                        softColor: t.status == 'resolved' || t.status == 'closed'
                            ? AppColors.okSoft
                            : AppColors.accentSoft,
                      ),
                      onTap: () => _openThreadSheet(context, t),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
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
