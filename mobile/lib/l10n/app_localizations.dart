import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('ta'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'CROPILOT'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCropDoctor.
  ///
  /// In en, this message translates to:
  /// **'Crop Doctor'**
  String get navCropDoctor;

  /// No description provided for @navFarmBrain.
  ///
  /// In en, this message translates to:
  /// **'FarmBrain'**
  String get navFarmBrain;

  /// No description provided for @navMyFarm.
  ///
  /// In en, this message translates to:
  /// **'My Farm'**
  String get navMyFarm;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @languagePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languagePickerTitle;

  /// No description provided for @languagePickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings\nஇதை பின்னர் அமைப்புகளில் மாற்றலாம்\nआप इसे बाद में सेटिंग्स में बदल सकते हैं'**
  String get languagePickerSubtitle;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get langTamil;

  /// No description provided for @langHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get langHindi;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsVoiceSection.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get settingsVoiceSection;

  /// No description provided for @settingsReadRepliesAloud.
  ///
  /// In en, this message translates to:
  /// **'Read replies aloud'**
  String get settingsReadRepliesAloud;

  /// No description provided for @settingsReadRepliesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically speak FarmBrain responses'**
  String get settingsReadRepliesSubtitle;

  /// No description provided for @settingsVoiceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Voice language'**
  String get settingsVoiceLanguage;

  /// No description provided for @settingsVoiceFollowApp.
  ///
  /// In en, this message translates to:
  /// **'Follows app language'**
  String get settingsVoiceFollowApp;

  /// No description provided for @settingsNotificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsSection;

  /// No description provided for @settingsWeatherAlerts.
  ///
  /// In en, this message translates to:
  /// **'Weather Alerts'**
  String get settingsWeatherAlerts;

  /// No description provided for @settingsWeatherAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View active storm, heat, and rain alerts'**
  String get settingsWeatherAlertsSubtitle;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsAppVersion;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy will open at cropilot.in/privacy'**
  String get settingsPrivacyPlaceholder;

  /// No description provided for @settingsExitDemo.
  ///
  /// In en, this message translates to:
  /// **'Exit Demo Mode'**
  String get settingsExitDemo;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// No description provided for @settingsSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get settingsSignedInAs;

  /// No description provided for @settingsDemoAccount.
  ///
  /// In en, this message translates to:
  /// **'Demo Farmer Account'**
  String get settingsDemoAccount;

  /// No description provided for @settingsLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogOut;

  /// No description provided for @settingsDebugSection.
  ///
  /// In en, this message translates to:
  /// **'Developer & Testing'**
  String get settingsDebugSection;

  /// No description provided for @settingsPseudoLanguage.
  ///
  /// In en, this message translates to:
  /// **'Pseudo-language (overflow test)'**
  String get settingsPseudoLanguage;

  /// No description provided for @settingsPseudoLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Wrap strings in [brackets] and lengthen by 40%'**
  String get settingsPseudoLanguageSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your farm, weather alerts, and AI agronomy'**
  String get loginSubtitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @loginTryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try Demo Mode'**
  String get loginTryDemo;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get loginNoAccount;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join CROPILOT to get personalized crop and irrigation insights'**
  String get signupSubtitle;

  /// No description provided for @signupButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signupButton;

  /// No description provided for @signupHasAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get signupHasAccount;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String homeGreetingMorning(String name);

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String homeGreetingAfternoon(String name);

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String homeGreetingEvening(String name);

  /// No description provided for @homeGreetingFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get homeGreetingFarmer;

  /// No description provided for @homeWeatherError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load weather.'**
  String get homeWeatherError;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeQuickActions;

  /// No description provided for @homeActionScanLeaf.
  ///
  /// In en, this message translates to:
  /// **'Scan Leaf'**
  String get homeActionScanLeaf;

  /// No description provided for @homeActionAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask FarmBrain'**
  String get homeActionAskAi;

  /// No description provided for @homeActionLogWater.
  ///
  /// In en, this message translates to:
  /// **'Log Water'**
  String get homeActionLogWater;

  /// No description provided for @homeActionMyPlots.
  ///
  /// In en, this message translates to:
  /// **'My Plots'**
  String get homeActionMyPlots;

  /// No description provided for @homeSetLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Set farm location'**
  String get homeSetLocationTitle;

  /// No description provided for @homeSetLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Add coordinates on your farm profile to unlock live local weather and spray windows.'**
  String get homeSetLocationBody;

  /// No description provided for @homeUpdateFarm.
  ///
  /// In en, this message translates to:
  /// **'Update Farm'**
  String get homeUpdateFarm;

  /// No description provided for @homeClimateShield.
  ///
  /// In en, this message translates to:
  /// **'Climate Shield'**
  String get homeClimateShield;

  /// No description provided for @homeNeuroIrrigation.
  ///
  /// In en, this message translates to:
  /// **'NeuroIrrigation'**
  String get homeNeuroIrrigation;

  /// No description provided for @homeViewForecast.
  ///
  /// In en, this message translates to:
  /// **'7-Day Forecast'**
  String get homeViewForecast;

  /// No description provided for @myFarmTitle.
  ///
  /// In en, this message translates to:
  /// **'My Farm'**
  String get myFarmTitle;

  /// No description provided for @myFarmError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your farm data. Please retry.'**
  String get myFarmError;

  /// No description provided for @myFarmEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No farm registered yet'**
  String get myFarmEmptyTitle;

  /// No description provided for @myFarmEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Register your farm location and area to unlock weather, irrigation, and AI insights.'**
  String get myFarmEmptyBody;

  /// No description provided for @myFarmAddFarm.
  ///
  /// In en, this message translates to:
  /// **'Add your farm'**
  String get myFarmAddFarm;

  /// No description provided for @myFarmAddPlot.
  ///
  /// In en, this message translates to:
  /// **'Add Plot'**
  String get myFarmAddPlot;

  /// No description provided for @myFarmEditFarm.
  ///
  /// In en, this message translates to:
  /// **'Edit Farm'**
  String get myFarmEditFarm;

  /// No description provided for @myFarmPlotCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No plots} =1{1 plot} other{{count} plots}}'**
  String myFarmPlotCount(int count);

  /// No description provided for @myFarmAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'{area} {unit}'**
  String myFarmAreaLabel(String area, String unit);

  /// No description provided for @cropDoctorTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Doctor'**
  String get cropDoctorTitle;

  /// No description provided for @cropDoctorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Snap or upload a leaf photo for AI-suggested symptom analysis'**
  String get cropDoctorSubtitle;

  /// No description provided for @cropDoctorTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get cropDoctorTakePhoto;

  /// No description provided for @cropDoctorUploadGallery.
  ///
  /// In en, this message translates to:
  /// **'Upload from Gallery'**
  String get cropDoctorUploadGallery;

  /// No description provided for @cropDoctorRecentScans.
  ///
  /// In en, this message translates to:
  /// **'Recent Inspections'**
  String get cropDoctorRecentScans;

  /// No description provided for @cropDoctorError.
  ///
  /// In en, this message translates to:
  /// **'Could not load recent scans.'**
  String get cropDoctorError;

  /// No description provided for @cropDoctorEmpty.
  ///
  /// In en, this message translates to:
  /// **'No leaf inspections yet. Scan a leaf to get started.'**
  String get cropDoctorEmpty;

  /// No description provided for @cropDoctorDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI-suggested, not a confirmed diagnosis'**
  String get cropDoctorDisclaimer;

  /// No description provided for @cropDoctorScanAnother.
  ///
  /// In en, this message translates to:
  /// **'Scan another leaf'**
  String get cropDoctorScanAnother;

  /// No description provided for @farmBrainTitle.
  ///
  /// In en, this message translates to:
  /// **'FarmBrain AI'**
  String get farmBrainTitle;

  /// No description provided for @farmBrainError.
  ///
  /// In en, this message translates to:
  /// **'Could not load FarmBrain chat.'**
  String get farmBrainError;

  /// No description provided for @farmBrainWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Hello, Farmer!'**
  String get farmBrainWelcomeTitle;

  /// No description provided for @farmBrainWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How can I help you today?'**
  String get farmBrainWelcomeSubtitle;

  /// No description provided for @farmBrainWelcomeHint.
  ///
  /// In en, this message translates to:
  /// **'Your intelligent companion for smarter farming decisions.'**
  String get farmBrainWelcomeHint;

  /// No description provided for @farmBrainSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Things you can ask'**
  String get farmBrainSuggestionsTitle;

  /// No description provided for @farmBrainInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask FarmBrain anything...'**
  String get farmBrainInputHint;

  /// No description provided for @farmBrainContinueHint.
  ///
  /// In en, this message translates to:
  /// **'Continue your conversation...'**
  String get farmBrainContinueHint;

  /// No description provided for @farmBrainNewChat.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get farmBrainNewChat;

  /// No description provided for @farmBrainNoFarmContext.
  ///
  /// In en, this message translates to:
  /// **'No farm registered yet'**
  String get farmBrainNoFarmContext;

  /// No description provided for @farmBrainContextSummary.
  ///
  /// In en, this message translates to:
  /// **'{farmName} · {plotCount, plural, =0{No plots} =1{1 plot} other{{plotCount} plots}}'**
  String farmBrainContextSummary(String farmName, int plotCount);

  /// No description provided for @irrigationTitle.
  ///
  /// In en, this message translates to:
  /// **'NeuroIrrigation'**
  String get irrigationTitle;

  /// No description provided for @irrigationNoLogs.
  ///
  /// In en, this message translates to:
  /// **'No irrigation logged'**
  String get irrigationNoLogs;

  /// No description provided for @irrigationModelEstimate.
  ///
  /// In en, this message translates to:
  /// **'Model estimate'**
  String get irrigationModelEstimate;

  /// No description provided for @weatherHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get weatherHumidity;

  /// No description provided for @weatherWind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get weatherWind;

  /// No description provided for @weatherRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weatherRain;

  /// No description provided for @weatherAqi.
  ///
  /// In en, this message translates to:
  /// **'AQI'**
  String get weatherAqi;

  /// No description provided for @weatherCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get weatherCloud;

  /// No description provided for @missingConfigMessage.
  ///
  /// In en, this message translates to:
  /// **'Missing configuration. Run Flutter with:\n--dart-define=SUPABASE_URL=...\n--dart-define=SUPABASE_ANON_KEY=...\n--dart-define=API_BASE_URL=...'**
  String get missingConfigMessage;

  /// Login screen header
  ///
  /// In en, this message translates to:
  /// **'Welcome to CROPILOT'**
  String get auth_login_welcome;

  /// Email field placeholder
  ///
  /// In en, this message translates to:
  /// **'farmer@example.com'**
  String get auth_email_hint;

  /// Email validation error
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get auth_email_invalid;

  /// Password hint
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get auth_password_hint;

  /// Signup password hint
  ///
  /// In en, this message translates to:
  /// **'Minimum 6 characters'**
  String get auth_password_min;

  /// Password validation error
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get auth_password_too_short;

  /// Signup name field
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get auth_full_name_label;

  /// Signup name hint
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get auth_full_name_hint;

  /// Login button
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get auth_sign_in_btn;

  /// Signup button
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get auth_sign_up_btn;

  /// Signup link
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get auth_already_account;

  /// Login link
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get auth_no_account;

  /// Demo mode banner
  ///
  /// In en, this message translates to:
  /// **'DEMO MODE. Simulated data, not real sensors'**
  String get demo_banner_text;

  /// Demo banner button
  ///
  /// In en, this message translates to:
  /// **'Reset demo'**
  String get demo_reset;

  /// Demo banner exit
  ///
  /// In en, this message translates to:
  /// **'Exit demo'**
  String get demo_exit;

  /// Demo scenario chip
  ///
  /// In en, this message translates to:
  /// **'Dry spell'**
  String get demo_scenario_dry;

  /// Demo scenario chip
  ///
  /// In en, this message translates to:
  /// **'Rainy week'**
  String get demo_scenario_rainy;

  /// Demo scenario chip
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get demo_scenario_normal;

  /// Bell icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get home_notifications_tooltip;

  /// Home missing coords card
  ///
  /// In en, this message translates to:
  /// **'Search and save your farm location to see live weather and forecasts.'**
  String get home_set_location_desc;

  /// Weather unavailable with reason
  ///
  /// In en, this message translates to:
  /// **'Weather unavailable ({reason}). Pull down to retry.'**
  String home_weather_unavailable_reason(String reason);

  /// Weather unavailable generic
  ///
  /// In en, this message translates to:
  /// **'Weather data is currently unavailable. Pull down to retry.'**
  String get home_weather_unavailable_generic;

  /// Weather updated timestamp
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String home_updated_at(String time);

  /// Weather never updated
  ///
  /// In en, this message translates to:
  /// **'Not yet updated'**
  String get home_not_yet_updated;

  /// Home CTA button
  ///
  /// In en, this message translates to:
  /// **'Open Climate Shield'**
  String get home_open_climate_shield;

  /// Home CTA button
  ///
  /// In en, this message translates to:
  /// **'Open NeuroIrrigation'**
  String get home_open_neuro_irrigation;

  /// Home NeuroIrrigation card subtitle
  ///
  /// In en, this message translates to:
  /// **'Model estimate & irrigation logs'**
  String get home_neuro_subtitle;

  /// Weather metric label
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get weather_temperature;

  /// Weather metric label
  ///
  /// In en, this message translates to:
  /// **'Rainfall'**
  String get weather_rainfall;

  /// Weather metric label
  ///
  /// In en, this message translates to:
  /// **'Wind Speed'**
  String get weather_wind_speed;

  /// Weather hero card label
  ///
  /// In en, this message translates to:
  /// **'Air Quality Index'**
  String get weather_aqi_full;

  /// Weather hero card label
  ///
  /// In en, this message translates to:
  /// **'Cloud Cover'**
  String get weather_cloud_cover;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Climate Shield'**
  String get climate_shield_title;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Hourly Forecast'**
  String get climate_hourly_forecast;

  /// Section subtitle
  ///
  /// In en, this message translates to:
  /// **'Next 5 hours'**
  String get climate_next_5h;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Weather Alerts'**
  String get climate_weather_alerts;

  /// Empty alerts state
  ///
  /// In en, this message translates to:
  /// **'No active weather alerts.'**
  String get climate_no_alerts;

  /// Dismiss alert button
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get climate_dismiss;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Full Forecast'**
  String get climate_full_forecast;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications_title;

  /// Notifications subtitle
  ///
  /// In en, this message translates to:
  /// **'Farm weather alerts'**
  String get notifications_subtitle;

  /// Crop Doctor header subtitle
  ///
  /// In en, this message translates to:
  /// **'AI-powered crop health analysis'**
  String get crop_doctor_subtitle_short;

  /// Crop selector title
  ///
  /// In en, this message translates to:
  /// **'Select Your Crop'**
  String get crop_doctor_select_crop;

  /// Crop selector subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose the crop you want to inspect.'**
  String get crop_doctor_select_crop_hint;

  /// Scan card title
  ///
  /// In en, this message translates to:
  /// **'Scan Your Plant Leaf'**
  String get crop_doctor_scan_card_title;

  /// Camera scan button
  ///
  /// In en, this message translates to:
  /// **'Camera · Take a photo'**
  String get crop_doctor_camera_btn;

  /// Gallery scan button
  ///
  /// In en, this message translates to:
  /// **'Gallery · Upload image'**
  String get crop_doctor_gallery_btn;

  /// Empty scans title
  ///
  /// In en, this message translates to:
  /// **'No inspections yet'**
  String get crop_doctor_no_scans_title;

  /// Scan result screen title
  ///
  /// In en, this message translates to:
  /// **'Leaf Inspection Result'**
  String get scan_result_title;

  /// Scan result section
  ///
  /// In en, this message translates to:
  /// **'Visible Symptoms'**
  String get scan_visible_symptoms;

  /// Scan result section
  ///
  /// In en, this message translates to:
  /// **'Possible Issues'**
  String get scan_possible_issues;

  /// Scan result section
  ///
  /// In en, this message translates to:
  /// **'General Care Tips'**
  String get scan_general_care_tips;

  /// Scan result CTA
  ///
  /// In en, this message translates to:
  /// **'Ask FarmBrain about this scan'**
  String get scan_ask_farmbrain;

  /// Treatment section title
  ///
  /// In en, this message translates to:
  /// **'Treatment Options'**
  String get scan_treatment_options;

  /// Safety wording for unreviewed treatments
  ///
  /// In en, this message translates to:
  /// **'Reference guidance, expert review pending'**
  String get scan_pending_review_banner;

  /// Treatment usage
  ///
  /// In en, this message translates to:
  /// **'Usage: {amount}'**
  String scan_usage_label(String amount);

  /// Treatment frequency
  ///
  /// In en, this message translates to:
  /// **'Frequency: {freq}'**
  String scan_frequency_label(String freq);

  /// Treatment PHI
  ///
  /// In en, this message translates to:
  /// **'Pre-harvest interval: {phi}'**
  String scan_phi_label(String phi);

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Reload history'**
  String get farmbrain_reload_tooltip;

  /// Header subtitle
  ///
  /// In en, this message translates to:
  /// **'Powered by Gemini · {context}'**
  String farmbrain_powered_by(String context);

  /// Error fallback
  ///
  /// In en, this message translates to:
  /// **'Request failed.'**
  String get farmbrain_request_failed;

  /// TTS button tooltip
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get farmbrain_read_aloud_tooltip;

  /// Suggestion chip title
  ///
  /// In en, this message translates to:
  /// **'Latest Scan'**
  String get farmbrain_chip_latest_scan;

  /// Suggestion chip title
  ///
  /// In en, this message translates to:
  /// **'Spray Safety'**
  String get farmbrain_chip_spray_safety;

  /// Suggestion chip title
  ///
  /// In en, this message translates to:
  /// **'Irrigation'**
  String get farmbrain_chip_irrigation;

  /// Suggestion chip title
  ///
  /// In en, this message translates to:
  /// **'Soil Care'**
  String get farmbrain_chip_soil_care;

  /// Suggestion chip title
  ///
  /// In en, this message translates to:
  /// **'Crop Health'**
  String get farmbrain_chip_crop_health;

  /// Suggestion chip title
  ///
  /// In en, this message translates to:
  /// **'Pest Prevention'**
  String get farmbrain_chip_pest_prevention;

  /// Header subtitle
  ///
  /// In en, this message translates to:
  /// **'Farm Management'**
  String get my_farm_subtitle;

  /// Sign out tooltip
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get my_farm_sign_out;

  /// My Farm heading
  ///
  /// In en, this message translates to:
  /// **'Your Farm'**
  String get my_farm_your_farm;

  /// Farm status pill
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get my_farm_registered;

  /// Edit farm link
  ///
  /// In en, this message translates to:
  /// **'Edit Farm Details →'**
  String get my_farm_edit_details;

  /// Monitoring card title
  ///
  /// In en, this message translates to:
  /// **'Field Monitoring'**
  String get my_farm_field_monitoring;

  /// Sensor status pill
  ///
  /// In en, this message translates to:
  /// **'No sensors'**
  String get my_farm_no_sensors;

  /// No sensors explanation
  ///
  /// In en, this message translates to:
  /// **'No sensors connected to {plotName}. Readings appear only when verified data is available.'**
  String my_farm_no_sensors_note(String plotName);

  /// Plots section heading
  ///
  /// In en, this message translates to:
  /// **'Your Plots'**
  String get my_farm_your_plots;

  /// Empty plots title
  ///
  /// In en, this message translates to:
  /// **'No plots added yet'**
  String get my_farm_no_plots_yet;

  /// Empty plots subtitle
  ///
  /// In en, this message translates to:
  /// **'Add your first plot to track crop, area, growth stage, and sowing date.'**
  String get my_farm_no_plots_desc;

  /// Empty plots button
  ///
  /// In en, this message translates to:
  /// **'Add First Plot'**
  String get my_farm_add_first_plot;

  /// Farm location missing
  ///
  /// In en, this message translates to:
  /// **'Location not set'**
  String get my_farm_location_not_set;

  /// Farm area missing
  ///
  /// In en, this message translates to:
  /// **'Area not set'**
  String get my_farm_area_not_set;

  /// App bar title
  ///
  /// In en, this message translates to:
  /// **'Edit Farm'**
  String get farm_reg_edit_title;

  /// App bar title
  ///
  /// In en, this message translates to:
  /// **'Register Your Farm'**
  String get farm_reg_new_title;

  /// Step label
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2'**
  String get farm_reg_step;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Farm Details'**
  String get farm_reg_details;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Farm Name *'**
  String get farm_reg_name_label;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'e.g., Green Valley Farm'**
  String get farm_reg_name_hint;

  /// Location label
  ///
  /// In en, this message translates to:
  /// **'Farm Location (search to set coordinates)'**
  String get farm_reg_location_label;

  /// Location hint
  ///
  /// In en, this message translates to:
  /// **'e.g., Nashik or Erode'**
  String get farm_reg_location_hint;

  /// Search location button
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get farm_reg_search_btn;

  /// Farm type label
  ///
  /// In en, this message translates to:
  /// **'Farm Type'**
  String get farm_reg_type_label;

  /// Total area label
  ///
  /// In en, this message translates to:
  /// **'Total Farm Area'**
  String get farm_reg_area_label;

  /// Area hint
  ///
  /// In en, this message translates to:
  /// **'e.g., 4.5'**
  String get farm_reg_area_hint;

  /// Area validation
  ///
  /// In en, this message translates to:
  /// **'Enter a positive number'**
  String get farm_reg_area_invalid;

  /// Unit label
  ///
  /// In en, this message translates to:
  /// **'Area Unit'**
  String get farm_reg_unit_label;

  /// Save edit button
  ///
  /// In en, this message translates to:
  /// **'Save Farm Changes'**
  String get farm_reg_save_btn;

  /// Continue button
  ///
  /// In en, this message translates to:
  /// **'Continue to Add Plot →'**
  String get farm_reg_continue_btn;

  /// App bar title
  ///
  /// In en, this message translates to:
  /// **'Edit Plot'**
  String get add_plot_edit_title;

  /// App bar title
  ///
  /// In en, this message translates to:
  /// **'Add New Plot'**
  String get add_plot_new_title;

  /// Step label
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 2'**
  String get add_plot_step;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Plot Details'**
  String get add_plot_details;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Plot Name *'**
  String get add_plot_name_label;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'e.g., North Field / Zone A'**
  String get add_plot_name_hint;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Plot Area *'**
  String get add_plot_area_label;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'e.g., 2.0'**
  String get add_plot_area_hint;

  /// Validation error
  ///
  /// In en, this message translates to:
  /// **'Enter valid area'**
  String get add_plot_area_invalid;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Area Unit *'**
  String get add_plot_unit_label;

  /// Crop picker title
  ///
  /// In en, this message translates to:
  /// **'What are you growing?'**
  String get add_plot_growing_label;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Crop Details'**
  String get add_plot_crop_details;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Growth Stage *'**
  String get add_plot_stage_label;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Sowing Date (YYYY-MM-DD)'**
  String get add_plot_sowing_label;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'Select sowing date'**
  String get add_plot_sowing_hint;

  /// Save edit button
  ///
  /// In en, this message translates to:
  /// **'Save Plot Changes'**
  String get add_plot_save_btn;

  /// Create button
  ///
  /// In en, this message translates to:
  /// **'Save & Create Plot'**
  String get add_plot_create_btn;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Plot Details'**
  String get plot_details_title;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'Plot not found.'**
  String get plot_details_not_found;

  /// Confirm dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Plot?'**
  String get plot_details_delete_title;

  /// Confirm dialog body
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String plot_details_delete_body(String name);

  /// Delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get plot_details_delete_btn;

  /// Deleting state
  ///
  /// In en, this message translates to:
  /// **'Deleting...'**
  String get plot_details_deleting;

  /// Delete plot button
  ///
  /// In en, this message translates to:
  /// **'Delete Plot'**
  String get plot_details_delete_plot_btn;

  /// Metric label
  ///
  /// In en, this message translates to:
  /// **'SOWN'**
  String get plot_details_sown_label;

  /// Metric label
  ///
  /// In en, this message translates to:
  /// **'AREA'**
  String get plot_details_area_label;

  /// Metric label
  ///
  /// In en, this message translates to:
  /// **'STAGE'**
  String get plot_details_stage_label;

  /// Section heading
  ///
  /// In en, this message translates to:
  /// **'Environmental Readings'**
  String get plot_details_env_readings;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Activity History'**
  String get activity_history_title;

  /// Metric label
  ///
  /// In en, this message translates to:
  /// **'Soil Moisture'**
  String get irrigation_soil_moisture;

  /// Metric label
  ///
  /// In en, this message translates to:
  /// **'Water Today'**
  String get irrigation_water_today;

  /// Metric label
  ///
  /// In en, this message translates to:
  /// **'Last Irrigation'**
  String get irrigation_last_irrigation;

  /// Quick tile
  ///
  /// In en, this message translates to:
  /// **'Irrigation\nSchedule'**
  String get irrigation_schedule_tile;

  /// Quick tile
  ///
  /// In en, this message translates to:
  /// **'Zone\nControl'**
  String get irrigation_zone_tile;

  /// Quick tile
  ///
  /// In en, this message translates to:
  /// **'Water\nUsage'**
  String get irrigation_usage_tile;

  /// Quick tile
  ///
  /// In en, this message translates to:
  /// **'Irrigation\nSettings'**
  String get irrigation_settings_tile;

  /// Button label
  ///
  /// In en, this message translates to:
  /// **'Log Irrigation'**
  String get irrigation_log_btn;

  /// Card heading
  ///
  /// In en, this message translates to:
  /// **'Irrigation Recommendation'**
  String get irrigation_recommendation;

  /// Chart heading
  ///
  /// In en, this message translates to:
  /// **'Moisture Trend (7 Days)'**
  String get irrigation_moisture_trend;

  /// Empty chart state
  ///
  /// In en, this message translates to:
  /// **'No modelled moisture trend available.'**
  String get irrigation_no_trend;

  /// Form label
  ///
  /// In en, this message translates to:
  /// **'Plot'**
  String get irrigation_plot_label;

  /// Form label
  ///
  /// In en, this message translates to:
  /// **'Litres (optional)'**
  String get irrigation_litres_label;

  /// Form label
  ///
  /// In en, this message translates to:
  /// **'Minutes (optional)'**
  String get irrigation_minutes_label;

  /// Form label
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get irrigation_method_label;

  /// Form label
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get irrigation_note_label;

  /// Saving state
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get irrigation_saving;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save Irrigation Log'**
  String get irrigation_save_log;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Irrigation Schedule'**
  String get irrigation_schedule_title;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'New Reminder'**
  String get irrigation_new_reminder;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get irrigation_reminder_title;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Time (HH:MM)'**
  String get irrigation_reminder_time;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No irrigation reminders yet. Tap + to create one.'**
  String get irrigation_no_reminders;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Zone Control'**
  String get irrigation_zone_control;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No plots registered for this farm yet.'**
  String get irrigation_no_farm_plots;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Water Usage'**
  String get irrigation_water_usage;

  /// Usage heading
  ///
  /// In en, this message translates to:
  /// **'Today (Your Log)'**
  String get irrigation_today_log;

  /// Usage heading
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days (Your Log)'**
  String get irrigation_last_7d_log;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No irrigation logged yet.'**
  String get irrigation_no_logs_yet;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Irrigation Settings'**
  String get irrigation_settings_title;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Soil Type'**
  String get irrigation_soil_type;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Irrigation Method'**
  String get irrigation_method;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Flow Rate (litres per minute, optional)'**
  String get irrigation_flow_rate;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get irrigation_save_settings;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Clear Sky'**
  String get cond_clear_sky;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Partly Cloudy'**
  String get cond_partly_cloudy;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get cond_overcast;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Foggy'**
  String get cond_foggy;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get cond_drizzle;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get cond_rain;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get cond_thunderstorm;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get cond_snow;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Mixed Conditions'**
  String get cond_mixed;

  /// Weather condition enum
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get cond_unavailable;

  /// Data source label
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get src_live;

  /// Data source label
  ///
  /// In en, this message translates to:
  /// **'Cached'**
  String get src_cached;

  /// Data source label
  ///
  /// In en, this message translates to:
  /// **'Stale · Cached'**
  String get src_stale_cached;

  /// Data source label
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get src_demo;

  /// Data source label
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get src_unavailable;

  /// Irrigation status enum
  ///
  /// In en, this message translates to:
  /// **'Irrigate today'**
  String get irr_status_today;

  /// Irrigation status enum
  ///
  /// In en, this message translates to:
  /// **'Within 24 hours'**
  String get irr_status_within_24h;

  /// Irrigation status enum
  ///
  /// In en, this message translates to:
  /// **'Not needed'**
  String get irr_status_not_needed;

  /// Irrigation status enum
  ///
  /// In en, this message translates to:
  /// **'Insufficient data'**
  String get irr_status_insufficient;

  /// Growth stage enum
  ///
  /// In en, this message translates to:
  /// **'Seedling'**
  String get stage_seedling;

  /// Growth stage enum
  ///
  /// In en, this message translates to:
  /// **'Vegetative'**
  String get stage_vegetative;

  /// Growth stage enum
  ///
  /// In en, this message translates to:
  /// **'Flowering'**
  String get stage_flowering;

  /// Growth stage enum
  ///
  /// In en, this message translates to:
  /// **'Fruiting'**
  String get stage_fruiting;

  /// Growth stage enum
  ///
  /// In en, this message translates to:
  /// **'Harvest'**
  String get stage_harvest;

  /// Growth stage enum
  ///
  /// In en, this message translates to:
  /// **'Tillering'**
  String get stage_tillering;

  /// Growth stage enum
  ///
  /// In en, this message translates to:
  /// **'Panicle initiation'**
  String get stage_panicle;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Tomato'**
  String get crop_tomato;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Green Gram'**
  String get crop_green_gram;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Black Gram'**
  String get crop_black_gram;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get crop_maize;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get crop_rice;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get crop_wheat;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Cotton'**
  String get crop_cotton;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Chilli'**
  String get crop_chilli;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Onion'**
  String get crop_onion;

  /// Crop enum
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get crop_other;

  /// Area unit plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{acre} other{acres}}'**
  String unit_acre(int count);

  /// Area unit plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{hectare} other{hectares}}'**
  String unit_hectare(int count);

  /// Area unit plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{cent} other{cents}}'**
  String unit_cent(int count);

  /// Alert severity enum
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get severity_high;

  /// Alert severity enum
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get severity_medium;

  /// Alert severity enum
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get severity_low;

  /// API error code: timeout
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Please check your connection and retry.'**
  String get err_timeout;

  /// API error code: network_error
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Please check your internet connection.'**
  String get err_network;

  /// API error code: gemini_rate_limit
  ///
  /// In en, this message translates to:
  /// **'AI is busy, please try again in a moment.'**
  String get err_rate_limit;

  /// API error code: gemini_error
  ///
  /// In en, this message translates to:
  /// **'AI service failed to respond. Please try again.'**
  String get err_ai_failed;

  /// API error code: missing_api_url
  ///
  /// In en, this message translates to:
  /// **'Server URL is not configured in this build.'**
  String get err_missing_api_url;

  /// Generic API error
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please retry.'**
  String get err_generic;

  /// Feature C parameterized template or tag
  ///
  /// In en, this message translates to:
  /// **'Missing required inputs: {missing}.'**
  String irr_reason_missing_inputs(String missing);

  /// Feature C parameterized template or tag
  ///
  /// In en, this message translates to:
  /// **'Recent/forecast rain ({rainMm} mm effective) covers today\'s {crop} water need ({needMm} mm).'**
  String irr_reason_rain_covers_need(String rainMm, String crop, String needMm);

  /// Feature C parameterized template or tag
  ///
  /// In en, this message translates to:
  /// **'Moderate water deficit for {crop} ({stage}); plan irrigation within 24 hours.'**
  String irr_reason_moderate_deficit(String crop, String stage);

  /// Feature C parameterized template or tag
  ///
  /// In en, this message translates to:
  /// **'Modelled ET0 ({et0Mm} mm) exceeds effective rain; irrigate {crop} ({stage}) today.'**
  String irr_reason_today_deficit(String et0Mm, String crop, String stage);

  /// Feature C parameterized template or tag
  ///
  /// In en, this message translates to:
  /// **'Translation pending review'**
  String get treatment_translation_pending;

  /// Feature C parameterized template or tag
  ///
  /// In en, this message translates to:
  /// **'English only'**
  String get treatment_english_only;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
