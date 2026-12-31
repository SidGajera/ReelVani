//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'error_code.g.dart';

class ErrorCode extends EnumClass {

  @BuiltValueEnumConst(wireName: r'validation_error')
  static const ErrorCode validationError = _$validationError;
  @BuiltValueEnumConst(wireName: r'internal_error')
  static const ErrorCode internalError = _$internalError;
  @BuiltValueEnumConst(wireName: r'rate_limited')
  static const ErrorCode rateLimited = _$rateLimited;
  @BuiltValueEnumConst(wireName: r'not_authenticated')
  static const ErrorCode notAuthenticated = _$notAuthenticated;
  @BuiltValueEnumConst(wireName: r'token_expired')
  static const ErrorCode tokenExpired = _$tokenExpired;
  @BuiltValueEnumConst(wireName: r'token_invalid')
  static const ErrorCode tokenInvalid = _$tokenInvalid;
  @BuiltValueEnumConst(wireName: r'session_revoked')
  static const ErrorCode sessionRevoked = _$sessionRevoked;
  @BuiltValueEnumConst(wireName: r'account_inactive')
  static const ErrorCode accountInactive = _$accountInactive;
  @BuiltValueEnumConst(wireName: r'app_update_required')
  static const ErrorCode appUpdateRequired = _$appUpdateRequired;
  @BuiltValueEnumConst(wireName: r'business_header_required')
  static const ErrorCode businessHeaderRequired = _$businessHeaderRequired;
  @BuiltValueEnumConst(wireName: r'business_not_found')
  static const ErrorCode businessNotFound = _$businessNotFound;
  @BuiltValueEnumConst(wireName: r'project_not_found')
  static const ErrorCode projectNotFound = _$projectNotFound;
  @BuiltValueEnumConst(wireName: r'asset_not_found')
  static const ErrorCode assetNotFound = _$assetNotFound;
  @BuiltValueEnumConst(wireName: r'job_not_found')
  static const ErrorCode jobNotFound = _$jobNotFound;
  @BuiltValueEnumConst(wireName: r'session_not_found')
  static const ErrorCode sessionNotFound = _$sessionNotFound;
  @BuiltValueEnumConst(wireName: r'idempotency_key_conflict')
  static const ErrorCode idempotencyKeyConflict = _$idempotencyKeyConflict;
  @BuiltValueEnumConst(wireName: r'quota_exceeded')
  static const ErrorCode quotaExceeded = _$quotaExceeded;
  @BuiltValueEnumConst(wireName: r'policy_shield_blocked')
  static const ErrorCode policyShieldBlocked = _$policyShieldBlocked;
  @BuiltValueEnumConst(wireName: r'billing_disabled')
  static const ErrorCode billingDisabled = _$billingDisabled;
  @BuiltValueEnumConst(wireName: r'invalid_plan')
  static const ErrorCode invalidPlan = _$invalidPlan;
  @BuiltValueEnumConst(wireName: r'payment_provider_unavailable')
  static const ErrorCode paymentProviderUnavailable = _$paymentProviderUnavailable;
  @BuiltValueEnumConst(wireName: r'invalid_webhook_signature')
  static const ErrorCode invalidWebhookSignature = _$invalidWebhookSignature;
  @BuiltValueEnumConst(wireName: r'invalid_webhook_payload')
  static const ErrorCode invalidWebhookPayload = _$invalidWebhookPayload;
  @BuiltValueEnumConst(wireName: r'missing_event_id')
  static const ErrorCode missingEventId = _$missingEventId;
  @BuiltValueEnumConst(wireName: r'invalid_otp')
  static const ErrorCode invalidOtp = _$invalidOtp;
  @BuiltValueEnumConst(wireName: r'otp_expired')
  static const ErrorCode otpExpired = _$otpExpired;
  @BuiltValueEnumConst(wireName: r'otp_locked')
  static const ErrorCode otpLocked = _$otpLocked;
  @BuiltValueEnumConst(wireName: r'otp_cooldown')
  static const ErrorCode otpCooldown = _$otpCooldown;
  @BuiltValueEnumConst(wireName: r'edl_version_conflict')
  static const ErrorCode edlVersionConflict = _$edlVersionConflict;
  @BuiltValueEnumConst(wireName: r'invalid_job_transition')
  static const ErrorCode invalidJobTransition = _$invalidJobTransition;
  @BuiltValueEnumConst(wireName: r'no_failed_outputs')
  static const ErrorCode noFailedOutputs = _$noFailedOutputs;
  @BuiltValueEnumConst(wireName: r'share_link_invalid')
  static const ErrorCode shareLinkInvalid = _$shareLinkInvalid;
  @BuiltValueEnumConst(wireName: r'http_404')
  static const ErrorCode http404 = _$http404;
  @BuiltValueEnumConst(wireName: r'http_405')
  static const ErrorCode http405 = _$http405;

  static Serializer<ErrorCode> get serializer => _$errorCodeSerializer;

  const ErrorCode._(String name): super(name);

  static BuiltSet<ErrorCode> get values => _$values;
  static ErrorCode valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ErrorCodeMixin = Object with _$ErrorCodeMixin;

