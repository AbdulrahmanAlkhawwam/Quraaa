import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/data_sources/auth_local_data_source.dart';
import '../../features/auth/data/data_sources/user_local_data_source.dart';
import '../../features/auth/data/data_sources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_journey_repository_impl.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/repositories/auth_session_repository_impl.dart';
import '../../features/auth/data/services/auth_session_service.dart';
import '../../features/auth/domain/repositories/auth_journey_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/repositories/auth_session_repository.dart';
import '../../features/auth/domain/use_cases/refresh_session_use_case.dart';
import '../../features/onboarding/data/data_sources/onboarding_local_data_source.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/domain/use_cases/complete_onboarding_use_case.dart';
import '../../features/onboarding/domain/use_cases/load_onboarding_state_use_case.dart';
import '../../features/onboarding/domain/use_cases/save_birth_date_use_case.dart';
import '../../features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import '../../features/onboarding/domain/use_cases/load_categories_use_case.dart';
import '../../features/onboarding/domain/use_cases/save_category_id_use_case.dart';
import '../../features/onboarding/domain/use_cases/save_gender_use_case.dart';
import '../../features/auth/domain/use_cases/register_use_case.dart';
import '../../features/auth/domain/use_cases/login_use_case.dart';
import '../../features/auth/domain/use_cases/verify_otp_use_case.dart';
import '../../features/auth/domain/use_cases/forgot_password_use_case.dart';
import '../../features/auth/domain/use_cases/reset_password_use_case.dart';
import '../../features/auth/domain/use_cases/send_otp_use_case.dart';
import '../../features/auth/domain/use_cases/change_password_use_case.dart';
import '../../features/auth/domain/use_cases/logout_use_case.dart';
import '../../features/auth/presentation/logic/auth_bloc.dart';
import '../../features/auth/presentation/logic/auth_journey_cubit.dart';
import '../../features/auth/presentation/logic/auth_permission_cubit.dart';
import '../../features/auth/presentation/logic/auth_recovery_cubit.dart';
import '../../features/auth/presentation/logic/change_password_cubit.dart';
import '../../features/auth/presentation/logic/auth_registration_cubit.dart';
import '../../features/onboarding/presentation/logic/onboarding_bloc.dart';
import '../error_monitoring/app_bloc_observer.dart';
import '../error_monitoring/crashlytics_service.dart';
import '../error_monitoring/device_info_provider.dart';
import '../error_monitoring/dio_logging_interceptor.dart';
import '../error_monitoring/navigation_tracker.dart';
import '../error_monitoring/error_report_cache.dart';
import '../error_monitoring/telegram_notification_service.dart';
import '../error_monitoring/user_context_provider.dart';
import '../theme/app_theme_cubit.dart';
import '../../features/account/account.dart';
import '../../features/profile/data/data_sources/profile_local_data_source.dart';
import '../../features/profile/data/data_sources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/data/services/profile_bootstrap_service.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/use_cases/delete_profile_location_use_case.dart';
import '../../features/profile/domain/use_cases/get_cached_profile_use_case.dart';
import '../../features/profile/domain/use_cases/get_my_profile_use_case.dart';
import '../../features/profile/domain/use_cases/get_profile_locations_use_case.dart';
import '../../features/profile/domain/use_cases/save_profile_location_use_case.dart';
import '../../features/profile/domain/use_cases/set_default_profile_location_use_case.dart';
import '../../features/profile/domain/use_cases/update_my_profile_use_case.dart';
import '../../features/profile/presentation/logic/profile_bloc.dart';
import '../../features/profile/presentation/logic/edit_profile_bloc.dart';
import '../../features/profile/presentation/logic/profile_edit_cubit.dart';
import '../../features/profile/presentation/logic/profile_location_cubit.dart';
import '../../features/profile/domain/entities/profile.dart';
import '../../features/home/home.dart';
import '../../features/book_engagement/book_engagement.dart';
import '../../features/purchases/purchases.dart';
import '../../features/libraries/data/data_sources/library_tabs_remote_data_source.dart';
import '../../features/libraries/presentation/logic/library_tabs_cubit.dart';
import '../../features/libraries/data/data_sources/authors_remote_data_source.dart';
import '../../features/libraries/data/repositories/authors_repository_impl.dart';
import '../../features/libraries/domain/repositories/authors_repository.dart';
import '../../features/libraries/presentation/logic/author_details_cubit.dart';
import '../../features/libraries/data/data_sources/libraries_remote_data_source.dart';
import '../../features/libraries/data/repositories/libraries_repository_impl.dart';
import '../../features/libraries/domain/repositories/libraries_repository.dart';
import '../../features/libraries/domain/use_cases/get_libraries_use_case.dart';
import '../../features/libraries/presentation/logic/libraries_cubit.dart';
import '../../features/libraries/data/data_sources/library_details_remote_data_source.dart';
import '../../features/libraries/data/repositories/library_details_repository_impl.dart';
import '../../features/libraries/domain/repositories/library_details_repository.dart';
import '../../features/libraries/domain/use_cases/get_library_books_use_case.dart';
import '../../features/libraries/domain/use_cases/get_listing_details_use_case.dart';
import '../../features/libraries/presentation/logic/book_details_cubit.dart';
import '../../features/libraries/presentation/logic/library_details_cubit.dart';
import '../../features/sell_book/data/data_sources/sell_book_remote_data_source.dart';
import '../../features/sell_book/data/repositories/sell_book_repository_impl.dart';
import '../../features/sell_book/domain/repositories/sell_book_repository.dart';
import '../../features/sell_book/domain/use_cases/get_my_listings_use_case.dart';
import '../../features/sell_book/domain/use_cases/submit_sell_book_use_case.dart';
import '../config/app_config.dart';
import '../network/auth_interceptor.dart';
import '../network/connectivity_interceptor.dart';
import '../network/language_interceptor.dart';
import '../network/http_helper.dart';
import '../network/session_expiry_controller.dart';
import '../services/app_diagnostics_service.dart';
import '../connectivity/connectivity_service.dart';
import '../connectivity/connectivity_service_impl.dart';
import '../services/firebase_notification_service.dart';
import '../services/storage_service_impl.dart';

import '../services/services.dart';
import '../../features/local_explorer/data/data_sources/local/local_explorer_platform_data_source.dart';
import '../../features/local_explorer/data/data_sources/local/local_file_system_data_source.dart';
import '../../features/local_explorer/data/data_sources/local/local_file_system_data_source_factory.dart';
import '../../features/local_explorer/data/repositories/explorer_history_repository_impl.dart';
import '../../features/local_explorer/data/repositories/local_file_repository_impl.dart';
import '../../features/local_explorer/domain/repositories/explorer_history_repository.dart';
import '../../features/local_explorer/domain/repositories/local_file_repository.dart';
import '../../features/local_explorer/domain/use_cases/get_local_directory_parent_use_case.dart';
import '../../features/local_explorer/domain/use_cases/load_local_directory_use_case.dart';
import '../../features/local_explorer/domain/use_cases/record_opened_file_use_case.dart';
import '../../features/local_explorer/domain/use_cases/request_local_storage_access_use_case.dart';
import '../../features/local_explorer/presentation/logic/local_explorer_bloc.dart';
import '../../features/local_explorer/presentation/logic/explorer_history_cubit.dart';
import '../../features/pdf_reader/data/data_sources/local/pdf_render_data_source.dart';
import '../../features/pdf_reader/data/data_sources/local/pdf_note_data_source.dart';
import '../../features/pdf_reader/data/data_sources/local/pdf_reader_local_state_data_source.dart';
import '../../features/pdf_reader/data/repositories/pdf_reader_repository_impl.dart';
import '../../features/pdf_reader/domain/repositories/pdf_reader_repository.dart';
import '../../features/pdf_reader/domain/use_cases/delete_pdf_text_note_use_case.dart';
import '../../features/pdf_reader/domain/use_cases/get_pdf_page_count_use_case.dart';
import '../../features/pdf_reader/domain/use_cases/get_pdf_text_layer_use_case.dart';
import '../../features/pdf_reader/domain/use_cases/load_pdf_text_notes_use_case.dart';
import '../../features/pdf_reader/domain/use_cases/render_pdf_page_use_case.dart';
import '../../features/pdf_reader/domain/use_cases/save_pdf_text_note_use_case.dart';
import '../../features/pdf_reader/domain/use_cases/share_pdf_text_use_case.dart';
import '../../features/pdf_reader/presentation/logic/pdf_reader_bloc.dart';
import '../../features/cart/data/data_sources/cart_remote_data_source.dart';
import '../../features/cart/data/repositories/cart_repository_impl.dart';
import '../../features/cart/domain/repositories/cart_repository.dart';
import '../../features/cart/domain/use_cases/add_cart_item_use_case.dart';
import '../../features/cart/domain/use_cases/clear_cart_use_case.dart';
import '../../features/cart/domain/use_cases/get_cart_use_case.dart';
import '../../features/cart/domain/use_cases/remove_cart_item_use_case.dart';
import '../../features/cart/domain/use_cases/update_cart_item_quantity_use_case.dart';
import '../../features/cart/presentation/logic/cart_bloc.dart';
import '../../features/favorites/favorites.dart';
import '../../features/orders/orders.dart';
import '../../features/book_assistant/data/data_sources/book_assistant_remote_data_source.dart';
import '../../features/book_assistant/data/repositories/book_assistant_repository_impl.dart';
import '../../features/book_assistant/domain/repositories/book_assistant_repository.dart';
import '../../features/book_assistant/domain/use_cases/ask_book_assistant_use_case.dart';
import '../../features/book_assistant/domain/use_cases/get_assistant_books_use_case.dart';
import '../../features/book_assistant/domain/use_cases/summarize_purchase_use_case.dart';
import '../../features/book_assistant/presentation/logic/book_assistant_bloc.dart';
import '../../features/settings/data/data_sources/library_registration_remote_data_source.dart';
import '../../features/settings/data/repositories/library_registration_repository_impl.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/library_registration_repository.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/use_cases/get_activity_sections_use_case.dart';
import '../../features/settings/domain/use_cases/get_appearance_options_use_case.dart';
import '../../features/settings/domain/use_cases/get_badges_sections_use_case.dart';
import '../../features/settings/domain/use_cases/get_language_options_use_case.dart';
import '../../features/settings/domain/use_cases/get_library_sections_use_case.dart';
import '../../features/settings/domain/use_cases/get_notification_settings_use_case.dart';
import '../../features/settings/domain/use_cases/get_profile_sections_use_case.dart';
import '../../features/settings/domain/use_cases/get_settings_sections_use_case.dart';
import '../../features/settings/domain/use_cases/get_settings_tabs_use_case.dart';
import '../../features/settings/domain/use_cases/request_library_registration_use_case.dart';
import '../../features/settings/domain/use_cases/get_library_profile_use_case.dart';
import '../../features/settings/domain/use_cases/update_appearance_option_use_case.dart';
import '../../features/settings/domain/use_cases/update_language_option_use_case.dart';
import '../../features/settings/domain/use_cases/update_notification_setting_use_case.dart';
import '../../features/settings/presentation/logic/settings_bloc.dart';
import '../../features/settings/presentation/logic/library_registration_cubit.dart';
import '../../features/books/books.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final SharedPreferences sharedPreferences =
      await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  registerCoreDependencies();
  registerFeatureDependencies();
}

void registerCoreDependencies() {
  sl.registerLazySingleton<StorageService>(
    () => StorageServiceImpl(sl<SharedPreferences>()),
  );

  // Auth token storage must be available to the network layer so the auth
  // interceptor can attach tokens to outgoing requests.
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl<StorageService>()),
  );
  sl.registerLazySingleton<AuthJourneyRepository>(
    () => AuthJourneyRepositoryImpl(sl<AuthLocalDataSource>()),
  );
  sl.registerLazySingleton<AuthSessionRepository>(
    () => AuthSessionRepositoryImpl(
      sl<AuthLocalDataSource>(),
      sl<AuthSessionService>(),
    ),
  );

  sl.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSourceImpl(sl<StorageService>()),
  );

  sl.registerLazySingleton<AuthSessionService>(
    () => AuthSessionService(
      authLocalDataSource: sl<AuthLocalDataSource>(),
      userLocalDataSource: sl<UserLocalDataSource>(),
      userContextProvider: sl<UserContextProvider>(),
      afterAuthentication: () async {
        // Register for push now: at app start the user was still a guest,
        // so the startup registration was rejected.
        unawaited(_registerPushDevice());
        await sl<ProfileBootstrapService>().refreshAfterLogin();
      },
      afterSessionExpired: () =>
          sl<ProfileLocalDataSource>().clearCachedProfile(),
    ),
  );

  sl.registerLazySingleton<UserDataLocalDataSource>(
    () => UserDataLocalDataSource(sl<StorageService>()),
  );

  sl.registerLazySingleton<DeviceInfoProvider>(() => DeviceInfoProvider());
  sl.registerLazySingleton<NavigationTracker>(() => NavigationTracker());
  sl.registerLazySingleton<UserContextProvider>(
    () => UserContextProvider(sl<StorageService>()),
  );
  sl.registerLazySingleton<CrashlyticsService>(() => CrashlyticsService());
  sl.registerLazySingleton<ErrorReportCache>(
    () => ErrorReportCache(sl<StorageService>()),
  );

  sl.registerLazySingleton<ConnectivityService>(
    () => ConnectivityServiceImpl(),
  );

  sl.registerLazySingleton<TelegramNotificationService>(
    () => TelegramNotificationService(
      sl<ErrorReportCache>(),
      sl<ConnectivityService>(),
      // Telegram credentials must not be bundled in the app. Provide them via
      // --dart-define only if client-side Telegram reporting is required,
      // otherwise leave them null to keep the service disabled.
      botToken: const String.fromEnvironment('TELEGRAM_BOT_TOKEN'),
      chatId: const String.fromEnvironment('TELEGRAM_CHAT_ID'),
    ),
  );
  sl.registerLazySingleton<AppLogger>(
    () => AppLoggerImpl(
      crashlyticsService: sl<CrashlyticsService>(),
      telegramNotificationService: sl<TelegramNotificationService>(),
      navigationTracker: sl<NavigationTracker>(),
      userContextProvider: sl<UserContextProvider>(),
      deviceInfoProvider: sl<DeviceInfoProvider>(),
    ),
  );
  sl.registerLazySingleton<AppBlocObserver>(
    () => AppBlocObserver(sl<AppLogger>()),
  );
  sl.registerLazySingleton<DioLoggingInterceptor>(
    () => DioLoggingInterceptor(sl<AppLogger>()),
  );
  sl.registerLazySingleton<SessionExpiryController>(
    SessionExpiryController.new,
  );
  sl.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(
      sl<AuthLocalDataSource>(),
      baseUrl: AppConfig.apiBaseUrl,
      // Reads the stored refresh token, rotates the session and returns the
      // new access token; null tells the interceptor to expire the session.
      onRefreshSession: () async {
        final result = await sl<AuthRepository>().refreshSession();
        return result.fold((_) => null, (String accessToken) => accessToken);
      },
      onRetryRequest: (RequestOptions options) =>
          sl<Dio>().fetch<dynamic>(options),
      onSessionExpired: () async {
        await sl<AuthSessionService>().expireAuthenticatedSession();
        sl<SessionExpiryController>().notifySessionExpired();
      },
    ),
  );
  sl.registerLazySingleton<ConnectivityInterceptor>(
    () => ConnectivityInterceptor(sl<ConnectivityService>()),
  );
  sl.registerLazySingleton<LanguageInterceptor>(
    () => LanguageInterceptor(sl<StorageService>()),
  );
  sl.registerLazySingleton<Dio>(
    () => HttpHelper.buildDio(<Interceptor>[
      sl<ConnectivityInterceptor>(),
      sl<LanguageInterceptor>(),
      sl<AuthInterceptor>(),
      sl<DioLoggingInterceptor>(),
    ]),
  );
  sl.registerLazySingleton<HttpHelper>(() => HttpHelper(sl<Dio>()));

  sl.registerLazySingleton<LocalNotificationService>(
    LocalNotificationService.new,
  );

  sl.registerLazySingleton<NotificationService>(
    () => FirebaseNotificationService(),
  );

  sl.registerLazySingleton<LocationPermissionService>(
    () => const GeolocatorLocationPermissionService(),
  );

  sl.registerLazySingleton<AppPermissionService>(
    () => AppPermissionServiceImpl(
      storageService: sl<StorageService>(),
      notificationService: sl<NotificationService>(),
      locationPermissionService: sl<LocationPermissionService>(),
      storagePermissionService: sl<StoragePermissionService>(),
    ),
  );

  sl.registerLazySingleton<FirebaseMessagingService>(
    () => FirebaseMessagingService(
      notificationService: sl<LocalNotificationService>(),
      httpHelper: sl<HttpHelper>(),
    ),
  );

  sl.registerLazySingleton<AppDiagnosticsService>(
    () => AppDiagnosticsService(sl<AppLogger>()),
  );

  sl.registerLazySingleton<AppThemeCubit>(
    () => AppThemeCubit(sl<StorageService>()),
  );
}

void registerFeatureDependencies() {
  if (!sl.isRegistered<LocalExplorerPlatformDataSource>()) {
    sl.registerLazySingleton<LocalExplorerPlatformDataSource>(
      LocalExplorerPlatformDataSource.new,
    );
  }

  if (!sl.isRegistered<StoragePermissionService>()) {
    sl.registerLazySingleton<StoragePermissionService>(
      () => sl<LocalExplorerPlatformDataSource>(),
    );
  }

  if (!sl.isRegistered<LocalFileSystemDataSource>()) {
    sl.registerLazySingleton<LocalFileSystemDataSource>(
      () => createLocalFileSystemDataSource(sl()),
    );
  }

  if (!sl.isRegistered<PdfRenderDataSource>()) {
    sl.registerLazySingleton<PdfRenderDataSource>(
      MethodChannelPdfRenderDataSource.new,
    );
  }

  if (!sl.isRegistered<PdfReaderLocalStateDataSource>()) {
    sl.registerLazySingleton<PdfReaderLocalStateDataSource>(
      () => StoredPdfReaderLocalStateDataSource(sl<StorageService>()),
    );
  }
  if (!sl.isRegistered<PdfNoteDataSource>()) {
    sl.registerLazySingleton<PdfNoteDataSource>(InMemoryPdfNoteDataSource.new);
  }

  sl.registerLazySingleton<OnboardingLocalDataSource>(
    () => OnboardingLocalDataSourceImpl(sl<StorageService>()),
  );

  sl.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(
      sl<OnboardingLocalDataSource>(),
      sl<OnboardingRemoteDataSource>(),
    ),
  );

  sl.registerLazySingleton<OnboardingRemoteDataSource>(
    () => OnboardingRemoteDataSourceImpl(sl<HttpHelper>()),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<HttpHelper>()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      sl<AuthRemoteDataSource>(),
      sl<AuthLocalDataSource>(),
      sl<AuthSessionService>(),
    ),
  );

  sl.registerFactory<LogoutUseCase>(() => LogoutUseCase(sl<AuthRepository>()));
  sl.registerFactory<RefreshSessionUseCase>(
    () => RefreshSessionUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<LoadOnboardingStateUseCase>(
    () => LoadOnboardingStateUseCase(sl<OnboardingRepository>()),
  );
  sl.registerFactory<SaveBirthDateUseCase>(
    () => SaveBirthDateUseCase(sl<OnboardingRepository>()),
  );
  sl.registerFactory<SaveGenderUseCase>(
    () => SaveGenderUseCase(sl<OnboardingRepository>()),
  );
  sl.registerFactory<SaveCategoryIdUseCase>(
    () => SaveCategoryIdUseCase(sl<OnboardingRepository>()),
  );
  sl.registerFactory<LoadCategoriesUseCase>(
    () => LoadCategoriesUseCase(sl<OnboardingRepository>()),
  );
  sl.registerFactory<CompleteOnboardingUseCase>(
    () => CompleteOnboardingUseCase(sl<OnboardingRepository>()),
  );
  sl.registerFactory<OnboardingBloc>(
    () => OnboardingBloc(
      loadOnboardingStateUseCase: sl<LoadOnboardingStateUseCase>(),
      saveBirthDateUseCase: sl<SaveBirthDateUseCase>(),
      saveGenderUseCase: sl<SaveGenderUseCase>(),
      saveCategoryIdUseCase: sl<SaveCategoryIdUseCase>(),
      loadCategoriesUseCase: sl<LoadCategoriesUseCase>(),
      completeOnboardingUseCase: sl<CompleteOnboardingUseCase>(),
    ),
  );

  sl.registerFactory<RegisterUseCase>(
    () => RegisterUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<LoginUseCase>(() => LoginUseCase(sl<AuthRepository>()));

  sl.registerFactory<VerifyOtpUseCase>(
    () => VerifyOtpUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<SendOtpUseCase>(
    () => SendOtpUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<ForgotPasswordUseCase>(
    () => ForgotPasswordUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<ResetPasswordUseCase>(
    () => ResetPasswordUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<ChangePasswordUseCase>(
    () => ChangePasswordUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: sl<LoginUseCase>(),
      registerUseCase: sl<RegisterUseCase>(),
      authJourney: sl<AuthJourneyRepository>(),
      userContext: sl<UserContextProvider>(),
    ),
  );

  sl.registerFactory<AuthPermissionCubit>(
    () => AuthPermissionCubit(
      authJourney: sl<AuthJourneyRepository>(),
      notificationService: sl<NotificationService>(),
      locationPermissionService: sl<LocationPermissionService>(),
    ),
  );

  sl.registerFactory<AuthJourneyCubit>(
    () => AuthJourneyCubit(authJourney: sl<AuthJourneyRepository>()),
  );

  sl.registerFactory<AuthRegistrationCubit>(
    () => AuthRegistrationCubit(
      loadOnboardingStateUseCase: sl<LoadOnboardingStateUseCase>(),
      loadCategoriesUseCase: sl<LoadCategoriesUseCase>(),
    ),
  );

  sl.registerFactory<ChangePasswordCubit>(
    () => ChangePasswordCubit(sl<ChangePasswordUseCase>()),
  );

  sl.registerFactory<AuthRecoveryCubit>(
    () => AuthRecoveryCubit(
      forgotPasswordUseCase: sl<ForgotPasswordUseCase>(),
      resetPasswordUseCase: sl<ResetPasswordUseCase>(),
      verifyOtpUseCase: sl<VerifyOtpUseCase>(),
      sendOtpUseCase: sl<SendOtpUseCase>(),
      authJourney: sl<AuthJourneyRepository>(),
    ),
  );

  // Profile binding feature
  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(sl<StorageService>()),
  );

  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(sl<HttpHelper>()),
  );

  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      sl<ProfileRemoteDataSource>(),
      sl<ProfileLocalDataSource>(),
    ),
  );

  sl.registerLazySingleton<ProfileBootstrapService>(
    () => ProfileBootstrapService(
      sl<ProfileRepository>(),
      sl<UserContextProvider>(),
    ),
  );
  sl.registerFactory<GetMyProfileUseCase>(
    () => GetMyProfileUseCase(sl<ProfileRepository>()),
  );
  sl.registerFactory<GetCachedProfileUseCase>(
    () => GetCachedProfileUseCase(sl<ProfileRepository>()),
  );
  sl.registerFactory<UpdateMyProfileUseCase>(
    () => UpdateMyProfileUseCase(sl<ProfileRepository>()),
  );
  sl.registerFactory<GetProfileLocationsUseCase>(
    () => GetProfileLocationsUseCase(sl<ProfileRepository>()),
  );
  sl.registerFactory<SaveProfileLocationUseCase>(
    () => SaveProfileLocationUseCase(sl<ProfileRepository>()),
  );
  sl.registerFactory<DeleteProfileLocationUseCase>(
    () => DeleteProfileLocationUseCase(sl<ProfileRepository>()),
  );
  sl.registerFactory<SetDefaultProfileLocationUseCase>(
    () => SetDefaultProfileLocationUseCase(sl<ProfileRepository>()),
  );

  sl.registerFactory<ProfileBloc>(
    () => ProfileBloc(
      getMyProfile: sl<GetMyProfileUseCase>(),
      getCachedProfile: sl<GetCachedProfileUseCase>(),
      refreshSession: sl<RefreshSessionUseCase>(),
      authSession: sl<AuthSessionRepository>(),
      connectivityService: sl<ConnectivityService>(),
    ),
  );

  sl.registerFactory<EditProfileBloc>(EditProfileBloc.new);
  sl.registerFactoryParam<ProfileEditCubit, Profile, void>(
    (Profile profile, _) => ProfileEditCubit(
      sl<UpdateMyProfileUseCase>(),
      sl<UserContextProvider>(),
      profile,
    ),
  );

  sl.registerFactory<ProfileLocationCubit>(
    () => ProfileLocationCubit(
      getLocations: sl<GetProfileLocationsUseCase>(),
      saveLocation: sl<SaveProfileLocationUseCase>(),
      deleteLocation: sl<DeleteProfileLocationUseCase>(),
      setDefaultLocation: sl<SetDefaultProfileLocationUseCase>(),
    ),
  );

  // Account feature
  sl.registerLazySingleton<AccountRepository>(
    () => AccountRepositoryImpl(
      sl<UserDataLocalDataSource>(),
      sl<AuthSessionRepository>(),
      sl<ProfileRepository>(),
    ),
  );

  sl.registerFactory<LoadAccountUserSnapshotUseCase>(
    () => LoadAccountUserSnapshotUseCase(sl<AccountRepository>()),
  );

  // Home feature
  sl.registerLazySingleton<BooksRemoteDataSource>(
    () => BooksRemoteDataSourceImpl(sl<HttpHelper>()),
  );
  sl.registerLazySingleton<BooksRepository>(
    () => BooksRepositoryImpl(sl<BooksRemoteDataSource>()),
  );
  sl.registerFactory<GetBooksUseCase>(
    () => GetBooksUseCase(sl<BooksRepository>()),
  );
  sl.registerFactory<BooksBloc>(
    () => BooksBloc(getBooks: sl<GetBooksUseCase>()),
  );

  sl.registerLazySingleton<HomeBooksRemoteDataSource>(
    () => HomeBooksRemoteDataSourceImpl(sl<HttpHelper>()),
  );
  sl.registerLazySingleton<HomeBooksRepository>(
    () => HomeBooksRepositoryImpl(sl<HomeBooksRemoteDataSource>()),
  );
  sl.registerFactory<GetRecommendedBooksUseCase>(
    () => GetRecommendedBooksUseCase(sl<HomeBooksRepository>()),
  );
  sl.registerFactory<GetMostPopularBooksUseCase>(
    () => GetMostPopularBooksUseCase(sl<HomeBooksRepository>()),
  );
  sl.registerFactory<HomeBloc>(
    () => HomeBloc(
      loadUserSnapshot: sl<LoadAccountUserSnapshotUseCase>(),
      getRecommendedBooks: sl<GetRecommendedBooksUseCase>(),
      getMostPopularBooks: sl<GetMostPopularBooksUseCase>(),
      notificationService: sl<NotificationService>(),
      appPermissionService: sl<AppPermissionService>(),
      authLocalDataSource: sl<AuthLocalDataSource>(),
    ),
  );

  // Libraries feature
  sl.registerLazySingleton<LibrariesRemoteDataSource>(
    () => LibrariesRemoteDataSourceImpl(sl<HttpHelper>()),
  );

  sl.registerLazySingleton<LibrariesRepository>(
    () => LibrariesRepositoryImpl(sl<LibrariesRemoteDataSource>()),
  );

  sl.registerFactory<GetLibrariesUseCase>(
    () => GetLibrariesUseCase(sl<LibrariesRepository>()),
  );

  sl.registerFactory<LibrariesCubit>(
    () => LibrariesCubit(
      getLibrariesUseCase: sl<GetLibrariesUseCase>(),
      loadUserSnapshotUseCase: sl<LoadAccountUserSnapshotUseCase>(),
    ),
  );

  sl.registerLazySingleton<AuthorsRemoteDataSource>(
    () => AuthorsRemoteDataSourceImpl(sl<HttpHelper>()),
  );
  sl.registerLazySingleton<AuthorsRepository>(
    () => AuthorsRepositoryImpl(sl<AuthorsRemoteDataSource>()),
  );
  sl.registerFactoryParam<AuthorDetailsCubit, String, void>(
    (String authorId, _) =>
        AuthorDetailsCubit(sl<AuthorsRepository>(), authorId),
  );
  // Library details feature
  sl.registerLazySingleton<LibraryDetailsRemoteDataSource>(
    () => LibraryDetailsRemoteDataSourceImpl(sl<HttpHelper>()),
  );

  sl.registerLazySingleton<LibraryDetailsRepository>(
    () => LibraryDetailsRepositoryImpl(sl<LibraryDetailsRemoteDataSource>()),
  );

  sl.registerFactory<GetLibraryBooksUseCase>(
    () => GetLibraryBooksUseCase(sl<LibraryDetailsRepository>()),
  );

  sl.registerFactoryParam<LibraryDetailsCubit, String, void>(
    (String libraryId, _) => LibraryDetailsCubit(
      libraryId: libraryId,
      getLibraryBooksUseCase: sl<GetLibraryBooksUseCase>(),
    ),
  );

  sl.registerLazySingleton<LibraryTabsRemoteDataSource>(
    () => LibraryTabsRemoteDataSource(sl<HttpHelper>()),
  );

  sl.registerFactoryParam<LibraryTabsCubit, String, void>(
    (String libraryId, _) => LibraryTabsCubit(
      libraryId: libraryId,
      dataSource: sl<LibraryTabsRemoteDataSource>(),
    ),
  );

  sl.registerFactory<GetListingDetailsUseCase>(
    () => GetListingDetailsUseCase(sl<LibraryDetailsRepository>()),
  );

  sl.registerFactory<BookDetailsCubit>(
    () => BookDetailsCubit(sl<GetListingDetailsUseCase>()),
  );

  if (!sl.isRegistered<PdfReaderRepository>()) {
    sl.registerLazySingleton<PdfReaderRepository>(
      () =>
          PdfReaderRepositoryImpl(renderDataSource: sl(), noteDataSource: sl()),
    );
  }

  if (!sl.isRegistered<GetPdfPageCountUseCase>()) {
    sl.registerLazySingleton<GetPdfPageCountUseCase>(
      () => GetPdfPageCountUseCase(sl()),
    );
  }

  if (!sl.isRegistered<RenderPdfPageUseCase>()) {
    sl.registerLazySingleton<RenderPdfPageUseCase>(
      () => RenderPdfPageUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetPdfTextLayerUseCase>()) {
    sl.registerLazySingleton<GetPdfTextLayerUseCase>(
      () => GetPdfTextLayerUseCase(sl()),
    );
  }

  if (!sl.isRegistered<SharePdfTextUseCase>()) {
    sl.registerLazySingleton<SharePdfTextUseCase>(
      () => SharePdfTextUseCase(sl()),
    );
  }

  if (!sl.isRegistered<LoadPdfTextNotesUseCase>()) {
    sl.registerLazySingleton<LoadPdfTextNotesUseCase>(
      () => LoadPdfTextNotesUseCase(sl()),
    );
  }

  if (!sl.isRegistered<SavePdfTextNoteUseCase>()) {
    sl.registerLazySingleton<SavePdfTextNoteUseCase>(
      () => SavePdfTextNoteUseCase(sl()),
    );
  }

  if (!sl.isRegistered<DeletePdfTextNoteUseCase>()) {
    sl.registerLazySingleton<DeletePdfTextNoteUseCase>(
      () => DeletePdfTextNoteUseCase(sl()),
    );
  }

  if (!sl.isRegistered<LocalFileRepository>()) {
    sl.registerLazySingleton<LocalFileRepository>(
      () => LocalFileRepositoryImpl(
        platformDataSource: sl(),
        fileSystemDataSource: sl(),
      ),
    );
  }

  if (!sl.isRegistered<ExplorerHistoryRepository>()) {
    sl.registerLazySingleton<ExplorerHistoryRepository>(
      () => ExplorerHistoryRepositoryImpl(
        storageService: sl<StorageService>(),
        fileSystemDataSource: sl<LocalFileSystemDataSource>(),
      ),
    );
    sl.registerLazySingleton<RecordOpenedFileUseCase>(
      () => RecordOpenedFileUseCase(sl<ExplorerHistoryRepository>()),
    );
  }

  if (!sl.isRegistered<LoadLocalDirectoryUseCase>()) {
    sl.registerLazySingleton<LoadLocalDirectoryUseCase>(
      () => LoadLocalDirectoryUseCase(sl()),
    );
  }

  if (!sl.isRegistered<LocalExplorerBloc>()) {
    sl.registerFactory<LocalExplorerBloc>(
      () => LocalExplorerBloc(
        loadDirectory: sl(),
        getParentDirectory: GetLocalDirectoryParentUseCase(
          sl<LocalFileRepository>(),
        ),
        requestStorageAccess: RequestLocalStorageAccessUseCase(
          sl<LocalFileRepository>(),
        ),
      ),
    );
  }

  if (!sl.isRegistered<ExplorerHistoryCubit>()) {
    sl.registerFactory<ExplorerHistoryCubit>(() => ExplorerHistoryCubit(sl()));
  }

  if (!sl.isRegistered<PdfReaderBloc>()) {
    sl.registerFactory<PdfReaderBloc>(
      () => PdfReaderBloc(
        getPageCount: sl(),
        loadNotes: sl(),
        saveNote: sl(),
        deleteNote: sl(),
      ),
    );
  }

  if (!sl.isRegistered<SellBookRemoteDataSource>()) {
    sl.registerLazySingleton<SellBookRemoteDataSource>(
      () => SellBookRemoteDataSourceImpl(sl<HttpHelper>()),
    );
  }

  if (!sl.isRegistered<SellBookRepository>()) {
    sl.registerLazySingleton<SellBookRepository>(
      () => SellBookRepositoryImpl(sl<SellBookRemoteDataSource>()),
    );
  }

  if (!sl.isRegistered<SubmitSellBookUseCase>()) {
    sl.registerLazySingleton<SubmitSellBookUseCase>(
      () => SubmitSellBookUseCase(sl<SellBookRepository>()),
    );
    sl.registerLazySingleton<GetMyListingsUseCase>(
      () => GetMyListingsUseCase(sl<SellBookRepository>()),
    );
  }
  if (!sl.isRegistered<CartRemoteDataSource>()) {
    sl.registerLazySingleton<CartRemoteDataSource>(
      () => CartRemoteDataSourceImpl(sl<HttpHelper>()),
    );
  }

  if (!sl.isRegistered<CartRepository>()) {
    sl.registerLazySingleton<CartRepository>(
      () => CartRepositoryImpl(sl<CartRemoteDataSource>()),
    );
  }

  if (!sl.isRegistered<GetCartUseCase>()) {
    sl.registerLazySingleton<GetCartUseCase>(() => GetCartUseCase(sl()));
  }

  if (!sl.isRegistered<AddCartItemUseCase>()) {
    sl.registerLazySingleton<AddCartItemUseCase>(
      () => AddCartItemUseCase(sl()),
    );
  }

  if (!sl.isRegistered<ClearCartUseCase>()) {
    sl.registerLazySingleton<ClearCartUseCase>(() => ClearCartUseCase(sl()));
  }

  if (!sl.isRegistered<UpdateCartItemQuantityUseCase>()) {
    sl.registerLazySingleton<UpdateCartItemQuantityUseCase>(
      () => UpdateCartItemQuantityUseCase(sl()),
    );
  }

  if (!sl.isRegistered<RemoveCartItemUseCase>()) {
    sl.registerLazySingleton<RemoveCartItemUseCase>(
      () => RemoveCartItemUseCase(sl()),
    );
  }

  if (!sl.isRegistered<CartBloc>()) {
    sl.registerFactory<CartBloc>(
      () => CartBloc(
        getCart: sl(),
        updateQuantity: sl(),
        removeItem: sl(),
        clearCart: sl(),
      ),
    );
  }
  if (!sl.isRegistered<OrdersRemoteDataSource>()) {
    sl.registerLazySingleton<OrdersRemoteDataSource>(
      () => OrdersRemoteDataSourceImpl(sl<HttpHelper>()),
    );
    sl.registerLazySingleton<OrdersRepository>(
      () => OrdersRepositoryImpl(sl<OrdersRemoteDataSource>()),
    );
    sl.registerLazySingleton<CreateOrderUseCase>(
      () => CreateOrderUseCase(sl<OrdersRepository>()),
    );
    sl.registerLazySingleton<GetOrderCheckoutContextUseCase>(
      () => GetOrderCheckoutContextUseCase(sl<OrdersRepository>()),
    );
    sl.registerLazySingleton<GetOrderUseCase>(
      () => GetOrderUseCase(sl<OrdersRepository>()),
    );
    sl.registerLazySingleton<ConfirmCheckoutUseCase>(
      () => ConfirmCheckoutUseCase(sl<OrdersRepository>()),
    );
    sl.registerLazySingleton<ResumePendingOrderCheckoutUseCase>(
      () => ResumePendingOrderCheckoutUseCase(sl<OrdersRepository>()),
    );
  }

  if (!sl.isRegistered<CheckoutCubit>()) {
    sl.registerFactory<CheckoutCubit>(
      () => CheckoutCubit(
        createOrder: sl<CreateOrderUseCase>(),
        getCheckoutContext: sl<GetOrderCheckoutContextUseCase>(),
        confirmCheckout: sl<ConfirmCheckoutUseCase>(),
        resumePendingOrderCheckout: sl<ResumePendingOrderCheckoutUseCase>(),
        profileRepository: sl<ProfileRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<PurchasesRemoteDataSource>()) {
    sl.registerLazySingleton<FlutterSecureStorage>(FlutterSecureStorage.new);
    sl.registerLazySingleton<PurchaseCacheKeyStore>(
      () => FlutterSecurePurchaseCacheKeyStore(sl<FlutterSecureStorage>()),
    );
    sl.registerLazySingleton<SecurePurchaseBookDataSource>(
      () => SecurePurchaseBookDataSourceImpl(
        http: sl<HttpHelper>(),
        storage: sl<StorageService>(),
        connectivity: sl<ConnectivityService>(),
        keyStore: sl<PurchaseCacheKeyStore>(),
      ),
    );
    sl.registerLazySingleton<PurchasesRemoteDataSource>(
      () => PurchasesRemoteDataSourceImpl(sl<HttpHelper>()),
    );
    sl.registerLazySingleton<PurchasesLocalDataSource>(
      () => PurchasesLocalDataSourceImpl(
        sl<StorageService>(),
        () => sl<UserContextProvider>().snapshot.userId ?? '',
      ),
    );
    sl.registerLazySingleton<PurchasesRepository>(
      () => PurchasesRepositoryImpl(
        sl<PurchasesRemoteDataSource>(),
        sl<PurchasesLocalDataSource>(),
        sl<SecurePurchaseBookDataSource>(),
      ),
    );
    sl.registerLazySingleton<GetPurchasedBooksUseCase>(
      () => GetPurchasedBooksUseCase(sl<PurchasesRepository>()),
    );
    sl.registerLazySingleton<IsPurchaseAvailableOfflineUseCase>(
      () => IsPurchaseAvailableOfflineUseCase(sl<PurchasesRepository>()),
    );
    sl.registerLazySingleton<DownloadPurchaseForOfflineUseCase>(
      () => DownloadPurchaseForOfflineUseCase(sl<PurchasesRepository>()),
    );
    sl.registerLazySingleton<PreparePurchaseForReadingUseCase>(
      () => PreparePurchaseForReadingUseCase(sl<PurchasesRepository>()),
    );
    sl.registerFactory<PurchasesCubit>(
      () => PurchasesCubit(
        getPurchasedBooks: sl<GetPurchasedBooksUseCase>(),
        isAvailableOffline: sl<IsPurchaseAvailableOfflineUseCase>(),
        downloadForOffline: sl<DownloadPurchaseForOfflineUseCase>(),
      ),
    );
  }

  if (!sl.isRegistered<BookEngagementRemoteDataSource>()) {
    sl.registerLazySingleton<BookEngagementRemoteDataSource>(
      () => BookEngagementRemoteDataSourceImpl(sl<HttpHelper>()),
    );
    sl.registerLazySingleton<BookEngagementRepository>(
      () => BookEngagementRepositoryImpl(sl<BookEngagementRemoteDataSource>()),
    );
    sl.registerFactoryParam<BookEngagementCubit, String, void>((
      String bookId,
      _,
    ) {
      final BookEngagementRepository repository =
          sl<BookEngagementRepository>();
      return BookEngagementCubit(
        bookId: bookId,
        getComments: GetBookCommentsUseCase(repository),
        getRating: GetBookRatingUseCase(repository),
        getReportReasons: GetBookReportReasonsUseCase(repository),
        getMyReview: GetMyBookReviewUseCase(repository),
        addReview: AddBookReviewUseCase(repository),
        updateReview: UpdateBookReviewUseCase(repository),
        deleteReview: DeleteBookReviewUseCase(repository),
        reportBook: ReportBookUseCase(repository),
      );
    });
  }

  if (!sl.isRegistered<FavoriteBooksRemoteDataSource>()) {
    sl.registerLazySingleton<FavoriteBooksRemoteDataSource>(
      () => FavoriteBooksRemoteDataSourceImpl(sl<HttpHelper>()),
    );
  }

  if (!sl.isRegistered<FavoriteBooksRepository>()) {
    sl.registerLazySingleton<FavoriteBooksRepository>(
      () => FavoriteBooksRepositoryImpl(sl<FavoriteBooksRemoteDataSource>()),
    );
  }

  if (!sl.isRegistered<GetFavoriteBooksUseCase>()) {
    sl.registerLazySingleton<GetFavoriteBooksUseCase>(
      () => GetFavoriteBooksUseCase(sl()),
    );
    sl.registerLazySingleton<AddFavoriteBookUseCase>(
      () => AddFavoriteBookUseCase(sl()),
    );
    sl.registerLazySingleton<RemoveFavoriteBookUseCase>(
      () => RemoveFavoriteBookUseCase(sl()),
    );
    sl.registerLazySingleton<IsFavoriteBookUseCase>(
      () => IsFavoriteBookUseCase(sl()),
    );
  }

  if (!sl.isRegistered<FavoriteBooksCubit>()) {
    sl.registerFactory<FavoriteBooksCubit>(
      () => FavoriteBooksCubit(getFavorites: sl(), removeFavorite: sl()),
    );
    sl.registerFactory<FavoriteStatusCubit>(
      () => FavoriteStatusCubit(
        isFavoriteBook: sl(),
        addFavorite: sl(),
        removeFavorite: sl(),
      ),
    );
  }

  if (!sl.isRegistered<BookAssistantRemoteDataSource>()) {
    sl.registerLazySingleton<BookAssistantRemoteDataSource>(
      () => BookAssistantRemoteDataSourceImpl(sl<HttpHelper>()),
    );
  }

  if (!sl.isRegistered<BookAssistantRepository>()) {
    sl.registerLazySingleton<BookAssistantRepository>(
      () => BookAssistantRepositoryImpl(sl<BookAssistantRemoteDataSource>()),
    );
  }

  if (!sl.isRegistered<GetAssistantBooksUseCase>()) {
    sl.registerLazySingleton<GetAssistantBooksUseCase>(
      () => GetAssistantBooksUseCase(sl()),
    );
  }

  if (!sl.isRegistered<AskBookAssistantUseCase>()) {
    sl.registerLazySingleton<AskBookAssistantUseCase>(
      () => AskBookAssistantUseCase(sl()),
    );
  }

  if (!sl.isRegistered<SummarizePurchaseUseCase>()) {
    sl.registerLazySingleton<SummarizePurchaseUseCase>(
      () => SummarizePurchaseUseCase(sl()),
    );
  }

  if (!sl.isRegistered<BookAssistantBloc>()) {
    sl.registerFactory<BookAssistantBloc>(
      () => BookAssistantBloc(
        getBooks: sl(),
        askAssistant: sl(),
        summarizePurchase: sl(),
      ),
    );
  }

  if (!sl.isRegistered<LibraryRegistrationRemoteDataSource>()) {
    sl.registerLazySingleton<LibraryRegistrationRemoteDataSource>(
      () => LibraryRegistrationRemoteDataSourceImpl(sl<HttpHelper>()),
    );
  }

  if (!sl.isRegistered<LibraryRegistrationRepository>()) {
    sl.registerLazySingleton<LibraryRegistrationRepository>(
      () => LibraryRegistrationRepositoryImpl(
        sl<LibraryRegistrationRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<RequestLibraryRegistrationUseCase>()) {
    sl.registerLazySingleton<RequestLibraryRegistrationUseCase>(
      () => RequestLibraryRegistrationUseCase(
        sl<LibraryRegistrationRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<GetLibraryProfileUseCase>()) {
    sl.registerLazySingleton<GetLibraryProfileUseCase>(
      () => GetLibraryProfileUseCase(sl<LibraryRegistrationRepository>()),
    );
  }

  if (!sl.isRegistered<LibraryRegistrationCubit>()) {
    sl.registerFactory<LibraryRegistrationCubit>(
      () => LibraryRegistrationCubit(
        sl<RequestLibraryRegistrationUseCase>(),
        sl<GetLibraryProfileUseCase>(),
      ),
    );
  }

  if (!sl.isRegistered<SettingsRepository>()) {
    sl.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl<StorageService>()),
    );
  }

  if (!sl.isRegistered<GetSettingsTabsUseCase>()) {
    sl.registerLazySingleton<GetSettingsTabsUseCase>(
      () => GetSettingsTabsUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetProfileSectionsUseCase>()) {
    sl.registerLazySingleton<GetProfileSectionsUseCase>(
      () => GetProfileSectionsUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetSettingsSectionsUseCase>()) {
    sl.registerLazySingleton<GetSettingsSectionsUseCase>(
      () => GetSettingsSectionsUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetLibrarySectionsUseCase>()) {
    sl.registerLazySingleton<GetLibrarySectionsUseCase>(
      () => GetLibrarySectionsUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetBadgesSectionsUseCase>()) {
    sl.registerLazySingleton<GetBadgesSectionsUseCase>(
      () => GetBadgesSectionsUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetActivitySectionsUseCase>()) {
    sl.registerLazySingleton<GetActivitySectionsUseCase>(
      () => GetActivitySectionsUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetAppearanceOptionsUseCase>()) {
    sl.registerLazySingleton<GetAppearanceOptionsUseCase>(
      () => GetAppearanceOptionsUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetNotificationSettingsUseCase>()) {
    sl.registerLazySingleton<GetNotificationSettingsUseCase>(
      () => GetNotificationSettingsUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetLanguageOptionsUseCase>()) {
    sl.registerLazySingleton<GetLanguageOptionsUseCase>(
      () => GetLanguageOptionsUseCase(sl()),
    );
  }

  if (!sl.isRegistered<UpdateAppearanceOptionUseCase>()) {
    sl.registerLazySingleton<UpdateAppearanceOptionUseCase>(
      () => UpdateAppearanceOptionUseCase(sl()),
    );
  }

  if (!sl.isRegistered<UpdateNotificationSettingUseCase>()) {
    sl.registerLazySingleton<UpdateNotificationSettingUseCase>(
      () => UpdateNotificationSettingUseCase(sl()),
    );
  }

  if (!sl.isRegistered<UpdateLanguageOptionUseCase>()) {
    sl.registerLazySingleton<UpdateLanguageOptionUseCase>(
      () => UpdateLanguageOptionUseCase(sl()),
    );
  }

  if (!sl.isRegistered<SettingsBloc>()) {
    sl.registerFactory<SettingsBloc>(
      () => SettingsBloc(
        getTabs: sl(),
        getProfileSections: sl(),
        getSettingsSections: sl(),
        getLibrarySections: sl(),
        getBadgesSections: sl(),
        getActivitySections: sl(),
        getAppearanceOptions: sl(),
        getNotificationSettings: sl(),
        getLanguageOptions: sl(),
        updateAppearance: sl(),
        updateNotification: sl(),
        updateLanguage: sl(),
        logout: sl(),
        storageService: sl(),
        messagingService: sl<FirebaseMessagingService>(),
      ),
    );
  }
}

void registerTestDependencies() {
  // Register test doubles here when needed.
}

/// Registers this device for push without ever failing the caller (Firebase
/// may be unavailable, e.g. in builds without google-services.json).
Future<void> _registerPushDevice() async {
  try {
    await sl<FirebaseMessagingService>().registerDeviceToken();
  } catch (_) {}
}

/// Initializes notifications and FCM after Firebase has been set up.
Future<void> initializeNotificationDependencies() async {
  final notificationService = sl<NotificationService>();
  final messagingService = sl<FirebaseMessagingService>();

  // Notification permission is requested through the post-registration UI
  // (NotificationPermissionScreen) instead of at startup.
  await notificationService.initialize(shouldRequestPermission: false);
  await messagingService.subscribeToDefaultTopic();
  messagingService.listenToForegroundMessages();
  messagingService.listenToTokenRefresh();
  await messagingService.registerDeviceToken();
  await messagingService.logDeviceToken();
}
