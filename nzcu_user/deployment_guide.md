================================================================================
                        NZCU USER APP - DOCUMENTATION GUIDE
================================================================================

This document explains all packages, permissions, and deployment requirements
for the NZCU User ride-hailing application.

================================================================================
SECTION 1: PACKAGES USED
================================================================================

1. cupertino_icons
   Provides iOS-style icons for Cupertino widgets in the app.

2. flutter_animate
   Adds smooth and customizable animations to Flutter widgets.

3. google_fonts
   Loads Google Fonts (Poppins, Rubik) into the app for typography.

4. get
   State management, route navigation, and dependency injection solution.

5. google_nav_bar
   Bottom navigation bar with Google Material Design styling.

6. google_maps_flutter
   Integrates Google Maps to display locations and routes in the app.

7. carousel_slider
   Creates image carousels and sliders for promotional content.

8. intl
   Handles internationalization, date/time formatting, and localization.

9. image_picker
   Accesses device camera and gallery to select/upload images.

10. flutter_contacts
    Reads contacts from the device address book.

11. flutter_svg
    Renders SVG (Scalable Vector Graphics) images in the app.

12. dio
    HTTP client for making API requests to the backend server.

13. shared_preferences
    Stores small key-value data locally on the device.

14. url_launcher
    Opens URLs, emails, phone calls in external apps.

15. firebase_messaging
    Handles push notifications via Firebase Cloud Messaging (FCM).

16. firebase_core
    Initializes and configures Firebase for the application.

17. device_info_plus
    Retrieves device information and unique device tokens.

18. connectivity_plus
    Checks network connectivity status (WiFi, Mobile, etc.).

19. socket_io_client
    Enables real-time bidirectional communication with server.

20. razorpay_flutter
    Integrates Razorpay payment gateway for accepting payments.

21. pull_to_refresh_flutter3
    Implements pull-to-refresh functionality for lists.

22. geolocator
    Gets device GPS location coordinates.

23. geocoding
    Converts GPS coordinates to addresses and vice versa.

24. flutter_polyline_points
    Draws routes and polylines on Google Maps.

25. share_plus
    Shares content to other apps (text, links, files).

26. permission_handler
    Manages runtime permissions for camera, location, contacts, etc.

27. pinput
    Custom PIN and OTP input widget for verification screens.

28. flutter_rating_bar
    Displays star-based rating UI for driver/ride ratings.

29. flutter_local_notifications
    Shows local notifications within the app.

30. flutter_pdfview
    Displays PDF documents inside the application.

31. path_provider
    Accesses device file system paths for storing files.

32. pdf
    Creates PDF documents programmatically (receipts, invoices).

33. talker
    Logging and debugging tool for development.

34. talker_flutter
    Flutter-specific logging interface and UI.

35. talker_dio_logger
    Logs Dio HTTP requests and responses for debugging.

36. flutter_dotenv
    Loads environment variables from .env file.

37. flutter_html
    Renders HTML content (terms, privacy policy) in Flutter widgets.

================================================================================
SECTION 2: PERMISSIONS
================================================================================

ANDROID PERMISSIONS:

1. ACCESS_FINE_LOCATION
   Allows precise GPS location access for accurate ride tracking.

2. ACCESS_COARSE_LOCATION
   Allows approximate location based on network signals.

3. ACCESS_BACKGROUND_LOCATION
   Allows location access when app is running in background.

4. INTERNET
   Required for all network communication with the server.

5. READ_CONTACTS
   Allows reading device contacts to add emergency contacts.

6. POST_NOTIFICATIONS
   Required to show push notifications on Android 13+.

7. VIBRATE
   Enables device vibration for notification alerts.

8. RECEIVE_BOOT_COMPLETED
   Allows app to auto-start after device reboot.


================================================================================
                                END OF DOCUMENT
================================================================================
