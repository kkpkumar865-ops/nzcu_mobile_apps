import 'package:nzcu_user/utils/env_config.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/company_controller.dart';

/// Centralized API endpoint definitions.
///
/// All environment-dependent base values (URLs, keys) are read from
/// [EnvConfig] which loads values from the `.env` file via `flutter_dotenv`.
class ApiPath {
  /// REST API base URL — configured in `.env` as `BASE_URL`.
  static String get baseUrl => EnvConfig.baseUrl;

  /// Socket.IO server URL — configured in `.env` as `SOCKET_URL`.
  static String get socketUrl => EnvConfig.socketUrl;

  /// Google Maps API key — configured in `.env` as `GOOGLE_MAPS_API_KEY`.
  static String get googleMapsApiKey => EnvConfig.googleMapsApiKey;

  /// Google Places Autocomplete endpoint template.
  static const String googlePlacesAutocomplete =
      "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=<input>&key=<key>&components=country:in";

  /// Google Place Details endpoint template.
  static const String googlePlaceDetails =
      "https://maps.googleapis.com/maps/api/place/details/json?place_id=<placeId>&key=<key>";

  /// Google Play Store link for the app.
  static String get androidAppLink => Get.isRegistered<CompanyController>()
      ? (Get.find<CompanyController>()
                .companyData
                .value
                ?.googlePlayStoreAppLink ??
            EnvConfig.androidAppLink)
      : EnvConfig.androidAppLink;

  // ---------------------------------------------------------------------------
  // Base Image URL
  // ---------------------------------------------------------------------------

  /// Remote image asset base URL — configured in `.env` as `BASE_IMAGE_URL`.
  static String get baseImageUrl => EnvConfig.baseImageUrl;

  // ---------------------------------------------------------------------------
  // Auth Endpoints
  // ---------------------------------------------------------------------------

  /// Check if user exists by phone number.
  static String get userExistsVerification =>
      '$baseUrl/isUserExist?phone=<phone>';

  /// Register or login user.
  static String get userSignup => '$baseUrl/registerLoginUser';

  /// Verify OTP.
  static String get verifyOtp => '$baseUrl/verifyOtp';

  /// Get user by ID.
  static String get getUserById => '$baseUrl/getUserById/';

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  /// Update user profile by ID.
  static String get updateUserProfile => '$baseUrl/updateUserProfile/<id>';

  /// Get referral stats.
  static String get getReferralStats => '$baseUrl/user/referralStats';

  // ---------------------------------------------------------------------------
  // Wallet & Payments
  // ---------------------------------------------------------------------------

  /// Get wallet balance.
  static String get getWallet => '$baseUrl/wallet';

  /// Get transactions for a user.
  static String get getTransactions =>
      '$baseUrl/transactions?userId=<userId>&userType=<userType>';

  /// Create Razorpay order for wallet top-up.
  static String get getRazorpayOrderId => '$baseUrl/payments/wallet';

  /// Verify payment signature.
  static String get verifyPayment => '$baseUrl/payments/verify';

  // ---------------------------------------------------------------------------
  // Promocodes
  // ---------------------------------------------------------------------------

  /// Get all promo codes.
  static String get getPromocodes => '$baseUrl/promocodes/getAll';

  /// Get eligible promo codes by city and category.
  static String get getEligiblePromocodes =>
      '$baseUrl/promocodes/eligible?cityId=<cityId>&category=<category>';

  /// Validate a promo code.
  static String get validatePromocode => '$baseUrl/promocodes/validate';

  // ---------------------------------------------------------------------------
  // Notifications
  // ---------------------------------------------------------------------------

  /// Get all notifications.
  static String get getNotification =>
      '$baseUrl/notification/getAllNotification';

  /// User notifications.
  static String get userNotifications =>
      '$baseUrl/notification/userNotifications';

  /// Save/Update FCM token.
  static String get saveFcmToken => '$baseUrl/fcm/token';

  // ---------------------------------------------------------------------------
  // Favourites / Saved Addresses
  // ---------------------------------------------------------------------------

  /// Get / Add favourite addresses.
  static String get getFavourites => '$baseUrl/address/favourites';

  /// Add favourite address.
  static String get addFavourite => '$baseUrl/address/favourites';

  /// Delete favourite address by ID.
  static String get deleteFavourite => '$baseUrl/address/<id>';

  /// Update favourite address by ID.
  static String get updateFavourite => '$baseUrl/favourites/<id>';

  // ---------------------------------------------------------------------------
  // Home
  // ---------------------------------------------------------------------------

  /// Get home screen data.
  static String get getHomeData => '$baseUrl/home';

  // ---------------------------------------------------------------------------
  // Vehicles & Fare
  // ---------------------------------------------------------------------------

  /// Get vehicle subcategories with fare (for explore section).
  static String get getVehicleSubcategoriesWithFare =>
      '$baseUrl/getVehicleWithFare?origin=<origin>&destination=<destination>&vehicleType=<vehicleType>&cityId=<cityId>';

  /// Get all vehicles with fare.
  static String get getAllVehicleWithFare =>
      '$baseUrl/getAllVehicleWithFare?origin=<origin>&destination=<destination>&cityId=<cityId>';

  // ---------------------------------------------------------------------------
  // Orders
  // ---------------------------------------------------------------------------

  /// Create order (book ride / rental order).
  static String get createOrder => '$baseUrl/order/create';

  /// Get current/active order (for reconnection).
  static String get getCurrentOrder => '$baseUrl/order/current';

  /// Get order details by ID. for fare
  static String getOrderById(String orderId) => '$baseUrl/order/$orderId';

  /// Cancel order by ID.
  static String get cancelOrder => '$baseUrl/order/cancel/<orderId>';

  /// Get scheduled orders.
  static String get getScheduledOrders => '$baseUrl/order/scheduled';

  /// Get ride history.
  static String get rideHistory => '$baseUrl/order/history';

  /// Generate share token/URL for live location.
  static String shareOrder(String orderId) => '$baseUrl/order/share/$orderId';

  // ---------------------------------------------------------------------------
  // Ride Payments
  // ---------------------------------------------------------------------------

  /// Create Razorpay order for ride payment.
  static String get createRidePaymentOrder => '$baseUrl/payments/ride';

  /// Verify Razorpay payment for ride.
  static String get verifyRidePayment => '$baseUrl/payments/ride/verify';

  /// Pay ride with wallet.
  static String get payRideWithWallet => '$baseUrl/payments/ride/wallet';

  // ---------------------------------------------------------------------------
  // Rating
  // ---------------------------------------------------------------------------

  /// Add rating for a ride.
  static String get addRating => '$baseUrl/rating/add';

  // ---------------------------------------------------------------------------
  // Chat
  // ---------------------------------------------------------------------------

  /// Get chat by ride ID.
  static String get getChatByRideId => '$baseUrl/chat/ride'; // + /:rideId

  /// Create a new chat.
  static String get createChat => '$baseUrl/chat/create';

  /// Get chat history.
  static String get getChatHistory => '$baseUrl/chat'; // + /:chatId/messages

  // ---------------------------------------------------------------------------
  // Safety Contacts
  // ---------------------------------------------------------------------------

  /// Get or add safety contacts.
  static String get safetyContacts => '$baseUrl/safetyContacts';

  /// Update or delete safety contact by ID.
  static String get safetyContactById => '$baseUrl/safetyContacts/<contactId>';

  // ---------------------------------------------------------------------------
  // Rental
  // ---------------------------------------------------------------------------

  /// Get rental minimum price.
  static String get getRentalMinPrice => '$baseUrl/rentalPackages/minPrice';

  /// Get rental packages with calculations by hours and city.
  static String get rentalPackagesWithHours =>
      '$baseUrl/rentalPackages/calculations?hours=<hours>&cityId=<cityId>';

  // ---------------------------------------------------------------------------
  // FAQ / Help
  // ---------------------------------------------------------------------------

  /// Get all FAQ categories.
  static String get faqCategories => '$baseUrl/getAllCategories';

  /// Get FAQs by category ID.
  static String get faqByCategory => '$baseUrl/getByCategory'; // + /:categoryId

  // ---------------------------------------------------------------------------
  // City & Company
  // ---------------------------------------------------------------------------

  /// Get city by coordinates.
  static String get getCity => '$baseUrl/location/city';

  /// Get company info (terms, privacy policy, etc.).
  static String get getCompany => '$baseUrl/company/getCompany';

  // ---------------------------------------------------------------------------
  // Pending Dues
  // ---------------------------------------------------------------------------

  /// Get pending dues for a user.
  static String get getPendingDues => '$baseUrl/user/pendingDues';
}
