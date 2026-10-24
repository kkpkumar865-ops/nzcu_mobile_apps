import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/models/safety_contact_model.dart';
import 'package:nzcu_user/services/endpoint_services/safety_contacts_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class EmergencyContactsController extends GetxController {
  final SafetyContactsService _safetyContactsService = SafetyContactsService();
  static final _log = TalkerService.instance;

  /// List of safety contacts from the backend
  RxList<SafetyContact> contacts = <SafetyContact>[].obs;

  /// Loading state
  RxBool isLoading = false.obs;

  /// Maximum contacts allowed
  RxInt maxLimit = 5.obs;

  @override
  void onInit() {
    super.onInit();
    fetchContacts();
  }

  /// Fetch all contacts from the backend
  Future<void> fetchContacts() async {
    isLoading.value = true;
    try {
      final response = await _safetyContactsService.getContacts();
      if (response != null && response.success) {
        contacts.value = response.contacts;
        maxLimit.value = response.maxLimit;
        _log.info('📱 Fetched ${contacts.length} contacts');
      } else {
        _log.warning('📱 Failed to fetch contacts');
      }
    } catch (e) {
      _log.error('📱 Error fetching contacts: $e');
      _showMessage('Failed to fetch contacts', true);
    } finally {
      isLoading.value = false;
    }
  }

  /// Pick a contact from the device and add it to the backend
  Future<void> pickContact() async {
    if (contacts.length >= maxLimit.value) {
      _showMessage(
        'You can add a maximum of ${maxLimit.value} contacts only',
        true,
      );
      return;
    }

    if (await requestPermission()) {
      try {
        final contact = await FlutterContacts.openExternalPick();

        if (contact != null) {
          final fullContact = await FlutterContacts.getContact(
            contact.id,
            withProperties: true,
          );

          if (fullContact != null) {
            if (fullContact.phones.isEmpty) {
              _showMessage('This contact has no phone number', true);
              return;
            }

            final name = fullContact.displayName;
            final phone = fullContact.phones.first.number;

            // Check if contact already exists (by phone number)
            bool alreadyExists = contacts.any(
              (c) =>
                  c.number == phone ||
                  c.number.replaceAll(' ', '') == phone.replaceAll(' ', ''),
            );

            if (alreadyExists) {
              _showMessage('This contact is already added', true);
              return;
            }

            // Add contact to backend
            await addContact(name: name, number: phone);
          }
        }
      } catch (e) {
        _showMessage('Error picking contact: $e', true);
      }
    }
  }

  /// Add a contact to the backend
  Future<void> addContact({
    required String name,
    required String number,
  }) async {
    isLoading.value = true;
    try {
      final response = await _safetyContactsService.addContact(
        name: name,
        number: number,
      );

      if (response != null && response.success) {
        contacts.value = response.contacts;
        _showMessage('Contact added successfully', false);
      } else {
        _showMessage('Failed to add contact', true);
      }
    } catch (e) {
      _log.error('📱 Error adding contact: $e');
      _showMessage('Failed to add contact', true);
    } finally {
      isLoading.value = false;
    }
  }

  /// Update a contact on the backend
  Future<void> updateContact({
    required String contactId,
    required String name,
    required String number,
  }) async {
    isLoading.value = true;
    try {
      final response = await _safetyContactsService.updateContact(
        contactId: contactId,
        name: name,
        number: number,
      );

      if (response != null && response.success) {
        contacts.value = response.contacts;
        _showMessage('Contact updated successfully', false);
      } else {
        _showMessage('Failed to update contact', true);
      }
    } catch (e) {
      _log.error('📱 Error updating contact: $e');
      _showMessage('Failed to update contact', true);
    } finally {
      isLoading.value = false;
    }
  }

  /// Delete a contact from the backend
  Future<void> deleteContact(String contactId) async {
    isLoading.value = true;
    try {
      final response = await _safetyContactsService.deleteContact(contactId);

      if (response != null && response.success) {
        contacts.value = response.contacts;
        _showMessage('Contact deleted successfully', false);
      } else {
        _showMessage('Failed to delete contact', true);
      }
    } catch (e) {
      _log.error('📱 Error deleting contact: $e');
      _showMessage('Failed to delete contact', true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> requestPermission() async {
    PermissionStatus permission = await Permission.contacts.status;

    if (permission.isDenied) {
      permission = await Permission.contacts.request();
    }

    if (permission.isPermanentlyDenied) {
      _showMessage(
        'Contact permission denied. Please enable it in settings.',
        true,
      );
      openAppSettings();
      return false;
    }

    return permission.isGranted;
  }

  void _showMessage(String message, bool isError) {
    _log.info('📱 $message');

    isError
        ? CustomSnackbar.showErrorSnackbar(message: message)
        : CustomSnackbar.showSuccessSnackbar(message: message);
  }
}
