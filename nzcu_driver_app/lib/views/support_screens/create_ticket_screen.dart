import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_driver/controllers/support_controllers/support_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';

class CreateTicketScreen extends StatefulWidget {
  final String? prefilledCategory;
  final String? relatedOrderId;

  const CreateTicketScreen({
    super.key,
    this.prefilledCategory,
    this.relatedOrderId,
  });

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  late final SupportController supportController;

  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  String? selectedCategory;

  final List<String> categories = [
    'rideIssue',
    'payment',
    'account',
    'driverIssue',
    'other',
  ];

  @override
  void initState() {
    super.initState();

    supportController = Get.isRegistered<SupportController>()
        ? Get.find<SupportController>()
        : Get.put(SupportController());

    selectedCategory = categories.contains(widget.prefilledCategory)
        ? widget.prefilledCategory
        : categories.first;
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submitTicket() {
    if (supportController.isSendingMessage.value) return;

    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill all fields',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (selectedCategory == null) return;

    supportController.createTicket(
      selectedCategory!,
      subject,
      message,
      relatedOrderId: widget.relatedOrderId,
    );
  }

  String _formatCategory(String category) {
    switch (category) {
      case 'rideIssue':
        return 'Ride Issue';
      case 'driverIssue':
        return 'Driver Issue';
      default:
        return category.capitalizeFirst ?? category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: CustomText(
          text: 'Create Ticket',
          textFontSize: w * 0.05,
          textFontWeight: FontWeight.w600,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(w * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: 'Category',
              textFontSize: w * 0.04,
              textFontWeight: FontWeight.w500,
            ),
            SizedBox(height: w * 0.02),
            Container(
              padding: EdgeInsets.symmetric(horizontal: w * 0.04),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: selectedCategory,
                  items: categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(_formatCategory(category)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => selectedCategory = value);
                  },
                ),
              ),
            ),
            SizedBox(height: w * 0.04),
            CustomText(
              text: 'Subject',
              textFontSize: w * 0.04,
              textFontWeight: FontWeight.w500,
            ),
            SizedBox(height: w * 0.02),
            TextField(
              controller: _subjectController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Brief summary of the issue',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            SizedBox(height: w * 0.04),
            CustomText(
              text: 'Message',
              textFontSize: w * 0.04,
              textFontWeight: FontWeight.w500,
            ),
            SizedBox(height: w * 0.02),
            TextField(
              controller: _messageController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Describe your issue in detail...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            SizedBox(height: w * 0.08),
            Obx(
              () => AppButtons.solid(
                context: context,
                text: supportController.isSendingMessage.value
                    ? 'Submitting...'
                    : 'Submit Ticket',
                onClicked: _submitTicket,
                isFullWidth: true,
                backgroundColor: ColorsList.mainButtonColor,
                textColor: ColorsList.mainButtonTextColor,
                fontSize: w * 0.045,
                height: w * 0.140,
                radius: 12.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
