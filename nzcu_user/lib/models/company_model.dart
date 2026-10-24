class CompanyModel {
  bool? success;
  String? message;
  CompanyData? data;

  CompanyModel({this.success, this.message, this.data});

  CompanyModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? CompanyData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class CompanyData {
  String? sId;
  String? aboutUs;
  String? agreement;
  String? companyName;
  String? contactNumber;
  String? termAndCondition;
  String? privacyPolicy;
  String? supportEmail;
  String? helpandSupport;
  String? timing;
  String? website;
  String? whatsappNumber;
  String? address;
  String? favIcon;
  String? logo;
  String? facebookIcon;
  String? instagramIcon;
  String? linkedinIcon;
  String? twitterIcon;
  String? youtubeIcon;
  int? driverFindRadiusKm;
  int? refferalAmount;
  int? driverCommision;
  String? googlePlayStoreAppLink;

  CompanyData({
    this.sId,
    this.aboutUs,
    this.agreement,
    this.companyName,
    this.contactNumber,
    this.termAndCondition,
    this.privacyPolicy,
    this.supportEmail,
    this.helpandSupport,
    this.timing,
    this.website,
    this.whatsappNumber,
    this.address,
    this.favIcon,
    this.logo,
    this.facebookIcon,
    this.instagramIcon,
    this.linkedinIcon,
    this.twitterIcon,
    this.youtubeIcon,
    this.driverFindRadiusKm,
    this.refferalAmount,
    this.driverCommision,
    this.googlePlayStoreAppLink,
  });

  CompanyData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    aboutUs = json['aboutUs'];
    agreement = json['agreement'];
    companyName = json['companyName'];
    contactNumber = json['contactNumber'];
    termAndCondition = json['termAndCondition'];
    privacyPolicy = json['privacyPolicy'];
    supportEmail = json['supportEmail'];
    helpandSupport = json['helpandSupport'];
    timing = json['timing'];
    website = json['website'];
    whatsappNumber = json['whatsappNumber'];
    address = json['address'];
    favIcon = json['favIcon'];
    logo = json['logo'];
    facebookIcon = json['facebookIcon'];
    instagramIcon = json['instagramIcon'];
    linkedinIcon = json['linkedinIcon'];
    twitterIcon = json['twitterIcon'];
    youtubeIcon = json['youtubeIcon'];
    driverFindRadiusKm = json['driverFindRadiusKm'];
    refferalAmount = json['refferalAmount'];
    driverCommision = json['driverCommision'];
    googlePlayStoreAppLink = json['googlePlayStoreAppLink'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['aboutUs'] = aboutUs;
    data['agreement'] = agreement;
    data['companyName'] = companyName;
    data['contactNumber'] = contactNumber;
    data['termAndCondition'] = termAndCondition;
    data['privacyPolicy'] = privacyPolicy;
    data['supportEmail'] = supportEmail;
    data['helpandSupport'] = helpandSupport;
    data['timing'] = timing;
    data['website'] = website;
    data['whatsappNumber'] = whatsappNumber;
    data['address'] = address;
    data['favIcon'] = favIcon;
    data['logo'] = logo;
    data['facebookIcon'] = facebookIcon;
    data['instagramIcon'] = instagramIcon;
    data['linkedinIcon'] = linkedinIcon;
    data['twitterIcon'] = twitterIcon;
    data['youtubeIcon'] = youtubeIcon;
    data['driverFindRadiusKm'] = driverFindRadiusKm;
    data['refferalAmount'] = refferalAmount;
    data['driverCommision'] = driverCommision;
    data['googlePlayStoreAppLink'] = googlePlayStoreAppLink;
    return data;
  }
}
