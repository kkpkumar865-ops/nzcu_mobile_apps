import 'package:get/get.dart';
import 'package:nzcu_driver/modals/support_modals/support_ticket_model.dart';
import 'package:nzcu_driver/modals/support_modals/support_message_model.dart';
import 'package:nzcu_driver/services/apiservices/support_api_service.dart';
import 'package:nzcu_driver/services/apiservices/support_socket_service.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class SupportController extends GetxController {
  final RxList<SupportTicketModel> tickets = <SupportTicketModel>[].obs;
  final RxList<SupportMessageModel> activeMessages =
      <SupportMessageModel>[].obs;

  final RxBool isLoadingTickets = false.obs;
  final RxBool isLoadingMessages = false.obs;
  final RxBool isSendingMessage = false.obs;

  final Rxn<SupportTicketModel> activeTicket = Rxn<SupportTicketModel>();

  final SupportSocketService _socketService = SupportSocketService();

  int _chatRequestId = 0;

  @override
  void onInit() {
    super.onInit();

    _socketService.connect();

    _socketService.onMessageReceived = (data) {
      try {
        final msgData = data['message'];
        final ticketId = data['ticketId'];

        if (msgData == null) return;

        final currentTicketId = activeTicket.value?.id;

        if (currentTicketId == null || currentTicketId != ticketId) {
          return;
        }

        final newMessage = SupportMessageModel.fromJson(msgData);

        activeMessages.add(newMessage);

        _socketService.markRead(currentTicketId);

        AppLogger.d('Support message received successfully');
      } catch (e) {
        AppLogger.d('Error receiving support message: $e');
      }
    };

    _socketService.onTicketUpdated = (data) {
      try {
        final ticketId = data['ticketId'];
        final newStatus = data['status'];

        final currentTicket = activeTicket.value;

        if (currentTicket?.id == ticketId && newStatus != null) {
          activeTicket.value = SupportTicketModel(
            id: currentTicket!.id,
            ticketNumber: currentTicket.ticketNumber,
            userId: currentTicket.userId,
            userModel: currentTicket.userModel,
            category: currentTicket.category,
            subject: currentTicket.subject,
            priority: currentTicket.priority,
            status: newStatus,
            relatedOrderId: currentTicket.relatedOrderId,
            createdAt: currentTicket.createdAt,
            updatedAt: currentTicket.updatedAt,
          );
        }

        fetchTickets();
      } catch (e) {
        AppLogger.d('Error updating support ticket: $e');
      }
    };
  }

  @override
  void onClose() {
    _chatRequestId++;

    final ticketId = activeTicket.value?.id;

    if (ticketId != null) {
      _socketService.leaveTicketRoom(ticketId);
    }

    activeTicket.value = null;
    activeMessages.clear();

    _socketService.disconnect();

    super.onClose();
  }

  Future<void> fetchTickets() async {
    isLoadingTickets.value = true;

    try {
      final res = await SupportApiServices.getUserTickets();

      if (res.success == true && res.tickets != null) {
        tickets.assignAll(res.tickets!);
        AppLogger.d('Support tickets fetched successfully');
      } else {
        AppLogger.d('Failed to fetch support tickets');
      }
    } catch (e) {
      AppLogger.d('Error fetching support tickets: $e');
    } finally {
      isLoadingTickets.value = false;
    }
  }

  Future<void> createTicket(
    String category,
    String subject,
    String message, {
    String? relatedOrderId,
  }) async {
    if (isSendingMessage.value) return;

    isSendingMessage.value = true;

    try {
      final res = await SupportApiServices.createTicket(
        category: category,
        subject: subject,
        message: message,
        relatedOrderId: relatedOrderId,
      );

      if (res.success == true && res.data != null) {
        tickets.insert(0, res.data!);

        CustomToast.showSuccess('Ticket created successfully');

        Get.back();
      } else {
        CustomToast.showError(res.message ?? 'Failed to create ticket');
      }
    } catch (e) {
      AppLogger.d('Error creating support ticket: $e');
      CustomToast.showError('Something went wrong. Please try again.');
    } finally {
      isSendingMessage.value = false;
    }
  }

  Future<void> openTicketChat(SupportTicketModel ticket) async {
    final ticketId = ticket.id;

    if (ticketId == null) {
      CustomToast.showError('Invalid support ticket');
      return;
    }

    final requestId = ++_chatRequestId;

    final previousTicketId = activeTicket.value?.id;

    if (previousTicketId != null && previousTicketId != ticketId) {
      _socketService.leaveTicketRoom(previousTicketId);
    }

    activeTicket.value = ticket;
    activeMessages.clear();

    _socketService.joinTicketRoom(ticketId);
    _socketService.markRead(ticketId);

    isLoadingMessages.value = true;

    try {
      final res = await SupportApiServices.getTicketMessages(
        ticketId: ticketId,
      );

      if (requestId != _chatRequestId || activeTicket.value?.id != ticketId) {
        return;
      }

      if (res.success == true && res.messages != null) {
        // Keep messages received over the socket while the history request
        // was in flight.
        activeMessages.assignAll([...res.messages!, ...activeMessages]);
        AppLogger.d('Support messages fetched successfully');
      } else {
        AppLogger.d('Failed to fetch support messages');
      }
    } catch (e) {
      AppLogger.d('Error fetching support messages: $e');
    } finally {
      if (requestId == _chatRequestId) {
        isLoadingMessages.value = false;
      }
    }
  }

  void closeTicketChat() {
    _chatRequestId++;

    final ticketId = activeTicket.value?.id;

    if (ticketId != null) {
      _socketService.leaveTicketRoom(ticketId);
    }

    activeTicket.value = null;
    activeMessages.clear();
    isLoadingMessages.value = false;
  }

  Future<void> sendMessage(String text) async {
    final message = text.trim();
    final ticketId = activeTicket.value?.id;

    if (message.isEmpty || ticketId == null) {
      AppLogger.d('Cannot send message: empty text or invalid ticket');
      return;
    }

    try {
      _socketService.sendMessage(ticketId, message);

      AppLogger.d('Support message emitted for ticket: $ticketId');
    } catch (e) {
      AppLogger.d('Error sending support message: $e');
      CustomToast.showError('Unable to send message. Please try again.');
    }
  }

  void setTyping(bool isTyping) {
    final ticketId = activeTicket.value?.id;

    if (ticketId != null) {
      _socketService.setTyping(ticketId, isTyping);
    }
  }
}
