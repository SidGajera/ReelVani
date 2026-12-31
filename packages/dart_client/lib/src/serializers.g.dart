// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers = (Serializers().toBuilder()
      ..add(AdminDashboardResponse.serializer)
      ..add(AdminLoginBody.serializer)
      ..add(AdminTicketReplyBody.serializer)
      ..add(AnalyzeRequestBody.serializer)
      ..add(AnalyzeRequestBodyLanguageEnum.serializer)
      ..add(AnalyzeResponse.serializer)
      ..add(AnalyzeResponseStatusEnum.serializer)
      ..add(ApiErrorResponse.serializer)
      ..add(AppConfigResponse.serializer)
      ..add(AssetListItem.serializer)
      ..add(AssetListItemKindEnum.serializer)
      ..add(AssetListItemStatusEnum.serializer)
      ..add(AssetListResponse.serializer)
      ..add(AudioTrack.serializer)
      ..add(AudioTrackEqPresetEnum.serializer)
      ..add(AudioTrackVoiceoverSourceEnum.serializer)
      ..add(BrandMemoryItem.serializer)
      ..add(BrandMemoryItemSource_Enum.serializer)
      ..add(BrandMemoryListResponse.serializer)
      ..add(BrandMemoryPutBody.serializer)
      ..add(BusinessCreateBody.serializer)
      ..add(BusinessCreateBodyLanguageDefaultEnum.serializer)
      ..add(BusinessExportResponse.serializer)
      ..add(BusinessListResponse.serializer)
      ..add(BusinessResponse.serializer)
      ..add(BusinessResponseLanguageDefaultEnum.serializer)
      ..add(BusinessSummary.serializer)
      ..add(BusinessUpdateBody.serializer)
      ..add(BusinessUpdateBodyLanguageDefaultEnum.serializer)
      ..add(CaptionTrack.serializer)
      ..add(CaptionTrackLanguageEnum.serializer)
      ..add(CaptionTrackStylePresetEnum.serializer)
      ..add(CaptionWord.serializer)
      ..add(CheckoutRequestBody.serializer)
      ..add(CheckoutRequestBodyPlanCodeEnum.serializer)
      ..add(CheckoutResponse.serializer)
      ..add(CompletedPartInput.serializer)
      ..add(CropKeyframe.serializer)
      ..add(DeleteAccountBody.serializer)
      ..add(DeleteAccountResponse.serializer)
      ..add(DeleteAccountResponseStatusEnum.serializer)
      ..add(DeletePushTokenBody.serializer)
      ..add(DependencyStatus.serializer)
      ..add(DependencyStatusStatusEnum.serializer)
      ..add(DownloadAllResponse.serializer)
      ..add(DownloadAllResponseStatusEnum.serializer)
      ..add(EdlDocument.serializer)
      ..add(EdlDocumentSchemaVersionEnum.serializer)
      ..add(EdlStateResponse.serializer)
      ..add(EdlUpdateBody.serializer)
      ..add(ErrorCode.serializer)
      ..add(FieldError.serializer)
      ..add(GenerateOptions.serializer)
      ..add(GenerateOptionsReel916Enum.serializer)
      ..add(GenerateRequestBody.serializer)
      ..add(GenerateResponse.serializer)
      ..add(GenerateResponseStateEnum.serializer)
      ..add(HTTPValidationError.serializer)
      ..add(HealthResponse.serializer)
      ..add(HealthResponseStatusEnum.serializer)
      ..add(InstructionPreviewResponse.serializer)
      ..add(InstructionPreviewResponseRequiresApprovalEnum.serializer)
      ..add(JobCancelResponse.serializer)
      ..add(JobCancelResponseStateEnum.serializer)
      ..add(JobCreateBody.serializer)
      ..add(JobCreateBodyQueueEnum.serializer)
      ..add(JobOutputItem.serializer)
      ..add(JobOutputItemStateEnum.serializer)
      ..add(JobResponse.serializer)
      ..add(JobResponseStateEnum.serializer)
      ..add(KillSwitchBody.serializer)
      ..add(KillSwitchResponse.serializer)
      ..add(LocationInner.serializer)
      ..add(LogoUploadContractBody.serializer)
      ..add(LogoUploadContractBodyMimeEnum.serializer)
      ..add(LogoUploadContractResponse.serializer)
      ..add(LogoutAllResponse.serializer)
      ..add(LogoutAllResponseStatusEnum.serializer)
      ..add(LogoutBody.serializer)
      ..add(LogoutResponse.serializer)
      ..add(LogoutResponseStatusEnum.serializer)
      ..add(MarketingEventBody.serializer)
      ..add(MarketingEventBodyEventNameEnum.serializer)
      ..add(MeResponse.serializer)
      ..add(MusicPolicyCheckBody.serializer)
      ..add(MusicPolicyCheckResponse.serializer)
      ..add(MusicTrackItem.serializer)
      ..add(OtpRequestBody.serializer)
      ..add(OtpRequestResponse.serializer)
      ..add(OtpRequestResponseStatusEnum.serializer)
      ..add(OtpVerifyBody.serializer)
      ..add(OtpVerifyBodyPlatformEnum.serializer)
      ..add(OutputSettings.serializer)
      ..add(OutputSettingsAspectRatioEnum.serializer)
      ..add(OutputSettingsFpsEnum.serializer)
      ..add(OverlayTrack.serializer)
      ..add(OverlayTrackLogoPositionEnum.serializer)
      ..add(PlanChangeBody.serializer)
      ..add(PlanItemResponse.serializer)
      ..add(PlanUpdateBody.serializer)
      ..add(PlansListResponse.serializer)
      ..add(PolicyCheckRequestBody.serializer)
      ..add(PolicyCheckResponse.serializer)
      ..add(PolicyCheckResponseResultEnum.serializer)
      ..add(PolicyFindingResponse.serializer)
      ..add(PolicyFindingResponseCategoryEnum.serializer)
      ..add(PolicyFindingResponseSeverityEnum.serializer)
      ..add(PolicyRuleBody.serializer)
      ..add(PolicyRuleBodySeverityEnum.serializer)
      ..add(PresignedPartSchema.serializer)
      ..add(ProfileResponse.serializer)
      ..add(ProfileResponseLanguageEnum.serializer)
      ..add(ProfileUpdateBody.serializer)
      ..add(ProfileUpdateBodyLanguageEnum.serializer)
      ..add(ProjectCreateBody.serializer)
      ..add(ProjectListItem.serializer)
      ..add(ProjectListResponse.serializer)
      ..add(ProjectResponse.serializer)
      ..add(ProviderStatusItem.serializer)
      ..add(ProviderStatusItemProviderEnum.serializer)
      ..add(ProviderTestResponse.serializer)
      ..add(ProviderTestResponseProviderEnum.serializer)
      ..add(ProviderToggleBody.serializer)
      ..add(PushTokenBody.serializer)
      ..add(PushTokenBodyPlatformEnum.serializer)
      ..add(PushTokenResponse.serializer)
      ..add(PushTokenResponsePlatformEnum.serializer)
      ..add(ReadinessResponse.serializer)
      ..add(ReadinessResponseStatusEnum.serializer)
      ..add(ReasonOnlyBody.serializer)
      ..add(ReasonToggleBody.serializer)
      ..add(RefreshBody.serializer)
      ..add(RefreshBodyPlatformEnum.serializer)
      ..add(RenderOutputResponse.serializer)
      ..add(RenderOutputResponseKindEnum.serializer)
      ..add(RenderOutputResponseStateEnum.serializer)
      ..add(RetryFailedResponse.serializer)
      ..add(RetryFailedResponseStateEnum.serializer)
      ..add(RouteEditBody.serializer)
      ..add(RouteEditBodyProviderOrderEnum.serializer)
      ..add(RouteItem.serializer)
      ..add(RouteUpdateBody.serializer)
      ..add(RouteUpdateBodyProviderOrderEnum.serializer)
      ..add(SessionItem.serializer)
      ..add(SessionsListResponse.serializer)
      ..add(ShareLinkResponse.serializer)
      ..add(SignedAssetUrlResponse.serializer)
      ..add(SuggestionItem.serializer)
      ..add(SuggestionItemKindEnum.serializer)
      ..add(SuggestionsResponse.serializer)
      ..add(TailoredForMark.serializer)
      ..add(TailoredForMarkPreviewOnlyEnum.serializer)
      ..add(TicketContextMeta.serializer)
      ..add(TicketCreateBody.serializer)
      ..add(TicketCreateBodyPriorityEnum.serializer)
      ..add(TicketDetailResponse.serializer)
      ..add(TicketListResponse.serializer)
      ..add(TicketMessagePublic.serializer)
      ..add(TicketRateBody.serializer)
      ..add(TicketReplyBody.serializer)
      ..add(TicketSectionResponse.serializer)
      ..add(TicketSectionsListResponse.serializer)
      ..add(TicketSummaryResponse.serializer)
      ..add(TokenPairResponse.serializer)
      ..add(TokenPairResponseTokenTypeEnum.serializer)
      ..add(TtsRequestBody.serializer)
      ..add(TtsRequestBodyLanguageEnum.serializer)
      ..add(TtsResponseBody.serializer)
      ..add(TypedInstructionBody.serializer)
      ..add(UploadCompleteBody.serializer)
      ..add(UploadCompleteResponse.serializer)
      ..add(UploadCompleteResponseStatusEnum.serializer)
      ..add(UploadCreateBody.serializer)
      ..add(UploadCreateBodyKindEnum.serializer)
      ..add(UploadCreateResponse.serializer)
      ..add(UsageResponse.serializer)
      ..add(ValidationError.serializer)
      ..add(VideoClipItem.serializer)
      ..add(VideoClipItemSourceOriginEnum.serializer)
      ..add(WaitlistJoinBody.serializer)
      ..add(WaitlistJoinBodyLanguageEnum.serializer)
      ..add(WaitlistJoinResponse.serializer)
      ..add(WaitlistJoinResponseStatusEnum.serializer)
      ..add(WebhookAckResponse.serializer)
      ..add(WebhookAckResponseStatusEnum.serializer)
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AssetListItem)]),
          () => ListBuilder<AssetListItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BrandMemoryItem)]),
          () => ListBuilder<BrandMemoryItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BrandMemoryItem)]),
          () => ListBuilder<BrandMemoryItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BusinessResponse)]),
          () => ListBuilder<BusinessResponse>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BusinessSummary)]),
          () => ListBuilder<BusinessSummary>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CaptionWord)]),
          () => ListBuilder<CaptionWord>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CompletedPartInput)]),
          () => ListBuilder<CompletedPartInput>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CropKeyframe)]),
          () => ListBuilder<CropKeyframe>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(FieldError)]),
          () => ListBuilder<FieldError>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(JobOutputItem)]),
          () => ListBuilder<JobOutputItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(LocationInner)]),
          () => ListBuilder<LocationInner>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(PlanItemResponse)]),
          () => ListBuilder<PlanItemResponse>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(PolicyFindingResponse)]),
          () => ListBuilder<PolicyFindingResponse>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(PresignedPartSchema)]),
          () => ListBuilder<PresignedPartSchema>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ProjectListItem)]),
          () => ListBuilder<ProjectListItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ProviderStatusItem)]),
          () => ListBuilder<ProviderStatusItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(RouteItem)]),
          () => ListBuilder<RouteItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(RenderOutputResponse)]),
          () => ListBuilder<RenderOutputResponse>())
      ..addBuilderFactory(
          const FullType(BuiltList,
              const [const FullType(RouteEditBodyProviderOrderEnum)]),
          () => ListBuilder<RouteEditBodyProviderOrderEnum>())
      ..addBuilderFactory(
          const FullType(BuiltList,
              const [const FullType(RouteUpdateBodyProviderOrderEnum)]),
          () => ListBuilder<RouteUpdateBodyProviderOrderEnum>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(SessionItem)]),
          () => ListBuilder<SessionItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(SuggestionItem)]),
          () => ListBuilder<SuggestionItem>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(TicketSectionResponse)]),
          () => ListBuilder<TicketSectionResponse>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(TicketSummaryResponse)]),
          () => ListBuilder<TicketSummaryResponse>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ValidationError)]),
          () => ListBuilder<ValidationError>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(VideoClipItem)]),
          () => ListBuilder<VideoClipItem>())
      ..addBuilderFactory(
          const FullType(BuiltMap,
              const [const FullType(String), const FullType(DependencyStatus)]),
          () => MapBuilder<String, DependencyStatus>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(TicketMessagePublic)]),
          () => ListBuilder<TicketMessagePublic>()))
    .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
