import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../core/account_and_help_controllers.dart';
import '../../core/auth_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Gallery and folders (design P1-24): ETag caching, search, folder filters,
/// rename, move to folder, and delete with Undo.
class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(galleryControllerProvider.notifier).load();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showRenameDialog(BuildContext context, AssetListItem asset, String currentName) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: currentName);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.galleryRenameCta),
        content: AppTextField(
          label: l10n.galleryRenameCta,
          controller: ctrl,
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
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
            ),
            child: Text(l10n.galleryRenameCta),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (saved != null && saved.trim().isNotEmpty && mounted) {
      await ref.read(galleryControllerProvider.notifier).renameAsset(asset.id, saved);
    }
  }

  Future<void> _showMoveFolderDialog(
    BuildContext context,
    AssetListItem asset,
    List<String> existingFolders,
  ) async {
    final l10n = AppLocalizations.of(context);
    final customCtrl = TextEditingController();
    final targetFolders = existingFolders.where((f) => f != 'All').toList();
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.galleryMoveFolderCta),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final folder in targetFolders)
                ListTile(
                  minVerticalPadding: AppSpacing.sm,
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(folder),
                  onTap: () => Navigator.of(ctx).pop(folder),
                ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: l10n.galleryMoveFolderCta,
                controller: customCtrl,
              ),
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
            onPressed: () => Navigator.of(ctx).pop(customCtrl.text.trim()),
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
            ),
            child: Text(l10n.galleryMoveFolderCta),
          ),
        ],
      ),
    );
    customCtrl.dispose();
    if (chosen != null && chosen.isNotEmpty && mounted) {
      await ref.read(galleryControllerProvider.notifier).moveToFolder(asset.id, chosen);
    }
  }

  void _deleteAsset(AssetListItem asset) {
    final l10n = AppLocalizations.of(context);
    final ctrl = ref.read(galleryControllerProvider.notifier);
    ctrl.softDeleteWithUndo(asset);

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    final snack = messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.galleryDeletedToast),
        action: SnackBarAction(
          label: l10n.galleryUndoCta,
          onPressed: () {
            ctrl.undoDelete();
          },
        ),
      ),
    );
    snack.closed.then((reason) {
      if (reason != SnackBarClosedReason.action) {
        ctrl.commitPendingDelete();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final gallery = ref.watch(galleryControllerProvider);
    final ctrl = ref.read(galleryControllerProvider.notifier);
    final items = gallery.filteredAssets;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l10n.galleryTitle),
        actions: [
          IconButton(
            tooltip: l10n.retryCta,
            icon: const Icon(Icons.refresh),
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            onPressed: () => ctrl.load(),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ctrl.load(),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: (gallery.isLoading && gallery.assets.isEmpty) ||
                    (gallery.errorMessage != null && gallery.assets.isEmpty) ||
                    items.isEmpty
                ? 3
                : items.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.greetingByName(auth.userName), style: AppTypeScale.bodyMuted),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.gallerySearchHint,
                      controller: _searchCtrl,
                      onChanged: ctrl.setSearchQuery,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final folder in gallery.folders) ...[
                            ChoiceChip(
                              label: Text(folder),
                              selected: gallery.selectedFolder == folder,
                              onSelected: (_) => ctrl.setFolderFilter(folder),
                              materialTapTargetSize: MaterialTapTargetSize.padded,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                );
              }
              final isStateMode = (gallery.isLoading && gallery.assets.isEmpty) ||
                  (gallery.errorMessage != null && gallery.assets.isEmpty) ||
                  items.isEmpty;
              final footerIndex = isStateMode ? 2 : items.length + 1;
              if (index == footerIndex) {
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    l10n.reassuranceLine,
                    style: AppTypeScale.caption,
                    textAlign: TextAlign.center,
                  ),
                );
              }
              if (isStateMode) {
                if (gallery.isLoading && gallery.assets.isEmpty) {
                  return const AppSkeleton(height: 120);
                }
                if (gallery.errorMessage != null && gallery.assets.isEmpty) {
                  return ErrorState(
                    title: l10n.errorGenericTitle,
                    body: gallery.errorMessage!,
                    retryLabel: l10n.retryCta,
                    onRetry: () => ctrl.load(forceRefresh: true),
                  );
                }
                return EmptyState(
                  title: l10n.galleryEmpty,
                  body: l10n.reassuranceLine,
                );
              }

              final asset = items[index - 1];
              final label = gallery.nameByAsset[asset.id] ?? asset.id;
              final folder = gallery.folderByAsset[asset.id] ??
                  (asset.kind == AssetListItemKindEnum.export_ ? 'Exports' : 'Raw clips');
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            asset.kind == AssetListItemKindEnum.export_
                                ? Icons.video_file_outlined
                                : Icons.perm_media_outlined,
                            color: AppColors.ink2,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: AppTypeScale.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '$folder · ${asset.kind.name}',
                                  style: AppTypeScale.caption.copyWith(color: AppColors.ink2),
                                ),
                              ],
                            ),
                          ),
                          BrandChip(
                            label: asset.status.name,
                            color: asset.status == AssetListItemStatusEnum.ready
                                ? AppColors.ok
                                : AppColors.ink2,
                            softColor: asset.status == AssetListItemStatusEnum.ready
                                ? AppColors.okSoft
                                : AppColors.bg,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          TextButton.icon(
                            onPressed: () => _showRenameDialog(context, asset, label),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: Text(l10n.galleryRenameCta),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(
                                AppSpacing.minTouchTarget,
                                AppSpacing.minTouchTarget,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                _showMoveFolderDialog(context, asset, gallery.folders),
                            icon: const Icon(Icons.drive_file_move_outlined, size: 18),
                            label: Text(l10n.galleryMoveFolderCta),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(
                                AppSpacing.minTouchTarget,
                                AppSpacing.minTouchTarget,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _deleteAsset(asset),
                            icon: const Icon(Icons.delete_outline,
                                size: 18, color: AppColors.danger),
                            label: Text(
                              l10n.galleryDeleteCta,
                              style: const TextStyle(color: AppColors.danger),
                            ),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(
                                AppSpacing.minTouchTarget,
                                AppSpacing.minTouchTarget,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
