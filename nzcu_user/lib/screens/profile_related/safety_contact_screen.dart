import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/emergency_contacts_controller.dart';
import 'package:nzcu_user/models/safety_contact_model.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';

class EmergencyContactsScreen extends StatelessWidget {
  const EmergencyContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EmergencyContactsController contactController = Get.put(
      EmergencyContactsController(),
    );
    final size = MediaQuery.of(context).size;
    double w = MediaQuery.of(context).size.width;
    final width = size.width;
    final height = size.height;

    final horizontalPadding = width * 0.03;
    final verticalSpacing = height * 0.03;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        titleSpacing: w * .03,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                CustomNavigator.pop(context);
              },
              child: Icon(
                Icons.arrow_back,
                size: w * .06,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: w * .02),
            AppFonts.textPoppins(
              context,
              "Emergency Contacts",
              w * .05,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SizedBox(height: verticalSpacing),

            // Search Bar
            // Container(
            //   height: height * 0.062,
            //   decoration: BoxDecoration(
            //     color: Colors.grey[100],
            //     borderRadius: BorderRadius.circular(12),
            //   ),
            //   child: TextField(
            //     onTap: () async {},
            //     decoration: InputDecoration(
            //       hintText: 'Search Contacts',
            //       hintStyle: TextStyle(
            //         color: Colors.grey[600],
            //         fontSize: width * 0.04,
            //       ),
            //       prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
            //       suffixIcon: Icon(Icons.mic, color: Colors.grey[600]),
            //       border: InputBorder.none,
            //       contentPadding: EdgeInsets.symmetric(
            //         vertical: height * 0.015,
            //       ),
            //     ),
            //   ),
            // ),

            // Info Text - on its own line
            Obx(
              () => Padding(
                padding: EdgeInsets.only(top: w * .02, bottom: w * .03),
                child: AppFonts.textPoppins(
                  context,
                  "You can add maximum ${contactController.maxLimit.value} contacts.",
                  w * .035,
                  FontWeight.w500,
                  AppColors.black,
                  TextAlign.start,
                  TextOverflow.visible,
                ),
              ),
            ),

            // Contact List or Empty/Loading state
            Expanded(
              child: Obx(() {
                if (contactController.isLoading.value &&
                    contactController.contacts.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: Colors.teal.shade600,
                    ),
                  );
                }

                if (contactController.contacts.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Add More Button at top when no contacts
                      _buildAddMoreButton(context, contactController, w),
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                "assets/images/noemergencyContact.png",
                                width: w * 0.5,
                              ),
                              SizedBox(height: height * 0.03),
                              AppFonts.textPoppins(
                                context,
                                "No Emergency Contacts Added Yet",
                                w * 0.045,
                                FontWeight.w600,
                                AppColors.black,
                                TextAlign.center,
                                TextOverflow.visible,
                              ),
                              SizedBox(height: 8),
                              AppFonts.textPoppins(
                                context,
                                "Add contacts to notify them in case of an emergency.",
                                w * 0.035,
                                FontWeight.w400,
                                Colors.grey[500]!,
                                TextAlign.center,
                                TextOverflow.visible,
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }

                // Has contacts - show list with Add button below cards (not at bottom)
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Contact cards
                      ...contactController.contacts.map((contact) {
                        return Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(bottom: height * 0.02),
                          padding: EdgeInsets.all(width * 0.05),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: _buildContactTile(
                            context: context,
                            size: size,
                            contact: contact,
                            controller: contactController,
                            onEdit: () {
                              _showEditDialog(
                                context,
                                contactController,
                                contact,
                              );
                            },
                            onDelete: () {
                              _showDeleteConfirmation(
                                context,
                                contactController,
                                contact,
                              );
                            },
                          ),
                        );
                      }),
                      // Add More Button - right below the last card
                      _buildAddMoreButton(context, contactController, w),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddMoreButton(
    BuildContext context,
    EmergencyContactsController controller,
    double w,
  ) {
    return Obx(() {
      if (controller.contacts.length >= controller.maxLimit.value) {
        return const SizedBox.shrink();
      }
      return AppButtons.solid(
        context: context,
        text: controller.isLoading.value ? "Adding..." : "+ Add More",
        onClicked: controller.isLoading.value
            ? () {}
            : () {
                controller.pickContact();
              },
        radius: 10,
        width: w * .32,
        height: w * .1,
        fontSize: w * .038,
        fontWeight: FontWeight.w500,
        textColor: AppColors.black,
        padding: EdgeInsets.zero,
      );
    });
  }

  void _showDeleteConfirmation(
    BuildContext context,
    EmergencyContactsController controller,
    SafetyContact contact,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Contact'),
        content: Text('Are you sure you want to remove ${contact.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              controller.deleteContact(contact.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    EmergencyContactsController controller,
    SafetyContact contact,
  ) {
    final nameController = TextEditingController(text: contact.name);
    final numberController = TextEditingController(text: contact.number);
    String? nameError;
    String? numberError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Edit Contact'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Name',
                    border: const OutlineInputBorder(),
                    errorText: nameError,
                  ),
                  onChanged: (_) {
                    if (nameError != null) {
                      setState(() => nameError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: numberController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    border: const OutlineInputBorder(),
                    errorText: numberError,
                  ),
                  keyboardType: TextInputType.phone,
                  onChanged: (_) {
                    if (numberError != null) {
                      setState(() => numberError = null);
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  final newName = nameController.text.trim();
                  final newNumber = numberController.text.trim();

                  // Extract only digits from phone number for validation
                  final digitsOnly = newNumber.replaceAll(RegExp(r'[^\d]'), '');

                  bool isValid = true;

                  // Validate name (must be greater than 3 characters)
                  if (newName.length <= 2) {
                    setState(() {
                      nameError = 'Name must be more than 3 characters';
                    });
                    isValid = false;
                  }

                  // Validate phone (must be exactly 10 digits)
                  if (digitsOnly.length != 10) {
                    setState(() {
                      numberError = 'Phone number must be exactly 10 digits';
                    });
                    isValid = false;
                  }

                  if (!isValid) return;

                  Navigator.of(ctx).pop();
                  controller.updateContact(
                    contactId: contact.id,
                    name: newName,
                    number: newNumber,
                  );
                },
                child: Text(
                  'Save',
                  style: TextStyle(color: Colors.teal.shade600),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContactTile({
    required BuildContext context,
    required Size size,
    required SafetyContact contact,
    required EmergencyContactsController controller,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    final width = size.width;
    final initial = contact.name.isNotEmpty
        ? contact.name[0].toUpperCase()
        : '?';

    return Row(
      children: [
        CircleAvatar(
          radius: width * 0.07,
          backgroundColor: Colors.teal.shade50,
          child: AppFonts.textPoppins(
            context,
            initial,
            width * .06,
            FontWeight.w500,
            Colors.teal.shade600,
            TextAlign.start,
            TextOverflow.visible,
          ),
        ),
        SizedBox(width: width * 0.04),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFonts.textPoppins(
                context,
                contact.name,
                width * .048,
                FontWeight.w500,
                Colors.teal.shade600,
                TextAlign.start,
                TextOverflow.visible,
              ),
              SizedBox(height: size.height * 0.005),
              AppFonts.textPoppins(
                context,
                contact.number,
                width * .042,
                FontWeight.w500,
                AppColors.mediumGray,
                TextAlign.start,
                TextOverflow.visible,
              ),
            ],
          ),
        ),
        // Edit button
        IconButton(
          icon: Icon(Icons.edit_outlined, color: Colors.teal.shade600),
          iconSize: width * 0.06,
          onPressed: onEdit,
        ),
        // Delete button
        IconButton(
          icon: Icon(Icons.delete_outline, color: Colors.grey[600]),
          iconSize: width * 0.06,
          onPressed: onDelete,
        ),
      ],
    );
  }
}
