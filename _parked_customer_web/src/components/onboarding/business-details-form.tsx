"use client";

import Link from "next/link";
import { useEffect, useMemo, useRef, useState, type FormEvent } from "react";
import {
  formatMessage,
  fontClassForLocale,
  getMessages,
  LOCALES,
  type Locale,
  type ToneOption,
} from "@/i18n";
import {
  createBusiness,
  fetchMyProfile,
  getAccessToken,
  saveBusinessDetails,
  setActiveBusinessId,
  updateMyProfile,
  type SaveBusinessDetailsResult,
} from "@/lib/api-client";
import { BUSINESS_CATEGORIES } from "./constants";
import { cn } from "@/lib/cn";
import { mapError } from "@/lib/error-map";
import { routes } from "@/lib/routes";
import {
  BUSINESS_NAME_MAX,
  createBusinessDetailsSchema,
  RULES_MAX_COUNT,
  RULE_MAX_LENGTH,
  SUPPORTED_TONES,
  validateNewRule,
} from "@/lib/validation/business";
import {
  Badge,
  Button,
  Container,
  Input,
  Select,
  Sheet,
  useToast,
} from "@/components/ui";
import {
  ArrowLeftIcon,
  ArrowRightIcon,
  BrandMarkIcon,
  CheckIcon,
  CloseIcon,
  InfoIcon,
  PlusIcon,
  SparkleIcon,
} from "@/components/ui/icons";

const IS_DEV = process.env.NODE_ENV !== "production";

type LegalTopic = "privacy" | "terms" | null;

export function BusinessDetailsForm() {
  const { push } = useToast();
  const [businessName, setBusinessName] = useState("");
  const [firstName, setFirstName] = useState("");
  const [lastName, setLastName] = useState("");
  const [email, setEmail] = useState("");
  const [verifiedPhone, setVerifiedPhone] = useState("");
  const [category, setCategory] = useState<string>("Farm fresh");
  const [addressLine1, setAddressLine1] = useState("");
  const [addressLine2, setAddressLine2] = useState("");
  const [city, setCity] = useState("");
  const [stateName, setStateName] = useState("");
  const [pincode, setPincode] = useState("");
  const [businessPhone, setBusinessPhone] = useState("");
  const [description, setDescription] = useState("");
  const [isSignedIn, setIsSignedIn] = useState(false);
  const [language, setLanguage] = useState<Locale>("en");
  const [tone, setTone] = useState<ToneOption>("warm");
  const [rules, setRules] = useState<string[]>([]);
  const [ruleDraft, setRuleDraft] = useState("");
  const [ruleError, setRuleError] = useState("");
  const [formError, setFormError] = useState("");
  const [fieldErrors, setFieldErrors] = useState<Record<string, string>>({});
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitResult, setSubmitResult] = useState<SaveBusinessDetailsResult | null>(null);
  const [legalSheet, setLegalSheet] = useState<LegalTopic>(null);

  const nameInputRef = useRef<HTMLInputElement>(null);
  const t = getMessages(language);
  const scriptFontClass = fontClassForLocale(language);

  useEffect(() => {
    if (!getAccessToken()) return;
    let alive = true;
    void fetchMyProfile()
      .then((profile) => {
        if (!alive) return;
        setIsSignedIn(true);
        setFirstName(profile.first_name ?? "");
        setLastName(profile.last_name ?? "");
        setEmail(profile.email ?? "");
        setVerifiedPhone(profile.phone_e164);
      })
      .catch(() => {
        if (alive) setIsSignedIn(false);
      });
    return () => {
      alive = false;
    };
  }, []);

  const languageOptions = useMemo(
    () =>
      LOCALES.map((code) => ({
        value: code,
        label:
          code === "en"
            ? t.languages[code].nativeLabel
            : `${t.languages[code].nativeLabel} (${t.languages[code].label})`,
      })),
    [t],
  );

  const clearFieldError = (field: string) => {
    setFieldErrors((prev) => {
      if (!prev[field]) return prev;
      const next = { ...prev };
      delete next[field];
      return next;
    });
    if (formError) setFormError("");
    if (submitResult) setSubmitResult(null);
  };

  const addRule = (rawValue: string) => {
    const check = validateNewRule(rawValue, rules, t.business.errors);
    if (!check.ok) {
      setRuleError(check.message);
      return;
    }
    setRules((prev) => [...prev, check.rule]);
    setRuleDraft("");
    setRuleError("");
    clearFieldError("rules");
  };

  const removeRule = (index: number) => {
    setRules((prev) => prev.filter((_, idx) => idx !== index));
    setRuleError("");
    clearFieldError("rules");
  };

  const handleLanguageChange = (value: string) => {
    if (LOCALES.includes(value as Locale)) {
      setLanguage(value as Locale);
      clearFieldError("language");
    }
  };

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (isSubmitting) return;

    setSubmitResult(null);
    setRuleError("");

    const schema = createBusinessDetailsSchema(t.business.errors);
    const parsed = schema.safeParse({
      business_name: businessName,
      language,
      tone,
      rules,
    });

    if (!parsed.success) {
      const mapped = mapError({
        status: 422,
        code: "validation_error",
        request_id: "local-validation",
        errors: parsed.error.issues.map((issue) => ({
          field: String(issue.path[0] ?? "form"),
          message: issue.message,
        })),
      });
      setFieldErrors(mapped.fields);
      setFormError(t.business.errors.checkFields);
      if (mapped.fields.business_name) {
        nameInputRef.current?.focus();
      }
      return;
    }

    setFieldErrors({});
    setFormError("");
    setIsSubmitting(true);

    try {
      if (isSignedIn) {
        if (firstName.trim()) {
          await updateMyProfile({
            first_name: firstName.trim(),
            last_name: lastName.trim(),
            email: email.trim() ? email.trim() : null,
            language,
          });
        }
        const created = await createBusiness({
          name: parsed.data.business_name,
          category,
          language_default: language,
          address_line1: addressLine1.trim() || null,
          address_line2: addressLine2.trim() || null,
          city: city.trim() || null,
          state: stateName.trim() || null,
          pincode: pincode.trim() || null,
          country: "IN",
          phone_e164: businessPhone.trim() || null,
          description: description.trim() || null,
          ai_assist_enabled: true,
        });
        setActiveBusinessId(created.id);
        setSubmitResult({
          connected: true,
          publicId: created.id,
          payload: parsed.data,
        });
        push({
          title: t.business.pageTitle,
          description: "Saved to Your Studio. Next: add your logo.",
          tone: "ok",
        });
      } else {
        const result = await saveBusinessDetails(parsed.data);
        setSubmitResult(result);
        if (!result.connected) {
          push({
            title: IS_DEV ? t.business.devNotConnectedTitle : t.business.pageTitle,
            description: IS_DEV
              ? t.business.devNotConnectedBody
              : t.business.prodNotConnectedBody,
            tone: "info",
          });
        }
      }
    } catch {
      const fallback = mapError(null, true);
      setFormError(fallback.message);
    } finally {
      setIsSubmitting(false);
    }
  };

  const trimmedName = businessName.trim();
  const previewName = trimmedName || t.business.namePlaceholder;

  return (
    <div className={cn("min-h-dvh bg-bg text-ink", scriptFontClass)}>
      <header className="sticky top-0 z-20 border-b border-line/80 bg-bg/95 backdrop-blur-sm">
        <Container size="default" className="py-3">
          <div className="flex items-center justify-between gap-3">
            <div className="flex items-center gap-2.5 min-w-0">
              <Link
                href={routes.home}
                aria-label={t.common.back}
                className="inline-flex h-11 w-11 shrink-0 items-center justify-center rounded-full text-ink-2 hover:bg-surface hover:text-ink focus-visible:outline-2 focus-visible:outline-accent"
              >
                <ArrowLeftIcon className="h-5 w-5" />
              </Link>
              <Link href={routes.home} className="inline-flex items-center gap-2 min-w-0">
                <BrandMarkIcon className="h-8 w-8 shrink-0" />
                <span className="font-heading text-lg font-extrabold tracking-tight text-ink truncate">
                  {t.meta.appName}
                </span>
              </Link>
            </div>
            <div className="flex items-center gap-2">
              <Link
                href={routes.businesses}
                className="hidden min-h-[44px] items-center rounded-xl px-2.5 text-sm font-semibold text-ink-2 hover:text-ink sm:inline-flex"
              >
                Your businesses
              </Link>
              <Badge tone="neutral" className="shrink-0">
                {t.common.stepOf}
              </Badge>
            </div>
          </div>
          <div
            className="mt-2.5 h-1.5 w-full overflow-hidden rounded-full bg-line"
            role="progressbar"
            aria-label={t.common.stepOf}
            aria-valuenow={50}
            aria-valuemin={0}
            aria-valuemax={100}
          >
            <div className="h-full w-1/2 rounded-full bg-accent transition-all duration-300" />
          </div>
        </Container>
      </header>

      <main className="py-6 pb-12 sm:py-10">
        <Container size="default">
          <div className="grid gap-6 lg:grid-cols-[minmax(0,560px)_minmax(0,1fr)] lg:items-start">
            <section className="card-surface p-5 sm:p-8" aria-labelledby="p1-01-heading">
              <div className="flex flex-wrap items-center gap-2">
                <Badge tone="accent">
                  <SparkleIcon className="h-3.5 w-3.5" />
                  <span>{firstName.trim() ? `Hello, ${firstName.trim()}` : t.business.eyebrow}</span>
                </Badge>
              </div>

              <h1
                id="p1-01-heading"
                className="mt-4 font-heading text-2xl font-extrabold leading-tight tracking-tight text-ink sm:text-[32px]"
              >
                {t.business.heading}
              </h1>
              <p className="mt-2 text-base text-ink-2">{t.business.subheading}</p>

              <form onSubmit={handleSubmit} noValidate className="mt-6 flex flex-col gap-6">
                {formError ? (
                  <div
                    role="alert"
                    className="rounded-2xl border border-danger/30 bg-danger-soft px-4 py-3 text-sm font-medium text-danger"
                  >
                    {formError}
                  </div>
                ) : null}

                {submitResult && !submitResult.connected ? (
                  <div
                    role="status"
                    data-testid="not-connected-banner"
                    className="rounded-2xl border border-accent/25 bg-accent-soft p-4 text-sm text-ink"
                  >
                    <div className="flex items-start gap-2.5">
                      <InfoIcon className="mt-0.5 h-5 w-5 shrink-0 text-accent" />
                      <div className="min-w-0 flex-1">
                        <p className="font-semibold text-ink">
                          {IS_DEV ? t.business.devNotConnectedTitle : t.business.pageTitle}
                        </p>
                        <p className="mt-1 text-ink-2">
                          {IS_DEV
                            ? t.business.devNotConnectedBody
                            : t.business.prodNotConnectedBody}
                        </p>
                        {IS_DEV ? (
                          <pre className="mt-3 overflow-x-auto rounded-xl border border-line bg-surface p-3 text-xs text-ink-2">
                            {`${submitResult.method} ${submitResult.endpoint}\n${JSON.stringify(submitResult.payload, null, 2)}`}
                          </pre>
                        ) : null}
                      </div>
                    </div>
                  </div>
                ) : null}

                <fieldset className="rounded-2xl border border-line bg-bg/50 p-4 sm:p-5">
                  <legend className="px-1 text-sm font-semibold text-ink">
                    1. Personal details
                  </legend>
                  <div className="mt-3 grid grid-cols-1 gap-3 sm:grid-cols-2">
                    <Input
                      id="first_name"
                      name="first_name"
                      label="First name"
                      placeholder="e.g. Rajesh"
                      value={firstName}
                      onChange={(e) => setFirstName(e.target.value)}
                      autoComplete="given-name"
                      maxLength={80}
                    />
                    <Input
                      id="last_name"
                      name="last_name"
                      label="Last name"
                      placeholder="e.g. Patel"
                      value={lastName}
                      onChange={(e) => setLastName(e.target.value)}
                      autoComplete="family-name"
                      maxLength={80}
                    />
                    <Input
                      id="email"
                      name="email"
                      type="email"
                      label="Email"
                      placeholder="you@shop.in"
                      helperText="Verified by a link after saving."
                      value={email}
                      onChange={(e) => setEmail(e.target.value)}
                      autoComplete="email"
                      maxLength={254}
                    />
                    <Input
                      id="personal_phone"
                      name="personal_phone"
                      type="tel"
                      label="Mobile (verified)"
                      value={verifiedPhone || "Verified on sign-in"}
                      readOnly
                      disabled
                      helperText="Pre-filled from OTP verification."
                    />
                  </div>
                </fieldset>

                <div className="flex items-center justify-between border-t border-line pt-4">
                  <p className="text-sm font-semibold text-ink">2. Business details</p>
                  <Badge tone="neutral">Locked rule: Never blame customers</Badge>
                </div>

                <Input
                  ref={nameInputRef}
                  id="business_name"
                  name="business_name"
                  label={t.business.nameLabel}
                  placeholder={t.business.namePlaceholder}
                  helperText={t.business.nameHelper}
                  error={fieldErrors.business_name}
                  value={businessName}
                  onChange={(event) => {
                    setBusinessName(event.target.value);
                    clearFieldError("business_name");
                  }}
                  autoComplete="organization"
                  maxLength={BUSINESS_NAME_MAX}
                  required
                />

                <Select
                  id="language"
                  name="language"
                  label={t.business.languageLabel}
                  helperText={t.business.languageHelper}
                  error={fieldErrors.language}
                  options={languageOptions}
                  value={language}
                  onChange={(event) => handleLanguageChange(event.target.value)}
                />

                <fieldset className="flex flex-col gap-2">
                  <legend className="text-sm font-semibold text-ink">Category</legend>
                  <div className="flex flex-wrap gap-2">
                    {BUSINESS_CATEGORIES.map((cat) => {
                      const active = category === cat;
                      return (
                        <button
                          key={cat}
                          type="button"
                          onClick={() => setCategory(cat)}
                          className={cn(
                            "inline-flex min-h-[44px] items-center rounded-full border px-4 py-2 text-sm font-semibold transition-colors cursor-pointer",
                            active
                              ? "border-accent bg-accent-soft text-ink"
                              : "border-line bg-surface text-ink-2 hover:border-ink-3/60",
                          )}
                        >
                          {cat}
                        </button>
                      );
                    })}
                  </div>
                </fieldset>

                <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                  <Input
                    id="address_line1"
                    name="address_line1"
                    label="Address line 1"
                    placeholder="Shop number and street"
                    value={addressLine1}
                    onChange={(e) => setAddressLine1(e.target.value)}
                    maxLength={160}
                  />
                  <Input
                    id="address_line2"
                    name="address_line2"
                    label="Address line 2"
                    placeholder="Area or landmark"
                    value={addressLine2}
                    onChange={(e) => setAddressLine2(e.target.value)}
                    maxLength={160}
                  />
                  <Input
                    id="city"
                    name="city"
                    label="City"
                    placeholder="e.g. Surat"
                    value={city}
                    onChange={(e) => setCity(e.target.value)}
                    maxLength={80}
                  />
                  <Input
                    id="state"
                    name="state"
                    label="State"
                    placeholder="e.g. Gujarat"
                    value={stateName}
                    onChange={(e) => setStateName(e.target.value)}
                    maxLength={80}
                  />
                  <Input
                    id="pincode"
                    name="pincode"
                    label="Pincode"
                    placeholder="395007"
                    inputMode="numeric"
                    value={pincode}
                    onChange={(e) => setPincode(e.target.value)}
                    maxLength={12}
                  />
                  <Input
                    id="business_phone"
                    name="business_phone"
                    type="tel"
                    label="Business mobile"
                    placeholder="+919876543210"
                    value={businessPhone}
                    onChange={(e) => setBusinessPhone(e.target.value)}
                    maxLength={20}
                  />
                </div>

                <div className="flex flex-col gap-1.5">
                  <div className="flex items-center justify-between">
                    <label htmlFor="description" className="text-sm font-semibold text-ink">
                      Business description
                    </label>
                    <span className="text-xs text-ink-3">{description.length} / 500</span>
                  </div>
                  <textarea
                    id="description"
                    name="description"
                    rows={3}
                    maxLength={500}
                    value={description}
                    onChange={(e) => setDescription(e.target.value)}
                    placeholder="What makes your shop special? Used later for captions and tone."
                    className="w-full rounded-2xl border border-line bg-surface px-4 py-3 text-base text-ink placeholder:text-ink-3 focus:border-accent focus:outline-none focus:ring-2 focus:ring-accent/20"
                  />
                </div>

                <fieldset className="flex flex-col gap-2.5">
                  <legend className="text-sm font-semibold text-ink">
                    {t.business.toneLabel}
                  </legend>
                  <p className="text-sm text-ink-3">{t.business.toneHelper}</p>
                  <div className="mt-1 grid grid-cols-1 gap-2.5 sm:grid-cols-2">
                    {SUPPORTED_TONES.map((option) => {
                      const selected = tone === option;
                      return (
                        <label
                          key={option}
                          className={cn(
                            "relative flex min-h-[56px] cursor-pointer items-start gap-3 rounded-2xl border p-3.5 transition-colors",
                            selected
                              ? "border-accent bg-accent-soft/70 ring-1 ring-accent"
                              : "border-line bg-surface hover:border-ink-3/60",
                          )}
                        >
                          <input
                            type="radio"
                            name="tone"
                            value={option}
                            checked={selected}
                            onChange={() => {
                              setTone(option);
                              clearFieldError("tone");
                            }}
                            className="sr-only"
                          />
                          <span
                            className={cn(
                              "mt-0.5 inline-flex h-5 w-5 shrink-0 items-center justify-center rounded-full border",
                              selected
                                ? "border-accent bg-accent text-surface"
                                : "border-ink-3/60 bg-surface",
                            )}
                            aria-hidden="true"
                          >
                            {selected ? <CheckIcon className="h-3.5 w-3.5" /> : null}
                          </span>
                          <span className="min-w-0">
                            <span className="block text-sm font-semibold text-ink">
                              {t.tones[option].label}
                            </span>
                            <span className="mt-0.5 block text-xs text-ink-2">
                              {t.tones[option].description}
                            </span>
                          </span>
                        </label>
                      );
                    })}
                  </div>
                  {fieldErrors.tone ? (
                    <p role="alert" className="text-sm font-medium text-danger">
                      {fieldErrors.tone}
                    </p>
                  ) : null}
                </fieldset>

                <div className="flex flex-col gap-2.5">
                  <div className="flex items-center justify-between gap-2">
                    <label htmlFor="rule_draft" className="text-sm font-semibold text-ink">
                      {t.business.rulesLabel}{" "}
                      <span className="font-normal text-ink-3">({t.common.optional})</span>
                    </label>
                    <span className="text-xs font-medium text-ink-3">
                      {formatMessage(t.business.rulesCount, {
                        count: rules.length,
                        max: RULES_MAX_COUNT,
                      })}
                    </span>
                  </div>
                  <p className="text-sm text-ink-3">{t.business.rulesHelper}</p>

                  <div className="flex flex-col gap-2 sm:flex-row">
                    <div className="flex-1">
                      <input
                        id="rule_draft"
                        type="text"
                        value={ruleDraft}
                        onChange={(event) => {
                          setRuleDraft(event.target.value);
                          if (ruleError) setRuleError("");
                        }}
                        onKeyDown={(event) => {
                          if (event.key === "Enter") {
                            event.preventDefault();
                            addRule(ruleDraft);
                          }
                        }}
                        placeholder={t.business.rulesInputPlaceholder}
                        maxLength={RULE_MAX_LENGTH}
                        aria-invalid={ruleError || fieldErrors.rules ? true : undefined}
                        className={cn(
                          "min-h-[48px] w-full rounded-2xl border bg-surface px-4 py-3 text-base text-ink placeholder:text-ink-3",
                          "focus:outline-none focus:ring-2",
                          ruleError || fieldErrors.rules
                            ? "border-danger focus:border-danger focus:ring-danger/20"
                            : "border-line hover:border-ink-3/60 focus:border-accent focus:ring-accent/20",
                        )}
                      />
                    </div>
                    <Button
                      variant="secondary"
                      onClick={() => addRule(ruleDraft)}
                      disabled={rules.length >= RULES_MAX_COUNT || !ruleDraft.trim()}
                      className="sm:shrink-0"
                    >
                      <PlusIcon className="h-4 w-4" />
                      <span>{t.business.rulesAddButton}</span>
                    </Button>
                  </div>

                  {ruleError || fieldErrors.rules ? (
                    <p role="alert" className="text-sm font-medium text-danger">
                      {ruleError || fieldErrors.rules}
                    </p>
                  ) : null}

                  <div className="mt-1">
                    <p className="text-xs font-semibold text-ink-3">
                      {t.business.rulesSuggestionsLabel}
                    </p>
                    <div className="mt-2 flex flex-wrap gap-2">
                      {t.business.ruleSuggestions.map((suggestion) => {
                        const alreadyAdded = rules.some(
                          (item) =>
                            item.trim().toLocaleLowerCase() ===
                            suggestion.trim().toLocaleLowerCase(),
                        );
                        return (
                          <button
                            key={suggestion}
                            type="button"
                            disabled={alreadyAdded || rules.length >= RULES_MAX_COUNT}
                            onClick={() => addRule(suggestion)}
                            className={cn(
                              "inline-flex min-h-[44px] items-center gap-1.5 rounded-full border px-3.5 py-2 text-sm font-medium transition-colors cursor-pointer",
                              alreadyAdded
                                ? "border-ok/30 bg-ok-soft text-ok cursor-default"
                                : "border-line bg-bg text-ink-2 hover:border-accent/40 hover:bg-accent-soft hover:text-ink",
                              "disabled:opacity-70",
                            )}
                          >
                            {alreadyAdded ? (
                              <CheckIcon className="h-4 w-4 shrink-0" />
                            ) : (
                              <PlusIcon className="h-4 w-4 shrink-0" />
                            )}
                            <span>{suggestion}</span>
                          </button>
                        );
                      })}
                    </div>
                  </div>

                  <div className="mt-2 rounded-2xl border border-line bg-bg/70 p-3.5">
                    {rules.length === 0 ? (
                      <p className="text-sm text-ink-3">{t.business.rulesEmpty}</p>
                    ) : (
                      <ul className="flex flex-wrap gap-2" aria-label={t.business.rulesLabel}>
                        {rules.map((rule, index) => (
                          <li
                            key={`${rule}-${index}`}
                            className="inline-flex min-h-[44px] items-center gap-1.5 rounded-full border border-ok/25 bg-surface pl-3.5 pr-1.5 text-sm font-medium text-ink"
                          >
                            <span className="truncate max-w-[240px]">{rule}</span>
                            <button
                              type="button"
                              onClick={() => removeRule(index)}
                              aria-label={`${t.common.remove}: ${rule}`}
                              className="inline-flex h-9 w-9 shrink-0 items-center justify-center rounded-full text-ink-3 hover:bg-bg hover:text-ink cursor-pointer"
                            >
                              <CloseIcon className="h-4 w-4" />
                            </button>
                          </li>
                        ))}
                      </ul>
                    )}
                  </div>
                </div>

                <div className="flex flex-col gap-3 pt-2">
                  <Button
                    type="submit"
                    variant="primary"
                    size="lg"
                    fullWidth
                    loading={isSubmitting}
                  >
                    <span>
                      {isSubmitting ? t.business.submittingLabel : t.business.submitLabel}
                    </span>
                    {!isSubmitting ? <ArrowRightIcon className="h-5 w-5" /> : null}
                  </Button>
                  <p className="text-center text-sm text-ink-3">{t.business.footerNote}</p>
                </div>
              </form>
            </section>

            <aside
              className="hidden lg:flex lg:flex-col lg:gap-4 lg:sticky lg:top-28"
              aria-label={t.business.previewChipPrefix}
            >
              <div className="card-surface p-6">
                <Badge tone="ok">
                  <CheckIcon className="h-3.5 w-3.5" />
                  <span>{t.business.previewChipPrefix}</span>
                </Badge>
                <h2 className="mt-4 font-heading text-xl font-bold text-ink break-words">
                  {previewName}
                </h2>
                <p className="mt-1 text-sm text-ink-2">{t.business.rememberedNote}</p>

                <div className="mt-5 flex flex-wrap gap-2">
                  <Badge tone="accent">{category}</Badge>
                  <Badge tone="accent">{t.languages[language].nativeLabel}</Badge>
                  <Badge tone="neutral">{t.tones[tone].label}</Badge>
                  <Badge tone="ok">Locked: Never blame customers</Badge>
                  {rules.slice(0, 3).map((rule) => (
                    <Badge key={rule} tone="ok">
                      {rule}
                    </Badge>
                  ))}
                </div>
              </div>
              <div className="rounded-[20px] border border-line bg-surface/80 p-5 text-sm text-ink-2">
                <p className="font-semibold text-ink">{t.business.validationSuccessHint}</p>
                <div className="mt-3 flex items-center gap-4">
                  <button
                    type="button"
                    onClick={() => setLegalSheet("privacy")}
                    className="min-h-[44px] text-sm font-medium text-ink-2 underline underline-offset-4 hover:text-ink cursor-pointer"
                  >
                    {t.business.privacyLink}
                  </button>
                  <button
                    type="button"
                    onClick={() => setLegalSheet("terms")}
                    className="min-h-[44px] text-sm font-medium text-ink-2 underline underline-offset-4 hover:text-ink cursor-pointer"
                  >
                    {t.business.termsLink}
                  </button>
                </div>
              </div>
            </aside>
          </div>

          <div className="mt-6 flex items-center justify-center gap-6 lg:hidden">
            <button
              type="button"
              onClick={() => setLegalSheet("privacy")}
              className="min-h-[44px] px-2 text-sm font-medium text-ink-3 underline underline-offset-4 hover:text-ink cursor-pointer"
            >
              {t.business.privacyLink}
            </button>
            <button
              type="button"
              onClick={() => setLegalSheet("terms")}
              className="min-h-[44px] px-2 text-sm font-medium text-ink-3 underline underline-offset-4 hover:text-ink cursor-pointer"
            >
              {t.business.termsLink}
            </button>
          </div>
        </Container>
      </main>

      <Sheet
        open={legalSheet !== null}
        onClose={() => setLegalSheet(null)}
        title={legalSheet === "privacy" ? t.business.privacyLink : t.business.termsLink}
        description={t.business.rememberedNote}
        closeLabel={t.common.close}
      >
        <p className="text-sm text-ink-2">{t.business.prodNotConnectedBody}</p>
        <div className="mt-5 flex justify-end">
          <Button variant="secondary" onClick={() => setLegalSheet(null)}>
            {t.common.close}
          </Button>
        </div>
      </Sheet>
    </div>
  );
}
