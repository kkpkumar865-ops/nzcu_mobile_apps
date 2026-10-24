/// Model for a single safety contact from the API
class SafetyContact {
  final String id;
  final String name;
  final String number;

  SafetyContact({required this.id, required this.name, required this.number});

  factory SafetyContact.fromJson(Map<String, dynamic> json) {
    return SafetyContact(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      number: json['number'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'number': number};
  }
}

/// Response model for safety contacts API
class SafetyContactsResponse {
  final bool success;
  final String message;
  final List<SafetyContact> contacts;
  final int count;
  final int maxLimit;

  SafetyContactsResponse({
    required this.success,
    required this.message,
    required this.contacts,
    required this.count,
    required this.maxLimit,
  });

  factory SafetyContactsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    List<SafetyContact> contactsList = [];

    if (data != null && data['contacts'] != null) {
      contactsList = (data['contacts'] as List)
          .map((c) => SafetyContact.fromJson(c as Map<String, dynamic>))
          .toList();
    }

    return SafetyContactsResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      contacts: contactsList,
      count: data?['count'] ?? 0,
      maxLimit: data?['maxLimit'] ?? 5,
    );
  }
}
