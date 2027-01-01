import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../core/editor_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Shared header wrapper for all 7 tool sheets: title, Before/After toggle, and Reset button.
class _ToolSheetShell extends ConsumerWidget {
  const _ToolSheetShell({
    required this.projectId,
    required this.title,
    required this.child,
  });

  final String projectId;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(editorControllerProvider(projectId));
    final ctrl = ref.read(editorControllerProvider(projectId).notifier);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppTypeScale.heading)),
                BrandChip(
                  key: const Key('btn_tool_before_after'),
                  label: st.showBeforePreview ? l10n.editorBefore : l10n.editorAfter,
                  color: st.showBeforePreview ? AppColors.ink : AppColors.accent,
                  softColor: st.showBeforePreview ? AppColors.bg : AppColors.accentSoft,
                  onTap: ctrl.toggleBeforeAfter,
                ),
                const SizedBox(width: AppSpacing.xs),
                TextButton(
                  key: const Key('btn_tool_reset'),
                  onPressed: ctrl.resetActiveTool,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                  ),
                  child: Text(l10n.editorResetCta),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}

/// Tool 1: Trim dead air
class TrimDeadAirSheet extends ConsumerStatefulWidget {
  const TrimDeadAirSheet({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<TrimDeadAirSheet> createState() => _TrimDeadAirSheetState();
}

class _TrimDeadAirSheetState extends ConsumerState<TrimDeadAirSheet> {
  final _inCtrl = TextEditingController();
  final _outCtrl = TextEditingController();
  bool _seeded = false;

  @override
  void dispose() {
    _inCtrl.dispose();
    _outCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(editorControllerProvider(widget.projectId));
    if (!_seeded) {
      final clips = st.edl.videoClips;
      _inCtrl.text = clips != null && clips.isNotEmpty ? clips.first.inMs.toString() : '0';
      _outCtrl.text = clips != null && clips.isNotEmpty ? clips.last.outMs.toString() : '5000';
      _seeded = true;
    }

    return _ToolSheetShell(
      projectId: widget.projectId,
      title: l10n.toolTrimDeadAir,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            key: const Key('field_trim_start'),
            label: l10n.trimStartLabel,
            controller: _inCtrl,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('field_trim_end'),
            label: l10n.trimEndLabel,
            controller: _outCtrl,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            key: const Key('btn_apply_trim'),
            label: l10n.editorApplyCta,
            onPressed: () {
              final inMs = int.tryParse(_inCtrl.text.trim()) ?? 0;
              final outMs = int.tryParse(_outCtrl.text.trim()) ?? 5000;
              ref
                  .read(editorControllerProvider(widget.projectId).notifier)
                  .trimDeadAir(trimStartMs: inMs, trimEndMs: outMs);
            },
          ),
        ],
      ),
    );
  }
}

/// Tool 2: Jump cut
class JumpCutSheet extends ConsumerWidget {
  const JumpCutSheet({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(editorControllerProvider(projectId));
    final maxMs = st.totalDurationMs > 400 ? st.totalDurationMs : 5000;
    final currentMs = st.playheadMs.clamp(250, maxMs - 250);

    return _ToolSheetShell(
      projectId: projectId,
      title: l10n.toolJumpCut,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${l10n.jumpCutSplitLabel}: ${(currentMs / 1000).toStringAsFixed(1)}s',
              style: AppTypeScale.label),
          Slider(
            value: currentMs.toDouble(),
            min: 250,
            max: (maxMs - 250).toDouble().clamp(251, 600000),
            onChanged: (v) =>
                ref.read(editorControllerProvider(projectId).notifier).scrubTo(v.round()),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            key: const Key('btn_apply_jump_cut'),
            label: l10n.jumpCutApplyCta,
            onPressed: () => ref
                .read(editorControllerProvider(projectId).notifier)
                .addJumpCut(splitAtMs: currentMs),
          ),
        ],
      ),
    );
  }
}

/// Tool 3: Punch-in
class PunchInSheet extends ConsumerStatefulWidget {
  const PunchInSheet({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<PunchInSheet> createState() => _PunchInSheetState();
}

class _PunchInSheetState extends ConsumerState<PunchInSheet> {
  double _zoom = 1.15;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(editorControllerProvider(widget.projectId));

    return _ToolSheetShell(
      projectId: widget.projectId,
      title: l10n.toolPunchIn,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${l10n.punchInZoomLabel}: ${_zoom.toStringAsFixed(2)}x',
              style: AppTypeScale.label),
          Slider(
            key: const Key('slider_punch_in'),
            value: _zoom,
            min: 1.0,
            max: 1.4,
            divisions: 8,
            onChanged: (v) => setState(() => _zoom = v),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            key: const Key('btn_apply_punch_in'),
            label: l10n.editorApplyCta,
            onPressed: () => ref
                .read(editorControllerProvider(widget.projectId).notifier)
                .setPunchIn(scale: _zoom, atMs: st.playheadMs),
          ),
        ],
      ),
    );
  }
}

/// Tool 4: Swap clip
class SwapClipSheet extends ConsumerWidget {
  const SwapClipSheet({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clips = ref.watch(editorControllerProvider(projectId)).edl.videoClips;
    final hasTwo = clips != null && clips.length >= 2;

    return _ToolSheetShell(
      projectId: projectId,
      title: l10n.toolSwapClip,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            hasTwo ? l10n.swapClipHint : l10n.swapClipNeedTwo,
            style: AppTypeScale.bodyMuted,
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            key: const Key('btn_apply_swap_clip'),
            label: l10n.swapClipCta,
            enabled: hasTwo,
            onPressed: hasTwo
                ? () => ref
                    .read(editorControllerProvider(projectId).notifier)
                    .swapClips(0, 1)
                : null,
          ),
        ],
      ),
    );
  }
}

/// Tool 5: Voiceover (record rationale, TTS opt-in, Face Lock warning)
class VoiceoverSheet extends ConsumerStatefulWidget {
  const VoiceoverSheet({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<VoiceoverSheet> createState() => _VoiceoverSheetState();
}

class _VoiceoverSheetState extends ConsumerState<VoiceoverSheet> {
  AudioTrackVoiceoverSourceEnum _source = AudioTrackVoiceoverSourceEnum.none;
  bool _ttsConfirmed = false;
  bool _seeded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(editorControllerProvider(widget.projectId));
    if (!_seeded) {
      _source = st.edl.audio?.voiceoverSource ?? AudioTrackVoiceoverSourceEnum.none;
      _ttsConfirmed = st.edl.audio?.ttsUserConfirmed ?? false;
      _seeded = true;
    }
    final warning = st.faceLockWarning;

    return _ToolSheetShell(
      projectId: widget.projectId,
      title: l10n.toolVoiceover,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: Text(l10n.voSourceNone),
                selected: _source == AudioTrackVoiceoverSourceEnum.none,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _source = AudioTrackVoiceoverSourceEnum.none),
              ),
              ChoiceChip(
                label: Text(l10n.voSourceRecord),
                selected: _source == AudioTrackVoiceoverSourceEnum.recorded,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _source = AudioTrackVoiceoverSourceEnum.recorded),
              ),
              ChoiceChip(
                label: Text(l10n.voSourceTts),
                selected: _source == AudioTrackVoiceoverSourceEnum.tts,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _source = AudioTrackVoiceoverSourceEnum.tts),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (_source == AudioTrackVoiceoverSourceEnum.recorded)
            Text(l10n.voRecordRationale, style: AppTypeScale.bodyMuted),
          if (_source == AudioTrackVoiceoverSourceEnum.tts)
            CheckboxListTile(
              key: const Key('chk_tts_confirm'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.voTtsConfirmLabel, style: AppTypeScale.bodyMuted),
              value: _ttsConfirmed,
              onChanged: (v) => setState(() => _ttsConfirmed = v ?? false),
            ),
          if (warning != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, color: AppColors.accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.voFaceLockWarningTitle, style: AppTypeScale.label),
                        Text(
                          warning == 'face_lock_voice_clone_blocked'
                              ? l10n.voFaceLockCloneBlocked
                              : l10n.voFaceLockConfirmNeeded,
                          style: AppTypeScale.caption.copyWith(color: AppColors.danger),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            key: const Key('btn_apply_voiceover'),
            label: l10n.editorApplyCta,
            onPressed: () => ref
                .read(editorControllerProvider(widget.projectId).notifier)
                .setVoiceover(source: _source, ttsUserConfirmed: _ttsConfirmed),
          ),
        ],
      ),
    );
  }
}

/// Tool 6: Captions (language, style presets incl. Kesar gold, edit text, SRT toggle)
class CaptionsSheet extends ConsumerStatefulWidget {
  const CaptionsSheet({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<CaptionsSheet> createState() => _CaptionsSheetState();
}

class _CaptionsSheetState extends ConsumerState<CaptionsSheet> {
  final _textCtrl = TextEditingController();
  CaptionTrackLanguageEnum _lang = CaptionTrackLanguageEnum.gu;
  CaptionTrackStylePresetEnum _style = CaptionTrackStylePresetEnum.cleanBottom;
  bool _exportSrt = true;
  bool _seeded = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(editorControllerProvider(widget.projectId));
    if (!_seeded) {
      _lang = st.edl.captions?.language ?? CaptionTrackLanguageEnum.gu;
      _style = st.edl.captions?.stylePreset ?? CaptionTrackStylePresetEnum.cleanBottom;
      _textCtrl.text = st.captionPlainText;
      _exportSrt = st.exportSrt;
      _seeded = true;
    }

    return _ToolSheetShell(
      projectId: widget.projectId,
      title: l10n.toolCaptions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final lang in const [
                (CaptionTrackLanguageEnum.gu, 'GU'),
                (CaptionTrackLanguageEnum.hi, 'HI'),
                (CaptionTrackLanguageEnum.mr, 'MR'),
                (CaptionTrackLanguageEnum.en, 'EN'),
              ])
                ChoiceChip(
                  label: Text(lang.$2),
                  selected: _lang == lang.$1,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => setState(() => _lang = lang.$1),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.captionsStyleLabel, style: AppTypeScale.label),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: Text(l10n.captionCleanBottom),
                selected: _style == CaptionTrackStylePresetEnum.cleanBottom,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) =>
                    setState(() => _style = CaptionTrackStylePresetEnum.cleanBottom),
              ),
              ChoiceChip(
                label: Text(l10n.captionStyleKesar),
                selected: _style == CaptionTrackStylePresetEnum.kesar,
                selectedColor: AppColors.gold.withValues(alpha: 0.25),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _style = CaptionTrackStylePresetEnum.kesar),
              ),
              ChoiceChip(
                label: Text(l10n.captionWarmPill),
                selected: _style == CaptionTrackStylePresetEnum.warmPill,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) =>
                    setState(() => _style = CaptionTrackStylePresetEnum.warmPill),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('field_caption_text'),
            label: l10n.captionsTextLabel,
            controller: _textCtrl,
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            key: const Key('switch_export_srt'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.captionsSrtToggle, style: AppTypeScale.label),
            value: _exportSrt,
            onChanged: (v) => setState(() => _exportSrt = v),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            key: const Key('btn_apply_captions'),
            label: l10n.editorApplyCta,
            onPressed: () => ref
                .read(editorControllerProvider(widget.projectId).notifier)
                .updateCaptions(
                  language: _lang,
                  stylePreset: _style,
                  editedText: _textCtrl.text,
                  exportSrt: _exportSrt,
                ),
          ),
        ],
      ),
    );
  }
}

/// Tool 7: Audio EQ (Clear voice, Loud shop, Soft music + loudness target from API)
class AudioEqSheet extends ConsumerStatefulWidget {
  const AudioEqSheet({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<AudioEqSheet> createState() => _AudioEqSheetState();
}

class _AudioEqSheetState extends ConsumerState<AudioEqSheet> {
  AudioTrackEqPresetEnum _preset = AudioTrackEqPresetEnum.voiceClarity;
  bool _ducking = true;
  bool _seeded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = ref.watch(editorControllerProvider(widget.projectId));
    if (!_seeded) {
      _preset = st.edl.audio?.eqPreset ?? AudioTrackEqPresetEnum.voiceClarity;
      _ducking = st.edl.audio?.duckingEnabled ?? true;
      _seeded = true;
    }

    return _ToolSheetShell(
      projectId: widget.projectId,
      title: l10n.toolAudioEq,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: Text(l10n.eqClearVoice),
                selected: _preset == AudioTrackEqPresetEnum.voiceClarity,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _preset = AudioTrackEqPresetEnum.voiceClarity),
              ),
              ChoiceChip(
                label: Text(l10n.eqLoudShop),
                selected: _preset == AudioTrackEqPresetEnum.warm,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _preset = AudioTrackEqPresetEnum.warm),
              ),
              ChoiceChip(
                label: Text(l10n.eqSoftMusic),
                selected: _preset == AudioTrackEqPresetEnum.natural,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _preset = AudioTrackEqPresetEnum.natural),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          BrandChip(
            label: l10n.eqLoudnessTarget(st.loudnessTargetLufs.toStringAsFixed(1)),
            color: AppColors.ok,
            softColor: AppColors.okSoft,
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            key: const Key('switch_eq_ducking'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.eqDuckingToggle, style: AppTypeScale.label),
            value: _ducking,
            onChanged: (v) => setState(() => _ducking = v),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            key: const Key('btn_apply_eq'),
            label: l10n.editorApplyCta,
            onPressed: () => ref
                .read(editorControllerProvider(widget.projectId).notifier)
                .setAudioEq(preset: _preset, duckingEnabled: _ducking),
          ),
        ],
      ),
    );
  }
}
