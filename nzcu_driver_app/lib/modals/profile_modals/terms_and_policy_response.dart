class Termsandpolicyresponse {
  bool? success;
  String? message;
  Data? data;

  Termsandpolicyresponse({this.success, this.message, this.data});

  factory Termsandpolicyresponse.fromJson(Map<String, dynamic> json) {
    return Termsandpolicyresponse(
      success: json['success'] as bool?,
      message: json['message']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? Data.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data?.toJson()};
  }
}

class Data {
  String? id;
  String? companyName;
  String? address;
  String? contactNumber;
  String? whatsappNumber;
  String? privacyPolicy;
  String? termAndCondition;
  String? helpandSupport;
  String? aboutUs;
  String? supportEmail;
  String? description;
  String? logo;
  String? favIcon;
  String? website;
  String? timing;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  int? driverCommision;
  int? driverWalletLimit;

  Data({
    this.id,
    this.companyName,
    this.address,
    this.contactNumber,
    this.whatsappNumber,
    this.privacyPolicy,
    this.termAndCondition,
    this.helpandSupport,
    this.aboutUs,
    this.supportEmail,
    this.description,
    this.logo,
    this.favIcon,
    this.website,
    this.timing,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.driverCommision,
    this.driverWalletLimit,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['_id']?.toString(),
      companyName: json['companyName']?.toString(),
      address: json['address']?.toString(),
      contactNumber: json['contactNumber']?.toString(),
      whatsappNumber: json['whatsappNumber']?.toString(),
      privacyPolicy: json['privacyPolicy']?.toString(),
      termAndCondition: json['termAndCondition']?.toString(),
      helpandSupport: json['helpandSupport']?.toString(),
      aboutUs: json['aboutUs']?.toString(),
      supportEmail: json['supportEmail']?.toString(),
      description: json['description']?.toString(),
      logo: json['logo']?.toString(),
      favIcon: json['favIcon']?.toString(),
      website: json['website']?.toString(),
      timing: json['timing']?.toString(),
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
      v: _parseInt(json['__v']),
      driverCommision: _parseInt(json['driverCommision']),
      driverWalletLimit: _parseInt(json['driverWalletLimit']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'companyName': companyName,
      'address': address,
      'contactNumber': contactNumber,
      'whatsappNumber': whatsappNumber,
      'privacyPolicy': privacyPolicy,
      'termAndCondition': termAndCondition,
      'helpandSupport': helpandSupport,
      'aboutUs': aboutUs,
      'supportEmail': supportEmail,
      'description': description,
      'logo': logo,
      'favIcon': favIcon,
      'website': website,
      'timing': timing,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
      'driverCommision': driverCommision,
      'driverWalletLimit': driverWalletLimit,
    };
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;

    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value.toString());
  }
}
