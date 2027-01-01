import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth_controller.dart';
import '../../core/media_repository.dart';
import '../../core/media_services.dart';
import '../../core/upload_queue.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Create a project from ready assets, reorder clips (up/down buttons for accessibility),
/// name the project, and open the editor (F4).
class CreateProjectScreen extends ConsumerStatefulWidget {
  const CreateProjectScreen({super.key, this.onProjectCreated});

  final ValueChanged<String>? onProjectCreated;

  @override
  ConsumerState<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends ConsumerState<CreateProjectScreen> {
  final _titleCtrl = TextEditingController();
  final List<String> _selectedIds = [];
  bool _isCreating = false;
  String? _titleError;
  String? _selectionError;
  String? _apiError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _syncInitialSelection(List<UploadQueueItem> ready) {
    if (_selectedIds.isEmpty && ready.isNotEmpty) {
      _selectedIds.addAll(ready.map((e) => e.id));
    } else {
      final validSet = ready.map((e) => e.id).toSet();
      _selectedIds.removeWhere((id) => !validSet.contains(id));
    }
  }

  void _moveUp(int index) {
    if (index <= 0) return;
    setState(() {
      final moved = _selectedIds.removeAt(index);
      _selectedIds.insert(index - 1, moved);
    });
  }

  void _moveDown(int index) {
    if (index >= _selectedIds.length - 1) return;
    setState(() {
      final moved = _selectedIds.removeAt(index);
      _selectedIds.insert(index + 1, moved);
    });
  }

  Future<void> _submit(List<UploadQueueItem> ready) async {
    final l10n = AppLocalizations.of(context);
    final title = _titleCtrl.text.trim();
    setState(() {
      _titleError = title.isEmpty ? l10n.projectNameRequired : null;
      _selectionError = _selectedIds.isEmpty ? l10n.projectSelectAtLeastOne : null;
      _apiError = null;
    });
    if (_titleError != null || _selectionError != null) return;

    final byId = {for (final r in ready) r.id: r};
    final ordered = [
      for (final id in _selectedIds)
        if (byId.containsKey(id)) byId[id]!,
    ];

    setState(() => _isCreating = true);
    try {
      final bizId = await ref.read(tokenStoreProvider).readActiveBusinessId();
      final project = await ref.read(mediaRepositoryProvider).createProjectFromClips(
            title: title,
            orderedReadyClips: ordered,
            businessId: bizId,
          );
      if (mounted) {
        widget.onProjectCreated?.call(project.projectId);
      }
    } catch (e) {
      if (mounted) setState(() => _apiError = e.toString());
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final ready = ref.watch(uploadQueueProvider).readyItems;
    _syncInitialSelection(ready);
    final byId = {for (final r in ready) r.id: r};

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(l10n.createProjectTitle)),
      body: SafeArea(
        child: ready.isEmpty
            ? EmptyState(title: l10n.emptyTitle, body: l10n.projectNoReadyClips)
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.greetingByName(auth.userName), style: AppTypeScale.heading),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.createProjectSubtitle, style: AppTypeScale.bodyMuted),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      key: const Key('field_project_name'),
                      label: l10n.projectNameLabel,
                      controller: _titleCtrl,
                      errorText: _titleError,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() => _titleError = null),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (var i = 0; i < _selectedIds.length; i++) ...[
                      Builder(
                        builder: (context) {
                          final item = byId[_selectedIds[i]]!;
                          return AppCard(
                            key: ValueKey(item.id),
                            child: Row(
                              children: [
                                Text('${i + 1}.', style: AppTypeScale.label),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.filename, style: AppTypeScale.label),
                                      Text(
                                        l10n.clipDurationSize(
                                          formatDurationMs(item.durationMs),
                                          formatFileSizeBytes(item.totalBytes),
                                        ),
                                        style: AppTypeScale.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  key: Key('btn_move_up_$i'),
                                  tooltip: l10n.moveUpLabel,
                                  onPressed: i == 0 ? null : () => _moveUp(i),
                                  icon: const Icon(Icons.arrow_upward),
                                  constraints: const BoxConstraints(
                                    minWidth: AppSpacing.minTouchTarget,
                                    minHeight: AppSpacing.minTouchTarget,
                                  ),
                                ),
                                IconButton(
                                  key: Key('btn_move_down_$i'),
                                  tooltip: l10n.moveDownLabel,
                                  onPressed: i == _selectedIds.length - 1
                                      ? null
                                      : () => _moveDown(i),
                                  icon: const Icon(Icons.arrow_downward),
                                  constraints: const BoxConstraints(
                                    minWidth: AppSpacing.minTouchTarget,
                                    minHeight: AppSpacing.minTouchTarget,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (_selectionError != null) ...[
                      Text(
                        _selectionError!,
                        style: AppTypeScale.caption.copyWith(color: AppColors.danger),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (_apiError != null) ...[
                      Text(
                        _apiError!,
                        style: AppTypeScale.caption.copyWith(color: AppColors.danger),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      key: const Key('btn_open_editor'),
                      label: l10n.projectGoToEditorCta,
                      isLoading: _isCreating,
                      onPressed: () => _submit(ready),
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
