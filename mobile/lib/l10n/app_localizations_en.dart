// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'CROPILOT';

  @override
  String get navHome => 'Home';

  @override
  String get navCropDoctor => 'Crop Doctor';

  @override
  String get navFarmBrain => 'FarmBrain';

  @override
  String get navMyFarm => 'My Farm';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get continueBtn => 'Continue';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get loading => 'Loading...';

  @override
  String get languagePickerTitle => 'Choose your language';

  @override
  String get languagePickerSubtitle =>
      'You can change this later in Settings\nஇதை பின்னர் அமைப்புகளில் மாற்றலாம்\nआप इसे बाद में सेटिंग्स में बदल सकते हैं';

  @override
  String get langEnglish => 'English';

  @override
  String get langTamil => 'தமிழ்';

  @override
  String get langHindi => 'हिन्दी';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsVoiceSection => 'Voice';

  @override
  String get settingsReadRepliesAloud => 'Read replies aloud';

  @override
  String get settingsReadRepliesSubtitle =>
      'Automatically speak FarmBrain responses';

  @override
  String get settingsVoiceLanguage => 'Voice language';

  @override
  String get settingsVoiceFollowApp => 'Follows app language';

  @override
  String get settingsNotificationsSection => 'Notifications';

  @override
  String get settingsWeatherAlerts => 'Weather Alerts';

  @override
  String get settingsWeatherAlertsSubtitle =>
      'View active storm, heat, and rain alerts';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsPrivacyPlaceholder =>
      'Privacy policy will open at cropilot.in/privacy';

  @override
  String get settingsExitDemo => 'Exit Demo Mode';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsSignedInAs => 'Signed in as';

  @override
  String get settingsDemoAccount => 'Demo Farmer Account';

  @override
  String get settingsLogOut => 'Log out';

  @override
  String get settingsDebugSection => 'Developer & Testing';

  @override
  String get settingsPseudoLanguage => 'Pseudo-language (overflow test)';

  @override
  String get settingsPseudoLanguageSubtitle =>
      'Wrap strings in [brackets] and lengthen by 40%';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle =>
      'Sign in to manage your farm, weather alerts, and AI agronomy';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginTryDemo => 'Try Demo Mode';

  @override
  String get loginNoAccount => 'Don\'t have an account? Sign up';

  @override
  String get signupTitle => 'Create account';

  @override
  String get signupSubtitle =>
      'Join CROPILOT to get personalized crop and irrigation insights';

  @override
  String get signupButton => 'Create account';

  @override
  String get signupHasAccount => 'Already have an account? Sign in';

  @override
  String homeGreetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get homeGreetingFarmer => 'Farmer';

  @override
  String get homeWeatherError => 'Unable to load weather.';

  @override
  String get homeQuickActions => 'Quick Actions';

  @override
  String get homeActionScanLeaf => 'Scan Leaf';

  @override
  String get homeActionAskAi => 'Ask FarmBrain';

  @override
  String get homeActionLogWater => 'Log Water';

  @override
  String get homeActionMyPlots => 'My Plots';

  @override
  String get homeSetLocationTitle => 'Set farm location';

  @override
  String get homeSetLocationBody =>
      'Add coordinates on your farm profile to unlock live local weather and spray windows.';

  @override
  String get homeUpdateFarm => 'Update Farm';

  @override
  String get homeClimateShield => 'Climate Shield';

  @override
  String get homeNeuroIrrigation => 'NeuroIrrigation';

  @override
  String get homeViewForecast => '7-Day Forecast';

  @override
  String get myFarmTitle => 'My Farm';

  @override
  String get myFarmError => 'Could not load your farm data. Please retry.';

  @override
  String get myFarmEmptyTitle => 'No farm registered yet';

  @override
  String get myFarmEmptyBody =>
      'Register your farm location and area to unlock weather, irrigation, and AI insights.';

  @override
  String get myFarmAddFarm => 'Add your farm';

  @override
  String get myFarmAddPlot => 'Add Plot';

  @override
  String get myFarmEditFarm => 'Edit Farm';

  @override
  String myFarmPlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plots',
      one: '1 plot',
      zero: 'No plots',
    );
    return '$_temp0';
  }

  @override
  String myFarmAreaLabel(String area, String unit) {
    return '$area $unit';
  }

  @override
  String get cropDoctorTitle => 'Crop Doctor';

  @override
  String get cropDoctorSubtitle =>
      'Snap or upload a leaf photo for AI-suggested symptom analysis';

  @override
  String get cropDoctorTakePhoto => 'Take Photo';

  @override
  String get cropDoctorUploadGallery => 'Upload from Gallery';

  @override
  String get cropDoctorRecentScans => 'Recent Inspections';

  @override
  String get cropDoctorError => 'Could not load recent scans.';

  @override
  String get cropDoctorEmpty =>
      'No leaf inspections yet. Scan a leaf to get started.';

  @override
  String get cropDoctorDisclaimer => 'AI-suggested, not a confirmed diagnosis';

  @override
  String get cropDoctorScanAnother => 'Scan another leaf';

  @override
  String get farmBrainTitle => 'FarmBrain AI';

  @override
  String get farmBrainError => 'Could not load FarmBrain chat.';

  @override
  String get farmBrainWelcomeTitle => 'Hello, Farmer!';

  @override
  String get farmBrainWelcomeSubtitle => 'How can I help you today?';

  @override
  String get farmBrainWelcomeHint =>
      'Your intelligent companion for smarter farming decisions.';

  @override
  String get farmBrainSuggestionsTitle => 'Things you can ask';

  @override
  String get farmBrainInputHint => 'Ask FarmBrain anything...';

  @override
  String get farmBrainContinueHint => 'Continue your conversation...';

  @override
  String get farmBrainNewChat => 'New';

  @override
  String get farmBrainNoFarmContext => 'No farm registered yet';

  @override
  String farmBrainContextSummary(String farmName, int plotCount) {
    String _temp0 = intl.Intl.pluralLogic(
      plotCount,
      locale: localeName,
      other: '$plotCount plots',
      one: '1 plot',
      zero: 'No plots',
    );
    return '$farmName · $_temp0';
  }

  @override
  String get irrigationTitle => 'NeuroIrrigation';

  @override
  String get irrigationNoLogs => 'No irrigation logged';

  @override
  String get irrigationModelEstimate => 'Model estimate';

  @override
  String get weatherHumidity => 'Humidity';

  @override
  String get weatherWind => 'Wind';

  @override
  String get weatherRain => 'Rain';

  @override
  String get weatherAqi => 'AQI';

  @override
  String get weatherCloud => 'Cloud';

  @override
  String get missingConfigMessage =>
      'Missing configuration. Run Flutter with:\n--dart-define=SUPABASE_URL=...\n--dart-define=SUPABASE_ANON_KEY=...\n--dart-define=API_BASE_URL=...';

  @override
  String get auth_login_welcome => 'Welcome to CROPILOT';

  @override
  String get auth_email_hint => 'farmer@example.com';

  @override
  String get auth_email_invalid => 'Enter a valid email address';

  @override
  String get auth_password_hint => 'Enter your password';

  @override
  String get auth_password_min => 'Minimum 6 characters';

  @override
  String get auth_password_too_short =>
      'Password must be at least 6 characters';

  @override
  String get auth_full_name_label => 'Full Name';

  @override
  String get auth_full_name_hint => 'Enter your name';

  @override
  String get auth_sign_in_btn => 'Sign In';

  @override
  String get auth_sign_up_btn => 'Sign Up';

  @override
  String get auth_already_account => 'Already have an account?';

  @override
  String get auth_no_account => 'Don\'t have an account?';

  @override
  String get demo_banner_text => 'DEMO MODE. Simulated data, not real sensors';

  @override
  String get demo_reset => 'Reset demo';

  @override
  String get demo_exit => 'Exit demo';

  @override
  String get demo_scenario_dry => 'Dry spell';

  @override
  String get demo_scenario_rainy => 'Rainy week';

  @override
  String get demo_scenario_normal => 'Normal';

  @override
  String get home_notifications_tooltip => 'Notifications';

  @override
  String get home_set_location_desc =>
      'Search and save your farm location to see live weather and forecasts.';

  @override
  String home_weather_unavailable_reason(String reason) {
    return 'Weather unavailable ($reason). Pull down to retry.';
  }

  @override
  String get home_weather_unavailable_generic =>
      'Weather data is currently unavailable. Pull down to retry.';

  @override
  String home_updated_at(String time) {
    return 'Updated $time';
  }

  @override
  String get home_not_yet_updated => 'Not yet updated';

  @override
  String get home_open_climate_shield => 'Open Climate Shield';

  @override
  String get home_open_neuro_irrigation => 'Open NeuroIrrigation';

  @override
  String get home_neuro_subtitle => 'Model estimate & irrigation logs';

  @override
  String get weather_temperature => 'Temperature';

  @override
  String get weather_rainfall => 'Rainfall';

  @override
  String get weather_wind_speed => 'Wind Speed';

  @override
  String get weather_aqi_full => 'Air Quality Index';

  @override
  String get weather_cloud_cover => 'Cloud Cover';

  @override
  String get climate_shield_title => 'Climate Shield';

  @override
  String get climate_hourly_forecast => 'Hourly Forecast';

  @override
  String get climate_next_5h => 'Next 5 hours';

  @override
  String get climate_weather_alerts => 'Weather Alerts';

  @override
  String get climate_no_alerts => 'No active weather alerts.';

  @override
  String get climate_dismiss => 'Dismiss';

  @override
  String get climate_full_forecast => 'Full Forecast';

  @override
  String get notifications_title => 'Notifications';

  @override
  String get notifications_subtitle => 'Farm weather alerts';

  @override
  String get crop_doctor_subtitle_short => 'AI-powered crop health analysis';

  @override
  String get crop_doctor_select_crop => 'Select Your Crop';

  @override
  String get crop_doctor_select_crop_hint =>
      'Choose the crop you want to inspect.';

  @override
  String get crop_doctor_scan_card_title => 'Scan Your Plant Leaf';

  @override
  String get crop_doctor_camera_btn => 'Camera · Take a photo';

  @override
  String get crop_doctor_gallery_btn => 'Gallery · Upload image';

  @override
  String get crop_doctor_no_scans_title => 'No inspections yet';

  @override
  String get scan_result_title => 'Leaf Inspection Result';

  @override
  String get scan_visible_symptoms => 'Visible Symptoms';

  @override
  String get scan_possible_issues => 'Possible Issues';

  @override
  String get scan_general_care_tips => 'General Care Tips';

  @override
  String get scan_ask_farmbrain => 'Ask FarmBrain about this scan';

  @override
  String get scan_treatment_options => 'Treatment Options';

  @override
  String get scan_pending_review_banner =>
      'Reference guidance, expert review pending';

  @override
  String scan_usage_label(String amount) {
    return 'Usage: $amount';
  }

  @override
  String scan_frequency_label(String freq) {
    return 'Frequency: $freq';
  }

  @override
  String scan_phi_label(String phi) {
    return 'Pre-harvest interval: $phi';
  }

  @override
  String get farmbrain_reload_tooltip => 'Reload history';

  @override
  String farmbrain_powered_by(String context) {
    return 'Powered by Gemini · $context';
  }

  @override
  String get farmbrain_request_failed => 'Request failed.';

  @override
  String get farmbrain_read_aloud_tooltip => 'Read aloud';

  @override
  String get farmbrain_chip_latest_scan => 'Latest Scan';

  @override
  String get farmbrain_chip_spray_safety => 'Spray Safety';

  @override
  String get farmbrain_chip_irrigation => 'Irrigation';

  @override
  String get farmbrain_chip_soil_care => 'Soil Care';

  @override
  String get farmbrain_chip_crop_health => 'Crop Health';

  @override
  String get farmbrain_chip_pest_prevention => 'Pest Prevention';

  @override
  String get my_farm_subtitle => 'Farm Management';

  @override
  String get my_farm_sign_out => 'Sign Out';

  @override
  String get my_farm_your_farm => 'Your Farm';

  @override
  String get my_farm_registered => 'Registered';

  @override
  String get my_farm_edit_details => 'Edit Farm Details →';

  @override
  String get my_farm_field_monitoring => 'Field Monitoring';

  @override
  String get my_farm_no_sensors => 'No sensors';

  @override
  String my_farm_no_sensors_note(String plotName) {
    return 'No sensors connected to $plotName. Readings appear only when verified data is available.';
  }

  @override
  String get my_farm_your_plots => 'Your Plots';

  @override
  String get my_farm_no_plots_yet => 'No plots added yet';

  @override
  String get my_farm_no_plots_desc =>
      'Add your first plot to track crop, area, growth stage, and sowing date.';

  @override
  String get my_farm_add_first_plot => 'Add First Plot';

  @override
  String get my_farm_location_not_set => 'Location not set';

  @override
  String get my_farm_area_not_set => 'Area not set';

  @override
  String get farm_reg_edit_title => 'Edit Farm';

  @override
  String get farm_reg_new_title => 'Register Your Farm';

  @override
  String get farm_reg_step => 'Step 1 of 2';

  @override
  String get farm_reg_details => 'Farm Details';

  @override
  String get farm_reg_name_label => 'Farm Name *';

  @override
  String get farm_reg_name_hint => 'e.g., Green Valley Farm';

  @override
  String get farm_reg_location_label =>
      'Farm Location (search to set coordinates)';

  @override
  String get farm_reg_location_hint => 'e.g., Nashik or Erode';

  @override
  String get farm_reg_search_btn => 'Search';

  @override
  String get farm_reg_type_label => 'Farm Type';

  @override
  String get farm_reg_area_label => 'Total Farm Area';

  @override
  String get farm_reg_area_hint => 'e.g., 4.5';

  @override
  String get farm_reg_area_invalid => 'Enter a positive number';

  @override
  String get farm_reg_unit_label => 'Area Unit';

  @override
  String get farm_reg_save_btn => 'Save Farm Changes';

  @override
  String get farm_reg_continue_btn => 'Continue to Add Plot →';

  @override
  String get add_plot_edit_title => 'Edit Plot';

  @override
  String get add_plot_new_title => 'Add New Plot';

  @override
  String get add_plot_step => 'Step 2 of 2';

  @override
  String get add_plot_details => 'Plot Details';

  @override
  String get add_plot_name_label => 'Plot Name *';

  @override
  String get add_plot_name_hint => 'e.g., North Field / Zone A';

  @override
  String get add_plot_area_label => 'Plot Area *';

  @override
  String get add_plot_area_hint => 'e.g., 2.0';

  @override
  String get add_plot_area_invalid => 'Enter valid area';

  @override
  String get add_plot_unit_label => 'Area Unit *';

  @override
  String get add_plot_growing_label => 'What are you growing?';

  @override
  String get add_plot_crop_details => 'Crop Details';

  @override
  String get add_plot_stage_label => 'Growth Stage *';

  @override
  String get add_plot_sowing_label => 'Sowing Date (YYYY-MM-DD)';

  @override
  String get add_plot_sowing_hint => 'Select sowing date';

  @override
  String get add_plot_save_btn => 'Save Plot Changes';

  @override
  String get add_plot_create_btn => 'Save & Create Plot';

  @override
  String get plot_details_title => 'Plot Details';

  @override
  String get plot_details_not_found => 'Plot not found.';

  @override
  String get plot_details_delete_title => 'Delete Plot?';

  @override
  String plot_details_delete_body(String name) {
    return 'Are you sure you want to delete $name?';
  }

  @override
  String get plot_details_delete_btn => 'Delete';

  @override
  String get plot_details_deleting => 'Deleting...';

  @override
  String get plot_details_delete_plot_btn => 'Delete Plot';

  @override
  String get plot_details_sown_label => 'SOWN';

  @override
  String get plot_details_area_label => 'AREA';

  @override
  String get plot_details_stage_label => 'STAGE';

  @override
  String get plot_details_env_readings => 'Environmental Readings';

  @override
  String get activity_history_title => 'Activity History';

  @override
  String get irrigation_soil_moisture => 'Soil Moisture';

  @override
  String get irrigation_water_today => 'Water Today';

  @override
  String get irrigation_last_irrigation => 'Last Irrigation';

  @override
  String get irrigation_schedule_tile => 'Irrigation\nSchedule';

  @override
  String get irrigation_zone_tile => 'Zone\nControl';

  @override
  String get irrigation_usage_tile => 'Water\nUsage';

  @override
  String get irrigation_settings_tile => 'Irrigation\nSettings';

  @override
  String get irrigation_log_btn => 'Log Irrigation';

  @override
  String get irrigation_recommendation => 'Irrigation Recommendation';

  @override
  String get irrigation_moisture_trend => 'Moisture Trend (7 Days)';

  @override
  String get irrigation_no_trend => 'No modelled moisture trend available.';

  @override
  String get irrigation_plot_label => 'Plot';

  @override
  String get irrigation_litres_label => 'Litres (optional)';

  @override
  String get irrigation_minutes_label => 'Minutes (optional)';

  @override
  String get irrigation_method_label => 'Method';

  @override
  String get irrigation_note_label => 'Note (optional)';

  @override
  String get irrigation_saving => 'Saving...';

  @override
  String get irrigation_save_log => 'Save Irrigation Log';

  @override
  String get irrigation_schedule_title => 'Irrigation Schedule';

  @override
  String get irrigation_new_reminder => 'New Reminder';

  @override
  String get irrigation_reminder_title => 'Title';

  @override
  String get irrigation_reminder_time => 'Time (HH:MM)';

  @override
  String get irrigation_no_reminders =>
      'No irrigation reminders yet. Tap + to create one.';

  @override
  String get irrigation_zone_control => 'Zone Control';

  @override
  String get irrigation_no_farm_plots =>
      'No plots registered for this farm yet.';

  @override
  String get irrigation_water_usage => 'Water Usage';

  @override
  String get irrigation_today_log => 'Today (Your Log)';

  @override
  String get irrigation_last_7d_log => 'Last 7 Days (Your Log)';

  @override
  String get irrigation_no_logs_yet => 'No irrigation logged yet.';

  @override
  String get irrigation_settings_title => 'Irrigation Settings';

  @override
  String get irrigation_soil_type => 'Soil Type';

  @override
  String get irrigation_method => 'Irrigation Method';

  @override
  String get irrigation_flow_rate => 'Flow Rate (litres per minute, optional)';

  @override
  String get irrigation_save_settings => 'Save Settings';

  @override
  String get cond_clear_sky => 'Clear Sky';

  @override
  String get cond_partly_cloudy => 'Partly Cloudy';

  @override
  String get cond_overcast => 'Overcast';

  @override
  String get cond_foggy => 'Foggy';

  @override
  String get cond_drizzle => 'Drizzle';

  @override
  String get cond_rain => 'Rain';

  @override
  String get cond_thunderstorm => 'Thunderstorm';

  @override
  String get cond_snow => 'Snow';

  @override
  String get cond_mixed => 'Mixed Conditions';

  @override
  String get cond_unavailable => 'Unavailable';

  @override
  String get src_live => 'Live';

  @override
  String get src_cached => 'Cached';

  @override
  String get src_stale_cached => 'Stale · Cached';

  @override
  String get src_demo => 'Demo';

  @override
  String get src_unavailable => 'Unavailable';

  @override
  String get irr_status_today => 'Irrigate today';

  @override
  String get irr_status_within_24h => 'Within 24 hours';

  @override
  String get irr_status_not_needed => 'Not needed';

  @override
  String get irr_status_insufficient => 'Insufficient data';

  @override
  String get stage_seedling => 'Seedling';

  @override
  String get stage_vegetative => 'Vegetative';

  @override
  String get stage_flowering => 'Flowering';

  @override
  String get stage_fruiting => 'Fruiting';

  @override
  String get stage_harvest => 'Harvest';

  @override
  String get stage_tillering => 'Tillering';

  @override
  String get stage_panicle => 'Panicle initiation';

  @override
  String get crop_tomato => 'Tomato';

  @override
  String get crop_green_gram => 'Green Gram';

  @override
  String get crop_black_gram => 'Black Gram';

  @override
  String get crop_maize => 'Maize';

  @override
  String get crop_rice => 'Rice';

  @override
  String get crop_wheat => 'Wheat';

  @override
  String get crop_cotton => 'Cotton';

  @override
  String get crop_chilli => 'Chilli';

  @override
  String get crop_onion => 'Onion';

  @override
  String get crop_other => 'Other';

  @override
  String unit_acre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acres',
      one: 'acre',
    );
    return '$_temp0';
  }

  @override
  String unit_hectare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hectares',
      one: 'hectare',
    );
    return '$_temp0';
  }

  @override
  String unit_cent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cents',
      one: 'cent',
    );
    return '$_temp0';
  }

  @override
  String get severity_high => 'High';

  @override
  String get severity_medium => 'Medium';

  @override
  String get severity_low => 'Low';

  @override
  String get err_timeout =>
      'Request timed out. Please check your connection and retry.';

  @override
  String get err_network =>
      'Could not reach the server. Please check your internet connection.';

  @override
  String get err_rate_limit => 'AI is busy, please try again in a moment.';

  @override
  String get err_ai_failed => 'AI service failed to respond. Please try again.';

  @override
  String get err_missing_api_url =>
      'Server URL is not configured in this build.';

  @override
  String get err_generic => 'Something went wrong. Please retry.';

  @override
  String irr_reason_missing_inputs(String missing) {
    return 'Missing required inputs: $missing.';
  }

  @override
  String irr_reason_rain_covers_need(
    String rainMm,
    String crop,
    String needMm,
  ) {
    return 'Recent/forecast rain ($rainMm mm effective) covers today\'s $crop water need ($needMm mm).';
  }

  @override
  String irr_reason_moderate_deficit(String crop, String stage) {
    return 'Moderate water deficit for $crop ($stage); plan irrigation within 24 hours.';
  }

  @override
  String irr_reason_today_deficit(String et0Mm, String crop, String stage) {
    return 'Modelled ET0 ($et0Mm mm) exceeds effective rain; irrigate $crop ($stage) today.';
  }

  @override
  String get treatment_translation_pending => 'Translation pending review';

  @override
  String get treatment_english_only => 'English only';
}
