abstract class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/';
  static const String profile = '/profile';
  static const String stores = '/stores';
  static const String libraries = '/libraries';
  static const String authors = '/authors';
  static const String libraryDetails = '/libraries/:libraryId';
  static const String authorDetails = '/authors/:authorId';
  static const String bookDetails = '/books/:bookId';

  static String authorDetailsPath(String authorId) {
    return '/authors/${Uri.encodeComponent(authorId)}';
  }

  static String bookDetailsPath(String bookId, [String fallbackId = 'book']) {
    final String id = bookId.trim().isNotEmpty ? bookId : fallbackId;
    return '/books/${Uri.encodeComponent(id)}';
  }

  static const String userBooks = '/user-books';
  static const String sellBook = '/sell-book';
  static const String audioBooks = '/audio-books';
  static const String cart = '/cart';
  static const String favorites = '/favorites';
  static const String bookAssistant = '/book-assistant';
  static const String aiTextTools = '/settings/ai-text-tools';
  static const String auth = '/auth';
  static const String login = '/login';
  static const String register = '/register';
  static const String onboarding = '/onboarding';
  static const String onboardingAge = '/onboarding/age';
  static const String onboardingInterests = '/onboarding/interests';
  static const String routeBridge = '/open';
  static const String checkoutSuccess = '/checkout/success';
  static const String checkoutCancel = '/checkout/cancel';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String myOrders = '/settings/my-orders';
  static const String mySells = '/settings/my-sells';
  static const String myListings = '/settings/my-listings';
  static const String purchasedBooks = '/settings/my-books';
  static const String settingsPersonalInformation =
      '/settings/personal-information';
  static const String settingsLocations = '/settings/locations';
  static const String settingsPersonalFiles = '/settings/personal-files';
  static const String settingsChangePassword = '/settings/change-password';
  static const String settingsBadges = '/settings/badges';
  static const String subscriptionAccountType = '/subscription/account-type';
  static const String notificationPermission = '/notification-permission';
  static const String locationPermission = '/location-permission';
  static const String otpVerification = '/otp-verification';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String explorer = '/explorer';
  static const String pdfReader = '/explorer/pdf';

  static const String pdfReaderName = 'pdf-reader';
  static const String settingsAccountType = '/settings/account-type';
}
