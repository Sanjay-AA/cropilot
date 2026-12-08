// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'CROPILOT';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navCropDoctor => 'பயிர் மருத்துவர்';

  @override
  String get navFarmBrain => 'பண்ணை அறிவு';

  @override
  String get navMyFarm => 'என் பண்ணை';

  @override
  String get retry => 'மீண்டும் முயற்சி';

  @override
  String get cancel => 'ரத்து செய்';

  @override
  String get save => 'சேமி';

  @override
  String get continueBtn => 'தொடரவும்';

  @override
  String get comingSoon => 'விரைவில் வருகிறது';

  @override
  String get loading => 'ஏற்றுகிறது...';

  @override
  String get languagePickerTitle => 'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get languagePickerSubtitle =>
      'இதை பின்னர் அமைப்புகளில் மாற்றலாம்\nYou can change this later in Settings\nआप इसे बाद में सेटिंग्स में बदल सकते हैं';

  @override
  String get langEnglish => 'English';

  @override
  String get langTamil => 'தமிழ்';

  @override
  String get langHindi => 'हिन्दी';

  @override
  String get settingsTitle => 'அமைப்புகள்';

  @override
  String get settingsLanguageSection => 'மொழி';

  @override
  String get settingsAppearanceSection => 'தோற்றம்';

  @override
  String get themeSystem => 'கணினி இயல்புநிலை';

  @override
  String get themeLight => 'வெளிச்சம்';

  @override
  String get themeDark => 'இருள்';

  @override
  String get settingsVoiceSection => 'குரல்';

  @override
  String get settingsReadRepliesAloud => 'பதில்களை உரக்கப் படி';

  @override
  String get settingsReadRepliesSubtitle =>
      'பண்ணை அறிவு பதில்களை தானாகப் பேசவும்';

  @override
  String get settingsVoiceLanguage => 'குரல் மொழி';

  @override
  String get settingsVoiceFollowApp => 'பயன்பாட்டு மொழியைப் பின்பற்றும்';

  @override
  String get settingsNotificationsSection => 'அறிவிப்புகள்';

  @override
  String get settingsWeatherAlerts => 'வானிலை எச்சரிக்கைகள்';

  @override
  String get settingsWeatherAlertsSubtitle =>
      'புயல், வெப்பம் மற்றும் மழை எச்சரிக்கைகளைப் பார்க்கவும்';

  @override
  String get settingsAboutSection => 'பற்றி';

  @override
  String get settingsAppVersion => 'பயன்பாட்டு பதிப்பு';

  @override
  String get settingsPrivacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get settingsPrivacyPlaceholder =>
      'தனியுரிமைக் கொள்கை cropilot.in/privacy இல் திறக்கும்';

  @override
  String get settingsExitDemo => 'டெமோ பயன்முறையிலிருந்து வெளியேறு';

  @override
  String get settingsAccountSection => 'கணக்கு';

  @override
  String get settingsSignedInAs => 'உள்நுழைந்த மின்னஞ்சல்';

  @override
  String get settingsDemoAccount => 'டெமோ விவசாயி கணக்கு';

  @override
  String get settingsLogOut => 'வெளியேறு';

  @override
  String get settingsDebugSection => 'சோதனைக் கருவிகள்';

  @override
  String get settingsPseudoLanguage => 'சூடோ-மொழி (நிரம்பி வழியும் சோதனை)';

  @override
  String get settingsPseudoLanguageSubtitle =>
      'எழுத்துகளை [அடைப்புக்குறியில்] 40% நீளமாகக் காட்டும்';

  @override
  String get loginTitle => 'மீண்டும் வருக';

  @override
  String get loginSubtitle =>
      'உங்கள் பண்ணை, வானிலை மற்றும் வேளாண் ஆலோசனைகளைப் பெற உள்நுழையவும்';

  @override
  String get loginEmailLabel => 'மின்னஞ்சல்';

  @override
  String get loginPasswordLabel => 'கடவுச்சொல்';

  @override
  String get loginButton => 'உள்நுழைக';

  @override
  String get loginTryDemo => 'டெமோ பயன்முறையை முயற்சிக்கவும்';

  @override
  String get loginNoAccount => 'கணக்கு இல்லையா? பதிவு செய்க';

  @override
  String get signupTitle => 'கணக்கை உருவாக்கு';

  @override
  String get signupSubtitle =>
      'தனிப்பயன் பயிர் மற்றும் நீர்ப்பாசன ஆலோசனைகளைப் பெற இணையுங்கள்';

  @override
  String get signupButton => 'கணக்கை உருவாக்கு';

  @override
  String get signupHasAccount => 'ஏற்கனவே கணக்கு உள்ளதா? உள்நுழைக';

  @override
  String homeGreetingMorning(String name) {
    return 'காலை வணக்கம், $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'மதிய வணக்கம், $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'மாலை வணக்கம், $name';
  }

  @override
  String get homeGreetingFarmer => 'விவசாயி';

  @override
  String get homeWeatherError => 'வானிலையை ஏற்ற முடியவில்லை.';

  @override
  String get homeQuickActions => 'விரைவு செயல்கள்';

  @override
  String get homeActionScanLeaf => 'இலை ஸ்கேன்';

  @override
  String get homeActionAskAi => 'பண்ணை அறிவு';

  @override
  String get homeActionLogWater => 'நீர் பதிவு';

  @override
  String get homeActionMyPlots => 'என் நிலங்கள்';

  @override
  String get homeSetLocationTitle => 'பண்ணை இருப்பிடத்தை அமைக்கவும்';

  @override
  String get homeSetLocationBody =>
      'நேரடி உள்ளூர் வானிலை மற்றும் தெளிப்பு நேரங்களைப் பெற பண்ணை ஆயத்தொலைவுகளைச் சேர்க்கவும்.';

  @override
  String get homeUpdateFarm => 'பண்ணையைப் புதுப்பிக்கவும்';

  @override
  String get homeClimateShield => 'காலநிலை கவசம்';

  @override
  String get homeNeuroIrrigation => 'நியூரோ நீர்ப்பாசனம்';

  @override
  String get homeViewForecast => '7-நாள் வானிலை';

  @override
  String get myFarmTitle => 'என் பண்ணை';

  @override
  String get myFarmError =>
      'உங்கள் பண்ணை தரவை ஏற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get myFarmEmptyTitle => 'இன்னும் பண்ணை பதிவு செய்யப்படவில்லை';

  @override
  String get myFarmEmptyBody =>
      'வானிலை, நீர்ப்பாசனம் மற்றும் AI ஆலோசனைகளைப் பெற உங்கள் பண்ணையைப் பதிவு செய்யவும்.';

  @override
  String get myFarmAddFarm => 'உங்கள் பண்ணையைச் சேர்க்கவும்';

  @override
  String get myFarmAddPlot => 'நிலம் சேர்க்கவும்';

  @override
  String get myFarmEditFarm => 'பண்ணையைத் திருத்து';

  @override
  String myFarmPlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நிலங்கள்',
      one: '1 நிலம்',
      zero: 'நிலங்கள் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String myFarmAreaLabel(String area, String unit) {
    return '$area $unit';
  }

  @override
  String get cropDoctorTitle => 'பயிர் மருத்துவர்';

  @override
  String get cropDoctorSubtitle =>
      'AI அறிகுறி பகுப்பாய்விற்கு இலைப் புகைப்படத்தை எடுக்கவும்';

  @override
  String get cropDoctorTakePhoto => 'புகைப்படம் எடு';

  @override
  String get cropDoctorUploadGallery => 'கேலரியிலிருந்து பதிவேற்று';

  @override
  String get cropDoctorRecentScans => 'சமீபத்திய ஆய்வுகள்';

  @override
  String get cropDoctorError => 'சமீபத்திய ஆய்வுகளை ஏற்ற முடியவில்லை.';

  @override
  String get cropDoctorEmpty =>
      'இன்னும் இலை ஆய்வுகள் இல்லை. தொடங்க ஒரு இலையை ஸ்கேன் செய்யவும்.';

  @override
  String get cropDoctorDisclaimer =>
      'AI பரிந்துரை, உறுதிப்படுத்தப்பட்ட நோயறிதல் அல்ல';

  @override
  String get cropDoctorScanAnother => 'மற்றொரு இலையை ஸ்கேன் செய்';

  @override
  String get farmBrainTitle => 'பண்ணை அறிவு AI';

  @override
  String get farmBrainError => 'பண்ணை அறிவு உரையாடலை ஏற்ற முடியவில்லை.';

  @override
  String get farmBrainWelcomeTitle => 'வணக்கம், விவசாயி!';

  @override
  String get farmBrainWelcomeSubtitle =>
      'இன்று நான் உங்களுக்கு எப்படி உதவ முடியும்?';

  @override
  String get farmBrainWelcomeHint =>
      'புத்திசாலித்தனமான விவசாய முடிவுகளுக்கான உங்கள் துணை.';

  @override
  String get farmBrainSuggestionsTitle => 'நீங்கள் கேட்கக்கூடியவை';

  @override
  String get farmBrainInputHint => 'பண்ணை அறிவு AI-யிடம் எதையும் கேளுங்கள்...';

  @override
  String get farmBrainContinueHint => 'உங்கள் உரையாடலைத் தொடரவும்...';

  @override
  String get farmBrainNewChat => 'புதியது';

  @override
  String get farmBrainNoFarmContext => 'இன்னும் பண்ணை பதிவு செய்யப்படவில்லை';

  @override
  String farmBrainContextSummary(String farmName, int plotCount) {
    String _temp0 = intl.Intl.pluralLogic(
      plotCount,
      locale: localeName,
      other: '$plotCount நிலங்கள்',
      one: '1 நிலம்',
      zero: 'நிலங்கள் இல்லை',
    );
    return '$farmName · $_temp0';
  }

  @override
  String get irrigationTitle => 'நியூரோ நீர்ப்பாசனம்';

  @override
  String get irrigationNoLogs => 'நீர்ப்பாசனம் எதுவும் பதிவு செய்யப்படவில்லை';

  @override
  String get irrigationModelEstimate => 'மாதிரி மதிப்பீடு';

  @override
  String get weatherHumidity => 'ஈரப்பதம்';

  @override
  String get weatherWind => 'காற்று';

  @override
  String get weatherRain => 'மழை';

  @override
  String get weatherAqi => 'காற்று தரம்';

  @override
  String get weatherCloud => 'மேகம்';

  @override
  String get missingConfigMessage =>
      'கட்டமைப்பு இல்லை. தேவையான --dart-define அளவுருக்களுடன் இயக்கவும்.';

  @override
  String get auth_login_welcome => 'CROPILOT-க்கு வரவேற்கிறோம்';

  @override
  String get auth_email_hint => 'farmer@example.com';

  @override
  String get auth_email_invalid => 'சரியான மின்னஞ்சலை உள்ளிடவும்';

  @override
  String get auth_password_hint => 'உங்கள் கடவுச்சொல்லை உள்ளிடவும்';

  @override
  String get auth_password_min => 'குறைந்தபட்சம் 6 எழுத்துகள்';

  @override
  String get auth_password_too_short =>
      'கடவுச்சொல் குறைந்தது 6 எழுத்துகள் இருக்க வேண்டும்';

  @override
  String get auth_full_name_label => 'முழு பெயர்';

  @override
  String get auth_full_name_hint => 'உங்கள் பெயரை உள்ளிடவும்';

  @override
  String get auth_sign_in_btn => 'உள்நுழைக';

  @override
  String get auth_sign_up_btn => 'பதிவு செய்க';

  @override
  String get auth_already_account => 'ஏற்கனவே கணக்கு உள்ளதா?';

  @override
  String get auth_no_account => 'கணக்கு இல்லையா?';

  @override
  String get demo_banner_text =>
      'டெமோ பயன்முறை. மாதிரி தரவு, உண்மையான சென்சார்கள் அல்ல';

  @override
  String get demo_reset => 'டெமோவை மீட்டமை';

  @override
  String get demo_exit => 'டெமோ வெளியேறு';

  @override
  String get demo_scenario_dry => 'வறண்ட காலம்';

  @override
  String get demo_scenario_rainy => 'மழை வாரம்';

  @override
  String get demo_scenario_normal => 'சாதாரண நிலை';

  @override
  String get home_notifications_tooltip => 'அறிவிப்புகள்';

  @override
  String get home_set_location_desc =>
      'நேரடி வானிலை மற்றும் முன்னறிவிப்பைப் பார்க்க உங்கள் பண்ணை இருப்பிடத்தைச் சேமிக்கவும்.';

  @override
  String home_weather_unavailable_reason(String reason) {
    return 'வானிலை கிடைக்கவில்லை ($reason). மீண்டும் முயற்சிக்க கீழே இழுக்கவும்.';
  }

  @override
  String get home_weather_unavailable_generic =>
      'வானிலை தரவு இப்போது கிடைக்கவில்லை. மீண்டும் முயற்சிக்க கீழே இழுக்கவும்.';

  @override
  String home_updated_at(String time) {
    return 'புதுப்பிப்பு $time';
  }

  @override
  String get home_not_yet_updated => 'இன்னும் புதுப்பிக்கப்படவில்லை';

  @override
  String get home_open_climate_shield => 'Climate Shield திற';

  @override
  String get home_open_neuro_irrigation => 'NeuroIrrigation திற';

  @override
  String get home_neuro_subtitle =>
      'மாதிரி மதிப்பீடு மற்றும் நீர்ப்பாசன பதிவுகள்';

  @override
  String get weather_temperature => 'வெப்பநிலை';

  @override
  String get weather_rainfall => 'மழை';

  @override
  String get weather_wind_speed => 'காற்றின் வேகம்';

  @override
  String get weather_aqi_full => 'காற்றின் தர குறியீடு';

  @override
  String get weather_cloud_cover => 'மேக மூட்டம்';

  @override
  String get climate_shield_title => 'Climate Shield · வானிலை கவசம்';

  @override
  String get climate_hourly_forecast => 'மணி நேர வானிலை';

  @override
  String get climate_next_5h => 'அடுத்த 5 மணி நேரம்';

  @override
  String get climate_weather_alerts => 'வானிலை எச்சரிக்கைகள்';

  @override
  String get climate_no_alerts => 'தற்போது வானிலை எச்சரிக்கைகள் இல்லை.';

  @override
  String get climate_dismiss => 'நீக்கு';

  @override
  String get climate_full_forecast => 'முழு வானிலை முன்னறிவிப்பு';

  @override
  String get notifications_title => 'அறிவிப்புகள்';

  @override
  String get notifications_subtitle => 'பண்ணை வானிலை எச்சரிக்கைகள்';

  @override
  String get crop_doctor_subtitle_short => 'AI பயிர் நல ஆய்வு';

  @override
  String get crop_doctor_select_crop => 'பயிரைத் தேர்ந்தெடுக்கவும்';

  @override
  String get crop_doctor_select_crop_hint =>
      'நீங்கள் ஆய்வு செய்ய விரும்பும் பயிரைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get crop_doctor_scan_card_title => 'இலையை ஸ்கேன் செய்யவும்';

  @override
  String get crop_doctor_camera_btn => 'கேமரா · புகைப்படம் எடு';

  @override
  String get crop_doctor_gallery_btn => 'கேலரி · படம் பதிவேற்று';

  @override
  String get crop_doctor_no_scans_title => 'இன்னும் ஆய்வுகள் இல்லை';

  @override
  String get scan_result_title => 'இலை ஆய்வு முடிவு';

  @override
  String get scan_visible_symptoms => 'தெரியும் அறிகுறிகள்';

  @override
  String get scan_possible_issues => 'சாத்தியமான பிரச்சனைகள்';

  @override
  String get scan_general_care_tips => 'பொதுவான பராமரிப்பு குறிப்புகள்';

  @override
  String get scan_ask_farmbrain => 'இந்த ஸ்கேன் பற்றி FarmBrain-இடம் கேள்';

  @override
  String get scan_treatment_options => 'சிகிச்சை விருப்பங்கள்';

  @override
  String get scan_pending_review_banner =>
      'குறிப்பு வழிகாட்டல், நிபுணர் மதிப்பாய்வு நிலுவையில்';

  @override
  String scan_usage_label(String amount) {
    return 'அளவு: $amount';
  }

  @override
  String scan_frequency_label(String freq) {
    return 'இடைவெளி: $freq';
  }

  @override
  String scan_phi_label(String phi) {
    return 'அறுவடைக்கு முன் இடைவெளி: $phi';
  }

  @override
  String get farmbrain_reload_tooltip => 'பழைய உரையாடலை ஏற்று';

  @override
  String farmbrain_powered_by(String context) {
    return 'Gemini மூலம் · $context';
  }

  @override
  String get farmbrain_request_failed => 'கோரிக்கை தோல்வியடைந்தது.';

  @override
  String get farmbrain_read_aloud_tooltip => 'உரக்கப் படி';

  @override
  String get farmbrain_chip_latest_scan => 'சமீபத்திய ஸ்கேன்';

  @override
  String get farmbrain_chip_spray_safety => 'தெளிப்பு பாதுகாப்பு';

  @override
  String get farmbrain_chip_irrigation => 'நீர்ப்பாசனம்';

  @override
  String get farmbrain_chip_soil_care => 'மண் பராமரிப்பு';

  @override
  String get farmbrain_chip_crop_health => 'பயிர் நலம்';

  @override
  String get farmbrain_chip_pest_prevention => 'பூச்சி தடுப்பு';

  @override
  String get my_farm_subtitle => 'பண்ணை மேலாண்மை';

  @override
  String get my_farm_sign_out => 'வெளியேறு';

  @override
  String get my_farm_your_farm => 'உங்கள் பண்ணை';

  @override
  String get my_farm_registered => 'பதிவு செய்யப்பட்டது';

  @override
  String get my_farm_edit_details => 'பண்ணை விவரங்களைத் திருத்து →';

  @override
  String get my_farm_field_monitoring => 'வயல் கண்காணிப்பு';

  @override
  String get my_farm_no_sensors => 'சென்சார்கள் இல்லை';

  @override
  String my_farm_no_sensors_note(String plotName) {
    return '$plotName-க்கு சென்சார்கள் இணைக்கப்படவில்லை. சரிபார்க்கப்பட்ட தரவு இருக்கும்போது மட்டுமே அளவுகள் தோன்றும்.';
  }

  @override
  String get my_farm_your_plots => 'உங்கள் நிலங்கள்';

  @override
  String get my_farm_no_plots_yet => 'இன்னும் நிலங்கள் சேர்க்கப்படவில்லை';

  @override
  String get my_farm_no_plots_desc =>
      'பயிர், பரப்பளவு, வளர்ச்சி நிலை மற்றும் விதைப்பு தேதியைக் கண்காணிக்க முதல் நிலத்தைச் சேர்க்கவும்.';

  @override
  String get my_farm_add_first_plot => 'முதல் நிலத்தைச் சேர்';

  @override
  String get my_farm_location_not_set => 'இருப்பிடம் அமைக்கப்படவில்லை';

  @override
  String get my_farm_area_not_set => 'பரப்பளவு அமைக்கப்படவில்லை';

  @override
  String get farm_reg_edit_title => 'பண்ணையைத் திருத்து';

  @override
  String get farm_reg_new_title => 'உங்கள் பண்ணையைப் பதிவு செய்க';

  @override
  String get farm_reg_step => 'படி 1 / 2';

  @override
  String get farm_reg_details => 'பண்ணை விவரங்கள்';

  @override
  String get farm_reg_name_label => 'பண்ணையின் பெயர் *';

  @override
  String get farm_reg_name_hint => 'எ.கா., பசுமைப் பண்ணை';

  @override
  String get farm_reg_location_label =>
      'பண்ணை இடம் (ஆயத்தொலைவு அமைக்க தேடவும்)';

  @override
  String get farm_reg_location_hint => 'எ.கா., ஈரோடு அல்லது சேலம்';

  @override
  String get farm_reg_search_btn => 'தேடு';

  @override
  String get farm_reg_type_label => 'பண்ணை வகை';

  @override
  String get farm_reg_area_label => 'மொத்த பண்ணை பரப்பளவு';

  @override
  String get farm_reg_area_hint => 'எ.கா., 4.5';

  @override
  String get farm_reg_area_invalid => 'நேர்மறை எண்ணை உள்ளிடவும்';

  @override
  String get farm_reg_unit_label => 'பரப்பளவு அலகு';

  @override
  String get farm_reg_save_btn => 'மாற்றங்களைச் சேமி';

  @override
  String get farm_reg_continue_btn => 'நிலம் சேர்க்க தொடரவும் →';

  @override
  String get add_plot_edit_title => 'நிலத்தைத் திருத்து';

  @override
  String get add_plot_new_title => 'புதிய நிலம் சேர்க்கவும்';

  @override
  String get add_plot_step => 'படி 2 / 2';

  @override
  String get add_plot_details => 'நில விவரங்கள்';

  @override
  String get add_plot_name_label => 'நிலத்தின் பெயர் *';

  @override
  String get add_plot_name_hint => 'எ.கா., வடக்கு நிலம் / பகுதி A';

  @override
  String get add_plot_area_label => 'நிலப் பரப்பளவு *';

  @override
  String get add_plot_area_hint => 'எ.கா., 2.0';

  @override
  String get add_plot_area_invalid => 'சரியான பரப்பளவை உள்ளிடவும்';

  @override
  String get add_plot_unit_label => 'பரப்பளவு அலகு *';

  @override
  String get add_plot_growing_label => 'என்ன பயிர் செய்கிறீர்கள்?';

  @override
  String get add_plot_crop_details => 'பயிர் விவரங்கள்';

  @override
  String get add_plot_stage_label => 'வளர்ச்சி நிலை *';

  @override
  String get add_plot_sowing_label => 'விதைப்பு தேதி (YYYY-MM-DD)';

  @override
  String get add_plot_sowing_hint => 'விதைப்பு தேதியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get add_plot_save_btn => 'மாற்றங்களைச் சேமி';

  @override
  String get add_plot_create_btn => 'சேமித்து நிலத்தை உருவாக்கு';

  @override
  String get plot_details_title => 'நில விவரங்கள்';

  @override
  String get plot_details_not_found => 'நிலம் கிடைக்கவில்லை.';

  @override
  String get plot_details_delete_title => 'நிலத்தை நீக்கவா?';

  @override
  String plot_details_delete_body(String name) {
    return '$name-ஐ நிச்சயமாக நீக்க விரும்புகிறீர்களா?';
  }

  @override
  String get plot_details_delete_btn => 'நீக்கு';

  @override
  String get plot_details_deleting => 'நீக்குகிறது...';

  @override
  String get plot_details_delete_plot_btn => 'நிலத்தை நீக்கு';

  @override
  String get plot_details_sown_label => 'விதைப்பு';

  @override
  String get plot_details_area_label => 'பரப்பு';

  @override
  String get plot_details_stage_label => 'நிலை';

  @override
  String get plot_details_env_readings => 'சூழல் அளவுகள்';

  @override
  String get activity_history_title => 'செயல்பாட்டு வரலாறு';

  @override
  String get irrigation_soil_moisture => 'மண் ஈரப்பதம்';

  @override
  String get irrigation_water_today => 'இன்றைய நீர்';

  @override
  String get irrigation_last_irrigation => 'கடைசி நீர்ப்பாசனம்';

  @override
  String get irrigation_schedule_tile => 'நீர்ப்பாசன\nஅட்டவணை';

  @override
  String get irrigation_zone_tile => 'பகுதி\nகட்டுப்பாடு';

  @override
  String get irrigation_usage_tile => 'நீர்\nபயன்பாடு';

  @override
  String get irrigation_settings_tile => 'நீர்ப்பாசன\nஅமைப்புகள்';

  @override
  String get irrigation_log_btn => 'நீர்ப்பாசனத்தைப் பதிவு செய்';

  @override
  String get irrigation_recommendation => 'நீர்ப்பாசனப் பரிந்துரை';

  @override
  String get irrigation_moisture_trend => 'ஈரப்பதப் போக்கு (7 நாட்கள்)';

  @override
  String get irrigation_no_trend => 'மாதிரி ஈரப்பதப் போக்கு கிடைக்கவில்லை.';

  @override
  String get irrigation_plot_label => 'நிலம்';

  @override
  String get irrigation_litres_label => 'லிட்டர் (விருப்பம்)';

  @override
  String get irrigation_minutes_label => 'நிமிடங்கள் (விருப்பம்)';

  @override
  String get irrigation_method_label => 'முறை';

  @override
  String get irrigation_note_label => 'குறிப்பு (விருப்பம்)';

  @override
  String get irrigation_saving => 'சேமிக்கிறது...';

  @override
  String get irrigation_save_log => 'நீர்ப்பாசனப் பதிவைச் சேமி';

  @override
  String get irrigation_schedule_title => 'நீர்ப்பாசன அட்டவணை';

  @override
  String get irrigation_new_reminder => 'புதிய நினைவூட்டல்';

  @override
  String get irrigation_reminder_title => 'தலைப்பு';

  @override
  String get irrigation_reminder_time => 'நேரம் (HH:MM)';

  @override
  String get irrigation_no_reminders =>
      'இன்னும் நீர்ப்பாசன நினைவூட்டல்கள் இல்லை. உருவாக்க + ஐத் தட்டவும்.';

  @override
  String get irrigation_zone_control => 'பகுதி கட்டுப்பாடு';

  @override
  String get irrigation_no_farm_plots =>
      'இந்தப் பண்ணைக்கு இன்னும் நிலங்கள் பதிவு செய்யப்படவில்லை.';

  @override
  String get irrigation_water_usage => 'நீர் பயன்பாடு';

  @override
  String get irrigation_today_log => 'இன்று (உங்கள் பதிவு)';

  @override
  String get irrigation_last_7d_log => 'கடந்த 7 நாட்கள் (உங்கள் பதிவு)';

  @override
  String get irrigation_no_logs_yet =>
      'இன்னும் நீர்ப்பாசனம் பதிவு செய்யப்படவில்லை.';

  @override
  String get irrigation_settings_title => 'நீர்ப்பாசன அமைப்புகள்';

  @override
  String get irrigation_soil_type => 'மண் வகை';

  @override
  String get irrigation_method => 'நீர்ப்பாசன முறை';

  @override
  String get irrigation_flow_rate =>
      'நீர் ஓட்டம் (நிமிடத்திற்கு லிட்டர், விருப்பம்)';

  @override
  String get irrigation_save_settings => 'அமைப்புகளைச் சேமி';

  @override
  String get cond_clear_sky => 'தெளிவான வானம்';

  @override
  String get cond_partly_cloudy => 'பகுதி மேகமூட்டம்';

  @override
  String get cond_overcast => 'மேகமூட்டம்';

  @override
  String get cond_foggy => 'பனிமூட்டம்';

  @override
  String get cond_drizzle => 'தூறல்';

  @override
  String get cond_rain => 'மழை';

  @override
  String get cond_thunderstorm => 'இடியுடன் மழை';

  @override
  String get cond_snow => 'பனி';

  @override
  String get cond_mixed => 'கலப்பு வானிலை';

  @override
  String get cond_unavailable => 'கிடைக்கவில்லை';

  @override
  String get src_live => 'நேரடி';

  @override
  String get src_cached => 'சேமித்த தரவு';

  @override
  String get src_stale_cached => 'பழையது · சேமித்த தரவு';

  @override
  String get src_demo => 'டெமோ';

  @override
  String get src_unavailable => 'கிடைக்கவில்லை';

  @override
  String get irr_status_today => 'இன்று தண்ணீர் பாய்ச்சவும்';

  @override
  String get irr_status_within_24h => '24 மணி நேரத்திற்குள்';

  @override
  String get irr_status_not_needed => 'தேவையில்லை';

  @override
  String get irr_status_insufficient => 'போதுமான தரவு இல்லை';

  @override
  String get stage_seedling => 'நாற்று நிலை';

  @override
  String get stage_vegetative => 'வளர்ச்சி நிலை';

  @override
  String get stage_flowering => 'பூக்கும் நிலை';

  @override
  String get stage_fruiting => 'காய்க்கும் நிலை';

  @override
  String get stage_harvest => 'அறுவடை நிலை';

  @override
  String get stage_tillering => 'தூர் கட்டும் நிலை';

  @override
  String get stage_panicle => 'கதிர் பிடிக்கும் நிலை';

  @override
  String get crop_tomato => 'தக்காளி';

  @override
  String get crop_green_gram => 'பாசிப்பயறு';

  @override
  String get crop_black_gram => 'உளுந்து';

  @override
  String get crop_maize => 'மக்காச்சோளம்';

  @override
  String get crop_rice => 'நெல்';

  @override
  String get crop_wheat => 'கோதுமை';

  @override
  String get crop_cotton => 'பருத்தி';

  @override
  String get crop_chilli => 'மிளகாய்';

  @override
  String get crop_onion => 'வெங்காயம்';

  @override
  String get crop_other => 'மற்றவை';

  @override
  String unit_acre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ஏக்கர்',
      one: 'ஏக்கர்',
    );
    return '$_temp0';
  }

  @override
  String unit_hectare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ஹெக்டேர்',
      one: 'ஹெக்டேர்',
    );
    return '$_temp0';
  }

  @override
  String unit_cent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'சென்ட்',
      one: 'சென்ட்',
    );
    return '$_temp0';
  }

  @override
  String get severity_high => 'அதிகம்';

  @override
  String get severity_medium => 'நடுத்தரம்';

  @override
  String get severity_low => 'குறைவு';

  @override
  String get err_timeout =>
      'நேரம் முடிந்தது. இணையத்தைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get err_network =>
      'சர்வரை அடைய முடியவில்லை. இணைய இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String get err_rate_limit =>
      'AI இப்போது பிஸியாக உள்ளது, சிறிது நேரம் கழித்து முயற்சிக்கவும்.';

  @override
  String get err_ai_failed =>
      'AI பதிலளிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get err_missing_api_url =>
      'இந்தப் பதிப்பில் சர்வர் முகவரி அமைக்கப்படவில்லை.';

  @override
  String get err_generic => 'ஏதோ தவறு நடந்தது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String irr_reason_missing_inputs(String missing) {
    return 'தேவையான விவரங்கள் இல்லை: $missing.';
  }

  @override
  String irr_reason_rain_covers_need(
    String rainMm,
    String crop,
    String needMm,
  ) {
    return 'சமீபத்திய/எதிர்பார்க்கப்படும் மழை ($rainMm mm) இன்றைய $crop நீர் தேவையை ($needMm mm) பூர்த்தி செய்கிறது.';
  }

  @override
  String irr_reason_moderate_deficit(String crop, String stage) {
    return '$crop ($stage) பயிருக்கு மிதமான நீர் பற்றாக்குறை; 24 மணி நேரத்தில் தண்ணீர் பாய்ச்சத் திட்டமிடவும்.';
  }

  @override
  String irr_reason_today_deficit(String et0Mm, String crop, String stage) {
    return 'மாதிரி ஆவியாதல் ($et0Mm mm) மழையை விட அதிகம்; இன்று $crop ($stage) பயிருக்கு தண்ணீர் பாய்ச்சவும்.';
  }

  @override
  String get treatment_translation_pending =>
      'மொழிபெயர்ப்பு மதிப்பாய்வு நிலுவையில்';

  @override
  String get treatment_english_only => 'ஆங்கிலத்தில் மட்டும்';
}
