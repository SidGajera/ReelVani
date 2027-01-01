import 'package:flutter/material.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onComplete});

  final Future<void> Function() onComplete;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _advance() async {
    if (_page < 4) {
      await _controller.nextPage(duration: AppMotion.normal, curve: AppMotion.ease);
    } else {
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slides = [
      (icon: Icons.videocam_outlined, title: l10n.introSlide1Title, body: l10n.introSlide1Body),
      (icon: Icons.content_cut, title: l10n.introSlide2Title, body: l10n.introSlide2Body),
      (icon: Icons.subtitles_outlined, title: l10n.introSlide3Title, body: l10n.introSlide3Body),
      (icon: Icons.verified_user_outlined, title: l10n.introSlide4Title, body: l10n.introSlide4Body),
      (icon: Icons.check_circle_outline, title: l10n.introSlide5Title, body: l10n.introSlide5Body),
    ];

    final isLast = _page == slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: widget.onComplete,
                style: TextButton.styleFrom(
                  minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
                ),
                child: Text(l10n.introSkip, style: AppTypeScale.label.copyWith(color: AppColors.ink2)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: slides.length,
                onPageChanged: (idx) => setState(() => _page = idx),
                itemBuilder: (context, idx) {
                  final s = slides[idx];
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              color: AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(AppRadius.card),
                            ),
                            child: Icon(s.icon, size: 44, color: AppColors.accent),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            s.title,
                            style: AppTypeScale.display,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            s.body,
                            style: AppTypeScale.bodyMuted,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      slides.length,
                      (i) => AnimatedContainer(
                        duration: AppMotion.fast,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: i == _page ? 24 : 8,
                        decoration: BoxDecoration(
                          color: i == _page ? AppColors.brand : AppColors.line,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: isLast ? l10n.introGetStarted : l10n.introNext,
                    onPressed: _advance,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
