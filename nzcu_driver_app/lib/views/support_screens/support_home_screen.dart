import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_driver/controllers/support_controllers/support_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:nzcu_driver/views/support_screens/create_ticket_screen.dart';
import 'package:nzcu_driver/views/support_screens/ticket_chat_screen.dart';

class SupportHomeScreen extends StatefulWidget {
  const SupportHomeScreen({super.key});

  @override
  State<SupportHomeScreen> createState() => _SupportHomeScreenState();
}

class _SupportHomeScreenState extends State<SupportHomeScreen> {
  late final SupportController supportController;

  @override
  void initState() {
    super.initState();

    supportController = Get.isRegistered<SupportController>()
        ? Get.find<SupportController>()
        : Get.put(SupportController());

    supportController.fetchTickets();
  }

  Color _getStatusColor(String? status) {
    final normalizedStatus = (status ?? 'open').toLowerCase().replaceAll(
      RegExp(r'[_\s-]'),
      '',
    );

    switch (normalizedStatus) {
      case 'open':
        return Colors.green;
      case 'assigned':
      case 'inprogress':
        return Colors.blue;
      case 'waitingonuser':
        return Colors.orange;
      case 'resolved':
      case 'closed':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        centerTitle: true,
        title: CustomText(
          text: 'Help & Support',
          textFontSize: w * 0.05,
          textFontWeight: FontWeight.w600,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: ColorsList.mainButtonColor,
        onPressed: () {
          CustomNavigator.push(context, const CreateTicketScreen());
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Ticket', style: TextStyle(color: Colors.white)),
      ),
      body: Obx(() {
        if (supportController.isLoadingTickets.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (supportController.tickets.isEmpty) {
          return Center(
            child: CustomText(
              text: 'No active support tickets.',
              textFontSize: w * 0.045,
              textColor: Colors.grey,
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(w * 0.04),
          itemCount: supportController.tickets.length,
          itemBuilder: (context, index) {
            final ticket = supportController.tickets[index];
            final statusColor = _getStatusColor(ticket.status);

            return Card(
              elevation: 2,
              margin: EdgeInsets.only(bottom: w * 0.03),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.all(w * 0.04),
                title: CustomText(
                  text: ticket.subject ?? 'Support Request',
                  textFontSize: w * 0.045,
                  textFontWeight: FontWeight.w600,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: w * 0.02),
                    CustomText(
                      text: 'Ticket: #${ticket.ticketNumber}',
                      textFontSize: w * 0.035,
                      textColor: Colors.grey,
                    ),
                    SizedBox(height: w * 0.02),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        (ticket.status ?? 'open').toUpperCase(),
                        style: TextStyle(
                          fontSize: w * 0.03,
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  CustomNavigator.push(
                    context,
                    TicketChatScreen(ticket: ticket),
                  );
                },
              ),
            );
          },
        );
      }),
    );
  }
}
