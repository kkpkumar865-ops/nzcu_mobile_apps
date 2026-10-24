import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/safety_contact_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';

class SafetyContactsService {
  DioService get _dioService => Get.find<DioService>();

  /// GET - Fetch all safety contacts
  Future<SafetyContactsResponse?> getContacts() async {
    try {
      TalkerService.instance.info(
        '📱 SafetyContactsService: Fetching contacts...',
      );
      final response = await _dioService.get(ApiPath.safetyContacts);

      if (response != null && response.data is Map<String, dynamic>) {
        TalkerService.instance.info(
          '📱 SafetyContactsService: Response: ${response.data}',
        );
        return SafetyContactsResponse.fromJson(response.data);
      }
      return null;
    } catch (e) {
      TalkerService.instance.info('📱 SafetyContactsService Error (GET): $e');
      return null;
    }
  }

  /// POST - Add a new safety contact
  Future<SafetyContactsResponse?> addContact({
    required String name,
    required String number,
  }) async {
    try {
      final data = {'name': name, 'number': number};

      TalkerService.instance.info(
        '📱 SafetyContactsService: Adding contact: $data',
      );
      final response = await _dioService.post(
        ApiPath.safetyContacts,
        data: data,
      );

      if (response != null && response.data is Map<String, dynamic>) {
        TalkerService.instance.info(
          '📱 SafetyContactsService: Add response: ${response.data}',
        );
        return SafetyContactsResponse.fromJson(response.data);
      }
      return null;
    } catch (e) {
      TalkerService.instance.info('📱 SafetyContactsService Error (POST): $e');
      return null;
    }
  }

  /// PUT - Update an existing safety contact
  Future<SafetyContactsResponse?> updateContact({
    required String contactId,
    required String name,
    required String number,
  }) async {
    try {
      final path = ApiPath.safetyContactById.replaceAll(
        '<contactId>',
        contactId,
      );
      final data = {'name': name, 'number': number};

      TalkerService.instance.info(
        '📱 SafetyContactsService: Updating contact $contactId: $data',
      );
      final response = await _dioService.put(path, data: data);

      if (response != null && response.data is Map<String, dynamic>) {
        TalkerService.instance.info(
          '📱 SafetyContactsService: Update response: ${response.data}',
        );
        return SafetyContactsResponse.fromJson(response.data);
      }
      return null;
    } catch (e) {
      TalkerService.instance.info('📱 SafetyContactsService Error (PUT): $e');
      return null;
    }
  }

  /// DELETE - Remove a safety contact
  Future<SafetyContactsResponse?> deleteContact(String contactId) async {
    try {
      final path = ApiPath.safetyContactById.replaceAll(
        '<contactId>',
        contactId,
      );

      TalkerService.instance.info(
        '📱 SafetyContactsService: Deleting contact $contactId',
      );
      final response = await _dioService.delete(path);

      if (response != null && response.data is Map<String, dynamic>) {
        TalkerService.instance.info(
          '📱 SafetyContactsService: Delete response: ${response.data}',
        );
        return SafetyContactsResponse.fromJson(response.data);
      }
      return null;
    } catch (e) {
      TalkerService.instance.info(
        '📱 SafetyContactsService Error (DELETE): $e',
      );
      return null;
    }
  }
}
