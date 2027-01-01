import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../core/auth_controller.dart';
import '../../core/editor_controller.dart';
import '../../core/onboarding_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'policy_and_export_sheets.dart';
import 'tool_sheets.dart';

/// P1-07 non-destructive editor screen: server low-res preview on Obsidian 9:16 stage,
/// timeline strip with scrub + play/pause, undo/redo, Saved/Conflict states, crash recovery,
/// smart suggestions (Apply/Dismiss), 7 tool sheets, Policy Shield, and plan-aware Export sheet.
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(editorControllerProvider(widget.projectId).notifier).load(autoAnalyze: true);
    });
  }

  void _openToolSheet(BuildContext context, EditorToolKind tool) {
    final ctrl = ref.read(editorControllerProvider(widget.projectId).notifier);
    ctrl.openTool(tool);
    final Widget body = switch (tool) {
      EditorToolKind.trimDeadAir => TrimDeadAirSheet(projectId: widget.projectId),
      EditorToolKind.jumpCut => JumpCutSheet(projectId: widget.projectId),
      EditorToolKind.punchIn => PunchInSheet(projectId: widget.projectId),
      EditorToolKind.swapClip => SwapClipSheet(projectId: widget.projectId),
      EditorToolKind.voiceover => VoiceoverSheet(projectId: widget.projectId),
      EditorToolKind.captions => CaptionsSheet(projectId: widget.projectId),
      EditorToolKind.audioEq => AudioEqSheet(projectId: widget.projectId),
    };
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (_) => body,
    ).whenComplete(ctrl.closeTool);
  }

  void _openPolicySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (_) => PolicyShieldSheet(projectId: widget.projectId),
    );
  }

  void _openExportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (ctx) => ExportQualitySheet(
        projectId: widget.projectId,
        onSaved: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final onboarding = ref.watch(onboardingControllerProvider);
    final st = ref.watch(editorControllerProvider(widget.projectId));
    final ctrl = ref.read(editorControllerProvider(widget.projectId).notifier);
    final businessName = onboarding.activeBusiness?.name ?? l10n.appName;
    final saveLabel = switch (st.saveState) {
      EditorSaveState.saving => l10n.editorSaving,
      EditorSaveState.conflict => l10n.editorConflictTitle,
      _ => l10n.editorSaved,
    };

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l10n.editorTitle),
        actions: [
          IconButton(
            key: const Key('btn_editor_undo'),
            tooltip: l10n.editorUndo,
            onPressed: st.canUndo ? ctrl.undo : null,
            icon: const Icon(Icons.undo),
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
          ),
          IconButton(
            key: const Key('btn_editor_redo'),
            tooltip: l10n.editorRedo,
            onPressed: st.canRedo ? ctrl.redo : null,
            icon: const Icon(Icons.redo),
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: st.isLoading
            ? const Center(child: ProgressRing(progress: 0.0, isLoading: true))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l10n.greetingByName(auth.userName), style: AppTypeScale.label),
                        BrandChip(
                          key: const Key('chip_save_state'),
                          label: saveLabel,
                          color: st.saveState == EditorSaveState.conflict
                              ? AppColors.danger
                              : AppColors.ok,
                          softColor: st.saveState == EditorSaveState.conflict
                              ? AppColors.dangerSoft
                              : AppColors.okSoft,
                        ),
                      ],
                    ),
                    if (st.hasCrashRecovery) ...[
                      const SizedBox(height: AppSpacing.sm),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.editorCrashRecoveryTitle, style: AppTypeScale.label),
                            Text(l10n.editorCrashRecoveryBody, style: AppTypeScale.caption),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.sm,
                              children: [
                                TextButton(
                                  onPressed: ctrl.recoverCrashDraft,
                                  child: Text(l10n.editorRecoverCta),
                                ),
                                TextButton(
                                  onPressed: ctrl.discardCrashDraft,
                                  child: Text(l10n.editorDiscardCta),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (st.saveState == EditorSaveState.conflict) ...[
                      const SizedBox(height: AppSpacing.sm),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.editorConflictTitle,
                              style: AppTypeScale.label.copyWith(color: AppColors.danger),
                            ),
                            Text(l10n.editorConflictBody, style: AppTypeScale.caption),
                            TextButton(
                              onPressed: ctrl.resolveConflictReloadLatest,
                              child: Text(l10n.editorReloadLatest),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),

                    // Obsidian #0B0F19 strictly around the 9:16 preview stage.
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: AspectRatio(
                          aspectRatio: 9 / 16,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.stage,
                              borderRadius: BorderRadius.circular(AppRadius.stage),
                            ),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Stack(
                              children: [
                                // "Tailored for [Business]" appears in preview frames ONLY.
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(AppRadius.pill),
                                    ),
                                    child: Text(
                                      l10n.tailoredPreviewMark(businessName),
                                      style: AppTypeScale.caption.copyWith(color: Colors.white),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: InkWell(
                                    onTap: ctrl.toggleBeforeAfter,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: st.showBeforePreview
                                            ? Colors.white24
                                            : AppColors.accent,
                                        borderRadius: BorderRadius.circular(AppRadius.pill),
                                      ),
                                      child: Text(
                                        st.showBeforePreview
                                            ? l10n.editorBefore
                                            : l10n.editorAfter,
                                        style: AppTypeScale.caption.copyWith(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: IconButton(
                                    key: const Key('btn_editor_play_pause'),
                                    tooltip: st.isPlaying ? l10n.editorPause : l10n.editorPlay,
                                    onPressed: ctrl.togglePlay,
                                    iconSize: 56,
                                    color: Colors.white,
                                    icon: Icon(
                                      st.isPlaying ? Icons.pause_circle : Icons.play_circle,
                                    ),
                                  ),
                                ),
                                if (st.captionPlainText.isNotEmpty)
                                  Positioned(
                                    bottom: AppSpacing.md,
                                    left: AppSpacing.sm,
                                    right: AppSpacing.sm,
                                    child: Container(
                                      padding: const EdgeInsets.all(AppSpacing.sm),
                                      decoration: BoxDecoration(
                                        color: st.edl.captions?.stylePreset ==
                                                CaptionTrackStylePresetEnum.kesar
                                            ? AppColors.gold.withValues(alpha: 0.9)
                                            : Colors.black54,
                                        borderRadius: BorderRadius.circular(AppRadius.sm),
                                      ),
                                      child: Text(
                                        st.captionPlainText,
                                        textAlign: TextAlign.center,
                                        style: AppTypeScale.caption.copyWith(
                                          color: st.edl.captions?.stylePreset ==
                                                  CaptionTrackStylePresetEnum.kesar
                                              ? AppColors.ink
                                              : Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.editorServerPreviewNote,
                      style: AppTypeScale.caption,
                      textAlign: TextAlign.center,
                    ),

                    // Timeline strip & scrub slider
                    const SizedBox(height: AppSpacing.md),
                    Slider(
                      key: const Key('slider_timeline_scrub'),
                      value: st.playheadMs
                          .toDouble()
                          .clamp(0, (st.totalDurationMs > 0 ? st.totalDurationMs : 1000).toDouble()),
                      min: 0,
                      max: (st.totalDurationMs > 0 ? st.totalDurationMs : 1000).toDouble(),
                      onChanged: (v) => ctrl.scrubTo(v.round()),
                    ),

                    // 7 Tools row
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final entry in [
                          (EditorToolKind.trimDeadAir, l10n.toolTrimDeadAir),
                          (EditorToolKind.jumpCut, l10n.toolJumpCut),
                          (EditorToolKind.punchIn, l10n.toolPunchIn),
                          (EditorToolKind.swapClip, l10n.toolSwapClip),
                          (EditorToolKind.voiceover, l10n.toolVoiceover),
                          (EditorToolKind.captions, l10n.toolCaptions),
                          (EditorToolKind.audioEq, l10n.toolAudioEq),
                        ])
                          BrandChip(
                            label: entry.$2,
                            color: AppColors.ink,
                            softColor: AppColors.surface,
                            onTap: () => _openToolSheet(context, entry.$1),
                          ),
                      ],
                    ),

                    // Smart suggestions
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: Text(l10n.editorSuggestionsTitle, style: AppTypeScale.heading),
                        ),
                        TextButton(
                          onPressed: st.isAnalyzing ? null : ctrl.runAnalyze,
                          child: Text(l10n.editorAnalyzeCta),
                        ),
                      ],
                    ),
                    for (final s in st.visibleSuggestions) ...[
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.title, style: AppTypeScale.label),
                            Text(s.description, style: AppTypeScale.bodyMuted),
                            Wrap(
                              spacing: AppSpacing.sm,
                              children: [
                                TextButton(
                                  onPressed: () => ctrl.applySuggestion(s.id),
                                  child: Text(l10n.editorApplyCta),
                                ),
                                TextButton(
                                  onPressed: () => ctrl.dismissSuggestion(s.id),
                                  child: Text(l10n.editorDismissCta),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],

                    // Policy Shield + single orange Export CTA
                    const SizedBox(height: AppSpacing.md),
                    SecondaryButton(
                      label: l10n.policyShieldTitle,
                      onPressed: () => _openPolicySheet(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PrimaryButton(
                      label: l10n.exportQualityCta,
                      onPressed: () => _openExportSheet(context),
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
