import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reelvani_api/reelvani_api.dart';
import '../../core/auth_controller.dart';
import '../../core/draft_store.dart';
import '../../core/onboarding_controller.dart';
import '../../design/components/inputs_and_buttons.dart';
import '../../design/components/surfaces_and_feedback.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'brand_memory_helpers.dart';
import 'business_switcher_sheet.dart';

/// P1-01 / W1-01 onboarding flow with TWO separate card sections:
/// 1. Personal details (first name, last name, email, verified mobile)
/// 2. Business details (name, category chips, language, city, address lines, pincode,
///    business mobile, description max 500 with counter).
/// Drafts are persisted locally via DraftStore so a killed app never loses input.
class ProfileAndBusinessScreen extends ConsumerStatefulWidget {
  const ProfileAndBusinessScreen({
    super.key,
    this.onOpenLogo,
    this.onOpenBrandMemory,
  });

  final VoidCallback? onOpenLogo;
  final VoidCallback? onOpenBrandMemory;

  @override
  ConsumerState<ProfileAndBusinessScreen> createState() =>
      _ProfileAndBusinessScreenState();
}

class _ProfileAndBusinessScreenState extends ConsumerState<ProfileAndBusinessScreen> {
  // Personal form controllers & focus nodes
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _verifiedMobileCtrl = TextEditingController();
  final _lastNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  String _personalLang = 'gu';

  // Business form controllers & focus nodes
  final _bizNameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _addr1Ctrl = TextEditingController();
  final _addr2Ctrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _bizPhoneCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _cityFocus = FocusNode();
  final _stateFocus = FocusNode();
  final _addr1Focus = FocusNode();
  final _addr2Focus = FocusNode();
  final _pincodeFocus = FocusNode();
  final _bizPhoneFocus = FocusNode();
  final _descFocus = FocusNode();

  String _bizCategory = OnboardingController.categories.first;
  String _bizLang = 'gu';
  String? _editingBusinessId;
  bool _creatingNewBusiness = false;
  bool _draftRestored = false;
  bool _initialized = false;

  // Inline validation errors
  String? _firstNameError;
  String? _emailError;
  String? _bizNameError;
  String? _pincodeError;
  String? _descError;

  static final RegExp _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _pincodeRe = RegExp(r'^\d{6}$');

  @override
  void initState() {
    super.initState();
    Future.microtask(_bootstrapDataAndDrafts);
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _verifiedMobileCtrl.dispose();
    _lastNameFocus.dispose();
    _emailFocus.dispose();
    _bizNameCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _addr1Ctrl.dispose();
    _addr2Ctrl.dispose();
    _pincodeCtrl.dispose();
    _bizPhoneCtrl.dispose();
    _descCtrl.dispose();
    _cityFocus.dispose();
    _stateFocus.dispose();
    _addr1Focus.dispose();
    _addr2Focus.dispose();
    _pincodeFocus.dispose();
    _bizPhoneFocus.dispose();
    _descFocus.dispose();
    super.dispose();
  }

  Future<void> _bootstrapDataAndDrafts() async {
    final draftStore = ref.read(draftStoreProvider);
    final pDraft = await draftStore.readPersonalDraft();
    final bDraft = await draftStore.readBusinessDraft();

    var restoredAny = false;
    if (pDraft != null &&
        (pDraft.firstName.isNotEmpty ||
            pDraft.lastName.isNotEmpty ||
            pDraft.email.isNotEmpty)) {
      _firstNameCtrl.text = pDraft.firstName;
      _lastNameCtrl.text = pDraft.lastName;
      _emailCtrl.text = pDraft.email;
      _personalLang = pDraft.language;
      restoredAny = true;
    }

    if (bDraft != null &&
        (bDraft.name.isNotEmpty ||
            bDraft.city.isNotEmpty ||
            bDraft.addressLine1.isNotEmpty ||
            bDraft.description.isNotEmpty)) {
      _bizNameCtrl.text = bDraft.name;
      if (bDraft.category.isNotEmpty) _bizCategory = bDraft.category;
      _bizLang = bDraft.languageDefault;
      _cityCtrl.text = bDraft.city;
      _stateCtrl.text = bDraft.state;
      _addr1Ctrl.text = bDraft.addressLine1;
      _addr2Ctrl.text = bDraft.addressLine2;
      _pincodeCtrl.text = bDraft.pincode;
      _bizPhoneCtrl.text = bDraft.phone;
      _descCtrl.text = bDraft.description;
      restoredAny = true;
    }

    if (mounted) {
      setState(() {
        _draftRestored = restoredAny;
        _initialized = true;
      });
    }

    // Load remote profile/businesses without overwriting restored unsaved drafts.
    await ref.read(onboardingControllerProvider.notifier).loadAll();
    if (!mounted) return;
    final st = ref.read(onboardingControllerProvider);
    if (!restoredAny) {
      final p = st.profile;
      if (p != null) {
        _firstNameCtrl.text = p.firstName ?? '';
        _lastNameCtrl.text = p.lastName ?? '';
        _emailCtrl.text = p.email ?? '';
        _personalLang = p.language?.name ?? 'gu';
      }
      final active = st.activeBusiness;
      if (active != null) {
        _populateBusiness(active);
      }
      setState(() {});
    }
  }

  void _populateBusiness(BusinessResponse biz) {
    _editingBusinessId = biz.id;
    _creatingNewBusiness = false;
    _bizNameCtrl.text = biz.name;
    _bizCategory = biz.category ?? OnboardingController.categories.first;
    _bizLang = biz.languageDefault?.name ?? 'gu';
    _cityCtrl.text = biz.city ?? '';
    _stateCtrl.text = biz.state ?? '';
    _addr1Ctrl.text = biz.addressLine1 ?? '';
    _addr2Ctrl.text = biz.addressLine2 ?? '';
    _pincodeCtrl.text = biz.pincode ?? '';
    _bizPhoneCtrl.text = biz.phoneE164 ?? '';
    _descCtrl.text = biz.description ?? '';
    _bizNameError = null;
    _pincodeError = null;
    _descError = null;
  }

  void _startNewBusiness() {
    setState(() {
      _editingBusinessId = null;
      _creatingNewBusiness = true;
      _bizNameCtrl.clear();
      _bizCategory = OnboardingController.categories.first;
      _bizLang = _personalLang;
      _cityCtrl.clear();
      _stateCtrl.clear();
      _addr1Ctrl.clear();
      _addr2Ctrl.clear();
      _pincodeCtrl.clear();
      _bizPhoneCtrl.clear();
      _descCtrl.clear();
      _bizNameError = null;
      _pincodeError = null;
      _descError = null;
    });
  }

  void _persistPersonalDraft() {
    ref.read(draftStoreProvider).savePersonalDraft(
          PersonalDraft(
            firstName: _firstNameCtrl.text,
            lastName: _lastNameCtrl.text,
            email: _emailCtrl.text,
            language: _personalLang,
          ),
        );
  }

  void _persistBusinessDraft() {
    ref.read(draftStoreProvider).saveBusinessDraft(
          BusinessDraft(
            name: _bizNameCtrl.text,
            category: _bizCategory,
            languageDefault: _bizLang,
            city: _cityCtrl.text,
            state: _stateCtrl.text,
            addressLine1: _addr1Ctrl.text,
            addressLine2: _addr2Ctrl.text,
            pincode: _pincodeCtrl.text,
            phone: _bizPhoneCtrl.text,
            description: _descCtrl.text,
          ),
          businessId: _creatingNewBusiness ? null : _editingBusinessId,
        );
  }

  bool _validatePersonal(AppLocalizations l10n) {
    final fn = _firstNameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    String? fnErr;
    String? emErr;
    if (fn.isEmpty) fnErr = l10n.errRequiredField;
    if (email.isNotEmpty && !_emailRe.hasMatch(email)) emErr = l10n.errInvalidEmail;
    setState(() {
      _firstNameError = fnErr;
      _emailError = emErr;
    });
    return fnErr == null && emErr == null;
  }

  bool _validateBusiness(AppLocalizations l10n) {
    final name = _bizNameCtrl.text.trim();
    final pin = _pincodeCtrl.text.trim();
    final desc = _descCtrl.text;
    String? nameErr;
    String? pinErr;
    String? descErr;
    if (name.isEmpty) nameErr = l10n.errRequiredField;
    if (pin.isNotEmpty && !_pincodeRe.hasMatch(pin)) pinErr = l10n.errInvalidPincode;
    if (desc.length > 500) descErr = l10n.errDescriptionTooLong;
    setState(() {
      _bizNameError = nameErr;
      _pincodeError = pinErr;
      _descError = descErr;
    });
    return nameErr == null && pinErr == null && descErr == null;
  }

  Future<void> _onSavePersonal() async {
    final l10n = AppLocalizations.of(context);
    if (!_validatePersonal(l10n)) return;
    final ok = await ref.read(onboardingControllerProvider.notifier).saveProfile(
          firstName: _firstNameCtrl.text,
          lastName: _lastNameCtrl.text,
          email: _emailCtrl.text,
          language: _personalLang,
        );
    if (ok && mounted) {
      setState(() => _draftRestored = false);
      AppToast.show(context, message: l10n.savedToast);
    }
  }

  Future<void> _onSaveBusiness() async {
    final l10n = AppLocalizations.of(context);
    if (!_validateBusiness(l10n)) return;
    final saved = await ref.read(onboardingControllerProvider.notifier).saveBusiness(
          existingBusinessId: _creatingNewBusiness ? null : _editingBusinessId,
          name: _bizNameCtrl.text,
          category: _bizCategory,
          languageDefault: _bizLang,
          city: _cityCtrl.text,
          stateName: _stateCtrl.text,
          addressLine1: _addr1Ctrl.text,
          addressLine2: _addr2Ctrl.text,
          pincode: _pincodeCtrl.text,
          phone: _bizPhoneCtrl.text,
          description: _descCtrl.text,
        );
    if (saved != null && mounted) {
      setState(() {
        _editingBusinessId = saved.id;
        _creatingNewBusiness = false;
        _draftRestored = false;
      });
      AppToast.show(context, message: l10n.savedToast);
      widget.onOpenLogo?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final state = ref.watch(onboardingControllerProvider);

    final greetingName = _firstNameCtrl.text.trim().isNotEmpty
        ? _firstNameCtrl.text.trim()
        : (state.profile?.firstName?.trim().isNotEmpty == true
            ? state.profile!.firstName!.trim()
            : auth.userName);
    final verifiedMobile = state.profile?.phoneE164 ?? auth.phoneE164;
    if (_verifiedMobileCtrl.text != verifiedMobile) {
      _verifiedMobileCtrl.text = verifiedMobile;
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l10n.onboardingTitle),
        actions: [
          if (state.businesses.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: BusinessSwitcherHeaderButton(
                onAddBusiness: _startNewBusiness,
                onEditBusiness: (biz) => setState(() => _populateBusiness(biz)),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: !_initialized
            ? const Center(child: ProgressRing(progress: 0.0, isLoading: true))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.greetingByName(greetingName), style: AppTypeScale.heading),
                    if (_draftRestored) ...[
                      const SizedBox(height: AppSpacing.sm),
                      BrandChip(
                        label: l10n.draftRestoredBanner,
                        color: AppColors.accent,
                        softColor: AppColors.accentSoft,
                      ),
                    ],
                    if (state.errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        state.errorMessage!,
                        style: AppTypeScale.bodyMuted.copyWith(color: AppColors.danger),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),

                    // Section 1: Personal details
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l10n.personalSectionTitle, style: AppTypeScale.heading),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_first_name'),
                            label: l10n.firstNameLabel,
                            controller: _firstNameCtrl,
                            errorText: _firstNameError,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _lastNameFocus.requestFocus(),
                            onChanged: (_) {
                              setState(() => _firstNameError = null);
                              _persistPersonalDraft();
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_last_name'),
                            label: l10n.lastNameLabel,
                            controller: _lastNameCtrl,
                            focusNode: _lastNameFocus,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _emailFocus.requestFocus(),
                            onChanged: (_) => _persistPersonalDraft(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_email'),
                            label: l10n.emailLabel,
                            controller: _emailCtrl,
                            focusNode: _emailFocus,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            errorText: _emailError,
                            onChanged: (_) {
                              setState(() => _emailError = null);
                              _persistPersonalDraft();
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_verified_mobile'),
                            label: l10n.verifiedMobileLabel,
                            controller: _verifiedMobileCtrl,
                            readOnly: true,
                            suffixText: l10n.verifiedBadge,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SecondaryButton(
                            key: const Key('btn_save_personal'),
                            label: l10n.savePersonalCta,
                            isLoading: state.isSaving,
                            onPressed: _onSavePersonal,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Section 2: Business details
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l10n.businessSectionTitle, style: AppTypeScale.heading),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_business_name'),
                            label: l10n.businessNameLabel,
                            controller: _bizNameCtrl,
                            errorText: _bizNameError,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _cityFocus.requestFocus(),
                            onChanged: (_) {
                              setState(() => _bizNameError = null);
                              _persistBusinessDraft();
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(l10n.categoryLabel, style: AppTypeScale.label),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (final cat in OnboardingController.categories)
                                ChoiceChip(
                                  label: Text(localizeCategory(l10n, cat)),
                                  selected: _bizCategory == cat,
                                  selectedColor: AppColors.okSoft,
                                  side: BorderSide(
                                    color: _bizCategory == cat ? AppColors.ok : AppColors.line,
                                  ),
                                  materialTapTargetSize: MaterialTapTargetSize.padded,
                                  onSelected: (_) {
                                    setState(() => _bizCategory = cat);
                                    _persistBusinessDraft();
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(l10n.languageLabel, style: AppTypeScale.label),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (final lang in OnboardingController.supportedLanguages)
                                ChoiceChip(
                                  label: Text(localizeLanguage(l10n, lang)),
                                  selected: _bizLang == lang,
                                  selectedColor: AppColors.okSoft,
                                  side: BorderSide(
                                    color: _bizLang == lang ? AppColors.ok : AppColors.line,
                                  ),
                                  materialTapTargetSize: MaterialTapTargetSize.padded,
                                  onSelected: (_) {
                                    setState(() => _bizLang = lang);
                                    _persistBusinessDraft();
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_city'),
                            label: l10n.cityLabel,
                            controller: _cityCtrl,
                            focusNode: _cityFocus,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _stateFocus.requestFocus(),
                            onChanged: (_) => _persistBusinessDraft(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_state'),
                            label: l10n.stateLabel,
                            controller: _stateCtrl,
                            focusNode: _stateFocus,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _addr1Focus.requestFocus(),
                            onChanged: (_) => _persistBusinessDraft(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_addr1'),
                            label: l10n.addressLine1Label,
                            controller: _addr1Ctrl,
                            focusNode: _addr1Focus,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _addr2Focus.requestFocus(),
                            onChanged: (_) => _persistBusinessDraft(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_addr2'),
                            label: l10n.addressLine2Label,
                            controller: _addr2Ctrl,
                            focusNode: _addr2Focus,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _pincodeFocus.requestFocus(),
                            onChanged: (_) => _persistBusinessDraft(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_pincode'),
                            label: l10n.pincodeLabel,
                            controller: _pincodeCtrl,
                            focusNode: _pincodeFocus,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            errorText: _pincodeError,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _bizPhoneFocus.requestFocus(),
                            onChanged: (_) {
                              setState(() => _pincodeError = null);
                              _persistBusinessDraft();
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_business_mobile'),
                            label: l10n.businessMobileLabel,
                            controller: _bizPhoneCtrl,
                            focusNode: _bizPhoneFocus,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _descFocus.requestFocus(),
                            onChanged: (_) => _persistBusinessDraft(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            key: const Key('field_description'),
                            label: l10n.descriptionLabel,
                            controller: _descCtrl,
                            focusNode: _descFocus,
                            helperText: l10n.descriptionHelper,
                            errorText: _descError,
                            maxLines: 3,
                            counterText: l10n.descriptionCounter(_descCtrl.text.length),
                            textInputAction: TextInputAction.done,
                            onChanged: (_) {
                              setState(() => _descError = null);
                              _persistBusinessDraft();
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          // ONE orange PrimaryButton on this screen.
                          PrimaryButton(
                            key: const Key('btn_save_business'),
                            label: l10n.saveBusinessCta,
                            isLoading: state.isSaving,
                            onPressed: _onSaveBusiness,
                          ),
                        ],
                      ),
                    ),

                    if (state.activeBusiness != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        alignment: WrapAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: widget.onOpenLogo,
                            icon: const Icon(Icons.image_outlined),
                            label: Text(l10n.manageLogoCta),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(
                                AppSpacing.minTouchTarget,
                                AppSpacing.minTouchTarget,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: widget.onOpenBrandMemory,
                            icon: const Icon(Icons.auto_awesome_outlined),
                            label: Text(l10n.manageMemoryCta),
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
