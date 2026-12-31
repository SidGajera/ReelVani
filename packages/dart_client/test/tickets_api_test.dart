import 'package:test/test.dart';
import 'package:reelvani_api/reelvani_api.dart';


/// tests for TicketsApi
void main() {
  final instance = ReelvaniApi().getTicketsApi();

  group(TicketsApi, () {
    // Create Ticket
    //
    //Future<TicketSummaryResponse> createTicketV1TicketsPost(TicketCreateBody ticketCreateBody, { String authorization }) async
    test('test createTicketV1TicketsPost', () async {
      // TODO
    });

    // Get My Ticket
    //
    //Future<TicketDetailResponse> getMyTicketV1TicketsTicketIdGet(String ticketId, { String authorization }) async
    test('test getMyTicketV1TicketsTicketIdGet', () async {
      // TODO
    });

    // List My Tickets
    //
    //Future<TicketListResponse> listMyTicketsV1TicketsGet({ int limit, String authorization }) async
    test('test listMyTicketsV1TicketsGet', () async {
      // TODO
    });

    // List Ticket Sections
    //
    //Future<TicketSectionsListResponse> listTicketSectionsV1TicketsSectionsGet() async
    test('test listTicketSectionsV1TicketsSectionsGet', () async {
      // TODO
    });

    // Rate Resolved Ticket
    //
    //Future<TicketSummaryResponse> rateResolvedTicketV1TicketsTicketIdRatePost(String ticketId, TicketRateBody ticketRateBody, { String authorization }) async
    test('test rateResolvedTicketV1TicketsTicketIdRatePost', () async {
      // TODO
    });

    // Reply To My Ticket
    //
    //Future<TicketMessagePublic> replyToMyTicketV1TicketsTicketIdRepliesPost(String ticketId, TicketReplyBody ticketReplyBody, { String authorization }) async
    test('test replyToMyTicketV1TicketsTicketIdRepliesPost', () async {
      // TODO
    });

  });
}
