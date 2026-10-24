import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:nzcu_user/controller/contact_controller.dart';
// import '../apis/safety_contact_apis.dart';

class ContactsScreen extends StatelessWidget {
  final ContactController controller = Get.put(ContactController());
  // final SafetyContactApis safetyApi = Get.put(SafetyContactApis());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Phone Contacts")),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.contacts.isEmpty) {
          return Center(child: Text("No contacts found"));
        }

        return ListView.builder(
          itemCount: controller.contacts.length,
          itemBuilder: (context, index) {
            final Contact c = controller.contacts[index];
            final String phone = c.phones.isNotEmpty
                ? c.phones.first.number
                : "No Number";

            return Obx(() {
              bool isSelected = controller.selectedContact.value == c;

              return ListTile(
                leading: CircleAvatar(child: Text(c.displayName[0])),
                title: Text(c.displayName),
                subtitle: Text(phone),
                trailing: isSelected
                    ? GestureDetector(
                        onTap: () async {
                          // Call API with selected contact
                          // await safetyApi.addSafetyContact([phone]);

                          // // Pop screen after API call
                          // Navigator.pop(context, c); // optionally return contact
                        },
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.green,
                          child: Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      )
                    : null,
                // Long press to select contact
                onLongPress: () {
                  controller.selectedContact.value = c;
                },
              );
            });
          },
        );
      }),
    );
  }
}
