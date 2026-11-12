class ApiPath {
  // ApiPath._();

  // ============================================================
  // BASE URL CONFIGURATION
  // ============================================================

  static const String baseUri =
      'https://headdress-unframed-exploit.ngrok-free.dev/api/v1';

  // Production API URL
  // static const String baseUri = 'https://api.nzcu.in/api/v1';

  static const String socketUrl =
      'https://headdress-unframed-exploit.ngrok-free.dev';

  // Production Socket URL
  // static const String productionSocketUrl = 'https://api.nzcu.in';

  static const String imageBaseUrl =
      'https://sgp1.digitaloceanspaces.com/satyakabir-bucket/';

  // ============================================================
  // GOOGLE MAPS CONFIGURATION
  // ============================================================

  // Pass API key using:
  // --dart-define=GOOGLE_MAPS_API_KEY=YOUR_API_KEY

  static const String googleApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );

  // ============================================================
  // AUTHENTICATION APIs
  // ============================================================

  static const String registerLogin = '$baseUri/driver/registerLogin';

  static const String verifyOtp = '$baseUri/driver/verifyOtp';

  static const String refreshTokenApi = '$baseUri/auth/refreshToken';

  static const String logoutApi = '$baseUri/auth/logout';

  // ============================================================
  // DRIVER APIs
  // ============================================================

  static const String createVehicle = '$baseUri/createVehicle';

  static const String createPersonalDetails = '$baseUri/driver/register';

  static const String driverImageUpload = '$baseUri/driver/update';

  static const String driverHome = '$baseUri/driver/home';

  static const String editProfile = '$baseUri/driver/update';

  static const String checkVerification = '$baseUri/driver/checkVerification';

  // ============================================================
  // WALLET & PAYMENT APIs
  // ============================================================

  static const String walletApi = '$baseUri/wallet';

  static const String withdrawMoney = '$baseUri/payments/withdraw';

  static const String addWalletApi = '$baseUri/payments/wallet';

  static const String paymentsVerifyApi = '$baseUri/payments/verify';

  // Preserved from the original source.
  // Confirm this endpoint with your backend.
  static const String riderHistory = '$baseUri/payments/verify';

  // ============================================================
  // BANK & RATINGS APIs
  // ============================================================

  static const String ratingsApi = '$baseUri/rating/getDriver';

  static const String bankAccountAdd = '$baseUri/bank-accounts/add';

  // ============================================================
  // COMPANY & CATEGORY APIs
  // ============================================================

  static const String privacyTermsApi = '$baseUri/company/getCompany';

  static const String getAllCategories = '$baseUri/getAllCategories';

  static const String getAllVehicleCategories =
      '$baseUri/getAllVehicleCategories';

  // ============================================================
  // ORDER APIs
  // ============================================================

  static const String orderVerifyOtp = '$baseUri/order/verifyOtp';

  static String orderDetails(String orderId) {
    return '$baseUri/order/${Uri.encodeComponent(orderId)}';
  }

  // ============================================================
  // NOTIFICATION APIs
  // ============================================================

  static const String fcmToken = '$baseUri/fcm/token';

  // ============================================================
  // SUPPORT TICKET APIs
  // ============================================================

  static const String createSupportTicket = '$baseUri/support/ticket';

  static const String getUserSupportTickets = '$baseUri/support/tickets';

  static String getSupportTicketDetail(String ticketId) {
    return '$baseUri/support/ticket/${Uri.encodeComponent(ticketId)}';
  }

  static String getSupportTicketMessages(String ticketId) {
    return '$baseUri/support/ticket/messages/${Uri.encodeComponent(ticketId)}';
  }

  static String sendSupportMessage(String ticketId) {
    return '$baseUri/support/ticket/message/${Uri.encodeComponent(ticketId)}';
  }

  static String rateSupportTicket(String ticketId) {
    return '$baseUri/support/ticket/rate/${Uri.encodeComponent(ticketId)}';
  }

  // ============================================================
  // BACKWARD COMPATIBILITY
  // Old variable names retained to prevent errors in existing files.
  // Gradually replace these with the new lowerCamelCase names.
  // ============================================================

  static const String SOCKET_URL = socketUrl;

  static const String imagebaseUrl = imageBaseUrl;

  static const String driver_image_uplaod = driverImageUpload;

  static const String driver_home = driverHome;

  static const String edit_profile = editProfile;

  static const String wallet_api = walletApi;

  static const String addwalletapi = addWalletApi;

  static const String payments_verify_api = paymentsVerifyApi;

  static const String rider_History = riderHistory;

  static const String ratings_api = ratingsApi;

  static const String bank_account_add = bankAccountAdd;

  static const String privacy_terms_api = privacyTermsApi;

  static const String get_All_Categories = getAllCategories;

  static const String get_all_vehicle_Categories = getAllVehicleCategories;

  static const String order_verify_otp = orderVerifyOtp;

  static const String order_verifed_otp = orderVerifyOtp;
}
