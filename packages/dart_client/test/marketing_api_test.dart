import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for MarketingApi
void main() {
  final instance = ReelvaniApi().getMarketingApi();

  group(MarketingApi, () {
    // Record a cookie-free first-party marketing event (no PII, no IP stored)
    //
    //Future<BuiltMap<String, String?>> postMarketingEventV1AnalyticsEventPost(MarketingEventBody marketingEventBody) async
    test('test postMarketingEventV1AnalyticsEventPost', () async {
      // TODO
    });

    // Join the public waitlist (phone or email, consent, honeypot, rate limit, dedupe, no OTP)
    //
    //Future<WaitlistJoinResponse> postWaitlistV1WaitlistPost(WaitlistJoinBody waitlistJoinBody) async
    test('test postWaitlistV1WaitlistPost', () async {
      // TODO
    });

  });
}
