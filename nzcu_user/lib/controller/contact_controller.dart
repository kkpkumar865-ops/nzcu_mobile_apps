import 'package:get/get.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class ContactController extends GetxController {
  var isLoading = false.obs;
  var contacts = <Contact>[].obs;
  var selectedContact = Rxn<Contact>(); // track selected contact

  @override
  void onInit() {
    super.onInit();
    fetchContacts();
  }

  void fetchContacts() async {
    isLoading.value = true;
    if (await FlutterContacts.requestPermission()) {
      contacts.value = await FlutterContacts.getContacts(withProperties: true);
    }
    isLoading.value = false;
  }
}
