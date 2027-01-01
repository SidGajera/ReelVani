import 'package:flutter/material.dart';
import '../tokens.dart';

class BrandChip extends StatelessWidget {
  const BrandChip({
    super.key,
    required this.label,
    this.color = AppColors.ok,
    this.softColor = AppColors.okSoft,
    this.onTap,
    this.isLoading = false,
    this.enabled = true,
    this.errorText,
    this.empty = false,
  });

  final String label;
  final Color color;
  final Color softColor;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool enabled;
  final String? errorText;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final text = errorText ?? (empty ? '-' : label);
    final fg = errorText != null ? AppColors.danger : color;
    final bg = errorText != null ? AppColors.dangerSoft : softColor;
    return Semantics(
      button: onTap != null,
      enabled: enabled && !isLoading,
      child: InkWell(
        onTap: (enabled && !isLoading && !empty) ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: enabled ? bg : AppColors.line,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            alignment: Alignment.center,
            child: isLoading
                ? SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  )
                : Text(
                    text,
                    style: AppTypeScale.caption.copyWith(
                      color: enabled ? fg : AppColors.ink3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.isLoading = false,
    this.errorText,
    this.emptyWidget,
    this.enabled = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool isLoading;
  final String? errorText;
  final Widget? emptyWidget;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    Widget body = child;
    if (isLoading) {
      body = const AppSkeleton(height: 64);
    } else if (errorText != null) {
      body = Text(
        errorText!,
        style: AppTypeScale.bodyMuted.copyWith(color: AppColors.danger),
      );
    } else if (emptyWidget != null) {
      body = emptyWidget!;
    }
    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.line),
          boxShadow: AppShadows.card,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: body,
        ),
      ),
    );
  }
}

class AppBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget child,
    bool isLoading = false,
    String? errorText,
    Widget? emptyWidget,
    bool enabled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: enabled,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: AppTypeScale.heading),
                const SizedBox(height: AppSpacing.md),
                if (isLoading)
                  const AppSkeleton(height: 72)
                else if (errorText != null)
                  Text(errorText, style: AppTypeScale.bodyMuted.copyWith(color: AppColors.danger))
                else if (emptyWidget != null)
                  emptyWidget
                else
                  child,
              ],
            ),
          ),
        );
      },
    );
  }
}

class AppToast {
  static void show(
    BuildContext context, {
    required String message,
    bool isError = false,
    bool isLoading = false,
    bool enabled = true,
  }) {
    if (!enabled || message.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.danger : AppColors.ink,
        content: Row(
          children: [
            if (isLoading) ...[
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.surface),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Text(
                message,
                style: AppTypeScale.bodyMuted.copyWith(color: AppColors.surface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.isLoading = true,
    this.errorText,
    this.empty = false,
    this.enabled = true,
  });

  final double width;
  final double height;
  final bool isLoading;
  final String? errorText;
  final bool empty;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (errorText != null) {
      return Text(errorText!, style: AppTypeScale.caption.copyWith(color: AppColors.danger));
    }
    if (empty || !isLoading) {
      return const SizedBox.shrink();
    }
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.line,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.isLoading = false,
    this.errorText,
    this.enabled = true,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isLoading;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const AppSkeleton(height: 96);
    if (errorText != null) {
      return Text(errorText!, style: AppTypeScale.bodyMuted.copyWith(color: AppColors.danger));
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 40, color: AppColors.ink3),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTypeScale.heading, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(body, style: AppTypeScale.bodyMuted, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
                child: OutlinedButton(
                  onPressed: enabled ? onAction : null,
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.title,
    required this.body,
    required this.retryLabel,
    required this.onRetry,
    this.isLoading = false,
    this.enabled = true,
    this.empty = false,
  });

  final String title;
  final String body;
  final String retryLabel;
  final VoidCallback onRetry;
  final bool isLoading;
  final bool enabled;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    if (empty) return const SizedBox.shrink();
    if (isLoading) return const AppSkeleton(height: 96);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: AppColors.danger),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTypeScale.heading, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(body, style: AppTypeScale.bodyMuted, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
              child: ElevatedButton(
                onPressed: enabled ? onRetry : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brand,
                  foregroundColor: AppColors.ink,
                ),
                child: Text(retryLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 72,
    this.isLoading = false,
    this.errorText,
    this.empty = false,
    this.enabled = true,
  });

  /// Progress in range 0.0 to 1.0.
  final double progress;
  final double size;
  final bool isLoading;
  final String? errorText;
  final bool empty;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final pct = (clamped * 100).round();
    final color = errorText != null
        ? AppColors.danger
        : (enabled ? AppColors.brand : AppColors.ink3);

    if (empty) {
      return SizedBox(width: size, height: size);
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: isLoading ? null : clamped,
              strokeWidth: 6,
              color: color,
              backgroundColor: AppColors.line,
            ),
          ),
          Text(
            errorText != null ? '!' : (isLoading ? '...' : '$pct%'),
            style: AppTypeScale.label.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
