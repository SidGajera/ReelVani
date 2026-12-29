export type Locale = "gu" | "hi" | "mr" | "en";

export type ToneOption = "warm" | "friendly" | "professional" | "energetic";

export interface Messages {
  meta: {
    title: string;
    description: string;
    appName: string;
    shortName: string;
  };
  common: {
    stepOf: string;
    back: string;
    close: string;
    dismiss: string;
    loading: string;
    retry: string;
    goHome: string;
    optional: string;
    remove: string;
    add: string;
  };
  languages: Record<Locale, { label: string; nativeLabel: string; hint: string }>;
  tones: Record<ToneOption, { label: string; description: string }>;
  business: {
    pageTitle: string;
    eyebrow: string;
    heading: string;
    subheading: string;
    rememberedNote: string;
    nameLabel: string;
    namePlaceholder: string;
    nameHelper: string;
    languageLabel: string;
    languageHelper: string;
    toneLabel: string;
    toneHelper: string;
    rulesLabel: string;
    rulesHelper: string;
    rulesInputPlaceholder: string;
    rulesAddButton: string;
    rulesSuggestionsLabel: string;
    rulesEmpty: string;
    rulesCount: string;
    ruleSuggestions: string[];
    submitLabel: string;
    submittingLabel: string;
    footerNote: string;
    privacyLink: string;
    termsLink: string;
    previewChipPrefix: string;
    devNotConnectedTitle: string;
    devNotConnectedBody: string;
    prodNotConnectedBody: string;
    validationSuccessHint: string;
    errors: {
      nameRequired: string;
      nameTooShort: string;
      nameTooLong: string;
      languageInvalid: string;
      toneInvalid: string;
      ruleTooLong: string;
      ruleDuplicate: string;
      rulesMaxReached: string;
      checkFields: string;
    };
  };
  home: {
    badge: string;
    heading: string;
    subheading: string;
    ctaStart: string;
    note: string;
  };
  states: {
    errorTitle: string;
    errorBody: string;
    globalErrorTitle: string;
    globalErrorBody: string;
    notFoundTitle: string;
    notFoundBody: string;
    requestIdLabel: string;
  };
}
