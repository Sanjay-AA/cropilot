// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'CROPILOT';

  @override
  String get navHome => 'होम';

  @override
  String get navCropDoctor => 'क्रॉप डॉक्टर';

  @override
  String get navFarmBrain => 'फार्मब्रेन';

  @override
  String get navMyFarm => 'मेरा खेत';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सहेजें';

  @override
  String get continueBtn => 'आगे बढ़ें';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get loading => 'लोड हो रहा है...';

  @override
  String get languagePickerTitle => 'अपनी भाषा चुनें';

  @override
  String get languagePickerSubtitle =>
      'आप इसे बाद में सेटिंग्स में बदल सकते हैं\nYou can change this later in Settings\nஇதை பின்னர் அமைப்புகளில் மாற்றலாம்';

  @override
  String get langEnglish => 'English';

  @override
  String get langTamil => 'தமிழ்';

  @override
  String get langHindi => 'हिन्दी';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsLanguageSection => 'भाषा';

  @override
  String get settingsAppearanceSection => 'दिखावट';

  @override
  String get themeSystem => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get settingsVoiceSection => 'आवाज़';

  @override
  String get settingsReadRepliesAloud => 'जवाब ज़ोर से पढ़ें';

  @override
  String get settingsReadRepliesSubtitle => 'फार्मब्रेन के जवाब अपने आप बोलें';

  @override
  String get settingsVoiceLanguage => 'आवाज़ की भाषा';

  @override
  String get settingsVoiceFollowApp => 'ऐप की भाषा के अनुसार';

  @override
  String get settingsNotificationsSection => 'सूचनाएं';

  @override
  String get settingsWeatherAlerts => 'मौसम अलर्ट';

  @override
  String get settingsWeatherAlertsSubtitle =>
      'सक्रिय तूफ़ान, गर्मी और बारिश अलर्ट देखें';

  @override
  String get settingsAboutSection => 'जानकारी';

  @override
  String get settingsAppVersion => 'ऐप संस्करण';

  @override
  String get settingsPrivacyPolicy => 'गोपनीयता नीति';

  @override
  String get settingsPrivacyPlaceholder =>
      'गोपनीयता नीति cropilot.in/privacy पर खुलेगी';

  @override
  String get settingsExitDemo => 'डेमो मोड से बाहर निकलें';

  @override
  String get settingsAccountSection => 'खाता';

  @override
  String get settingsSignedInAs => 'साइन-इन ईमेल';

  @override
  String get settingsDemoAccount => 'डेमो किसान खाता';

  @override
  String get settingsLogOut => 'लॉग आउट';

  @override
  String get settingsDebugSection => 'डेवलपर और परीक्षण';

  @override
  String get settingsPseudoLanguage => 'स्यूडो-भाषा (ओवरफ़्लो जांच)';

  @override
  String get settingsPseudoLanguageSubtitle =>
      'सभी शब्दों को [ब्रैकेट] में 40% लंबा दिखाएं';

  @override
  String get loginTitle => 'वापस स्वागत है';

  @override
  String get loginSubtitle =>
      'अपने खेत, मौसम अलर्ट और कृषि सलाह के लिए साइन इन करें';

  @override
  String get loginEmailLabel => 'ईमेल';

  @override
  String get loginPasswordLabel => 'पासवर्ड';

  @override
  String get loginButton => 'साइन इन करें';

  @override
  String get loginTryDemo => 'डेमो मोड आज़माएं';

  @override
  String get loginNoAccount => 'खाता नहीं है? साइन अप करें';

  @override
  String get signupTitle => 'खाता बनाएं';

  @override
  String get signupSubtitle =>
      'फसल और सिंचाई की व्यक्तिगत सलाह पाने के लिए जुड़ें';

  @override
  String get signupButton => 'खाता बनाएं';

  @override
  String get signupHasAccount => 'पहले से खाता है? साइन इन करें';

  @override
  String homeGreetingMorning(String name) {
    return 'सुप्रभात, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'शुभ संध्या, $name';
  }

  @override
  String get homeGreetingFarmer => 'किसान';

  @override
  String get homeWeatherError => 'मौसम लोड नहीं हो सका।';

  @override
  String get homeQuickActions => 'त्वरित कार्य';

  @override
  String get homeActionScanLeaf => 'पत्ती स्कैन';

  @override
  String get homeActionAskAi => 'फार्मब्रेन पूछें';

  @override
  String get homeActionLogWater => 'पानी दर्ज करें';

  @override
  String get homeActionMyPlots => 'मेरे प्लॉट';

  @override
  String get homeSetLocationTitle => 'खेत की लोकेशन सेट करें';

  @override
  String get homeSetLocationBody =>
      'लाइव स्थानीय मौसम और छिड़काव समय देखने के लिए खेत के निर्देशांक जोड़ें।';

  @override
  String get homeUpdateFarm => 'खेत अपडेट करें';

  @override
  String get homeClimateShield => 'क्लाइमेट शील्ड';

  @override
  String get homeNeuroIrrigation => 'न्यूरोसिंचाई';

  @override
  String get homeViewForecast => '7-दिन का पूर्वानुमान';

  @override
  String get myFarmTitle => 'मेरा खेत';

  @override
  String get myFarmError =>
      'आपके खेत का डेटा लोड नहीं हो सका। कृपया पुनः प्रयास करें।';

  @override
  String get myFarmEmptyTitle => 'अभी कोई खेत पंजीकृत नहीं है';

  @override
  String get myFarmEmptyBody =>
      'मौसम, सिंचाई और AI सलाह पाने के लिए अपना खेत पंजीकृत करें।';

  @override
  String get myFarmAddFarm => 'अपना खेत जोड़ें';

  @override
  String get myFarmAddPlot => 'प्लॉट जोड़ें';

  @override
  String get myFarmEditFarm => 'खेत संपादित करें';

  @override
  String myFarmPlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्लॉट',
      one: '1 प्लॉट',
      zero: 'कोई प्लॉट नहीं',
    );
    return '$_temp0';
  }

  @override
  String myFarmAreaLabel(String area, String unit) {
    return '$area $unit';
  }

  @override
  String get cropDoctorTitle => 'क्रॉप डॉक्टर';

  @override
  String get cropDoctorSubtitle =>
      'AI लक्षण विश्लेषण के लिए पत्ती की फोटो लें या अपलोड करें';

  @override
  String get cropDoctorTakePhoto => 'फोटो लें';

  @override
  String get cropDoctorUploadGallery => 'गैलरी से अपलोड करें';

  @override
  String get cropDoctorRecentScans => 'हाल की जांच';

  @override
  String get cropDoctorError => 'हाल की जांच लोड नहीं हो सकी।';

  @override
  String get cropDoctorEmpty =>
      'अभी तक कोई पत्ती जांच नहीं। शुरू करने के लिए पत्ती स्कैन करें।';

  @override
  String get cropDoctorDisclaimer => 'AI-सुझाव, पुष्ट निदान नहीं';

  @override
  String get cropDoctorScanAnother => 'एक और पत्ती स्कैन करें';

  @override
  String get farmBrainTitle => 'फार्मब्रेन AI';

  @override
  String get farmBrainError => 'फार्मब्रेन चैट लोड नहीं हो सका।';

  @override
  String get farmBrainWelcomeTitle => 'नमस्ते, किसान भाई!';

  @override
  String get farmBrainWelcomeSubtitle => 'आज मैं आपकी क्या मदद कर सकता हूँ?';

  @override
  String get farmBrainWelcomeHint =>
      'बेहतर खेती के निर्णयों के लिए आपका स्मार्ट साथी।';

  @override
  String get farmBrainSuggestionsTitle => 'आप यह पूछ सकते हैं';

  @override
  String get farmBrainInputHint => 'फार्मब्रेन से कुछ भी पूछें...';

  @override
  String get farmBrainContinueHint => 'अपनी बातचीत जारी रखें...';

  @override
  String get farmBrainNewChat => 'नया';

  @override
  String get farmBrainNoFarmContext => 'अभी कोई खेत पंजीकृत नहीं है';

  @override
  String farmBrainContextSummary(String farmName, int plotCount) {
    String _temp0 = intl.Intl.pluralLogic(
      plotCount,
      locale: localeName,
      other: '$plotCount प्लॉट',
      one: '1 प्लॉट',
      zero: 'कोई प्लॉट नहीं',
    );
    return '$farmName · $_temp0';
  }

  @override
  String get irrigationTitle => 'न्यूरोसिंचाई';

  @override
  String get irrigationNoLogs => 'कोई सिंचाई दर्ज नहीं है';

  @override
  String get irrigationModelEstimate => 'मॉडल अनुमान';

  @override
  String get weatherHumidity => 'नमी';

  @override
  String get weatherWind => 'हवा';

  @override
  String get weatherRain => 'बारिश';

  @override
  String get weatherAqi => 'AQI';

  @override
  String get weatherCloud => 'बादल';

  @override
  String get missingConfigMessage =>
      'कॉन्फ़िगरेशन गायब है। कृपया आवश्यक --dart-define पैरामीटर के साथ चलाएं।';

  @override
  String get auth_login_welcome => 'CROPILOT में आपका स्वागत है';

  @override
  String get auth_email_hint => 'farmer@example.com';

  @override
  String get auth_email_invalid => 'सही ईमेल पता डालें';

  @override
  String get auth_password_hint => 'अपना पासवर्ड डालें';

  @override
  String get auth_password_min => 'कम से कम 6 अक्षर';

  @override
  String get auth_password_too_short =>
      'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए';

  @override
  String get auth_full_name_label => 'पूरा नाम';

  @override
  String get auth_full_name_hint => 'अपना नाम लिखें';

  @override
  String get auth_sign_in_btn => 'साइन इन करें';

  @override
  String get auth_sign_up_btn => 'साइन अप करें';

  @override
  String get auth_already_account => 'क्या आपका पहले से खाता है?';

  @override
  String get auth_no_account => 'क्या आपका खाता नहीं है?';

  @override
  String get demo_banner_text => 'डेमो मोड. नकली डेटा, असली सेंसर नहीं';

  @override
  String get demo_reset => 'डेमो रीसेट करें';

  @override
  String get demo_exit => 'डेमो बाहर निकलें';

  @override
  String get demo_scenario_dry => 'सूखा दौर';

  @override
  String get demo_scenario_rainy => 'बारिश वाला सप्ताह';

  @override
  String get demo_scenario_normal => 'सामान्य';

  @override
  String get home_notifications_tooltip => 'सूचनाएं';

  @override
  String get home_set_location_desc =>
      'लाइव मौसम और पूर्वानुमान देखने के लिए अपने खेत की लोकेशन सहेजें।';

  @override
  String home_weather_unavailable_reason(String reason) {
    return 'मौसम उपलब्ध नहीं है ($reason)। फिर कोशिश करने के लिए नीचे खींचें।';
  }

  @override
  String get home_weather_unavailable_generic =>
      'मौसम डेटा अभी उपलब्ध नहीं है। फिर कोशिश करने के लिए नीचे खींचें।';

  @override
  String home_updated_at(String time) {
    return 'अपडेट $time';
  }

  @override
  String get home_not_yet_updated => 'अभी अपडेट नहीं हुआ';

  @override
  String get home_open_climate_shield => 'Climate Shield खोलें';

  @override
  String get home_open_neuro_irrigation => 'NeuroIrrigation खोलें';

  @override
  String get home_neuro_subtitle => 'मॉडल अनुमान और सिंचाई रिकॉर्ड';

  @override
  String get weather_temperature => 'तापमान';

  @override
  String get weather_rainfall => 'बारिश';

  @override
  String get weather_wind_speed => 'हवा की गति';

  @override
  String get weather_aqi_full => 'वायु गुणवत्ता सूचकांक';

  @override
  String get weather_cloud_cover => 'बादल आवरण';

  @override
  String get climate_shield_title => 'Climate Shield · मौसम सुरक्षा';

  @override
  String get climate_hourly_forecast => 'घंटेवार मौसम';

  @override
  String get climate_next_5h => 'अगले 5 घंटे';

  @override
  String get climate_weather_alerts => 'मौसम अलर्ट';

  @override
  String get climate_no_alerts => 'अभी कोई सक्रिय मौसम अलर्ट नहीं है।';

  @override
  String get climate_dismiss => 'हटाएं';

  @override
  String get climate_full_forecast => 'पूरा मौसम पूर्वानुमान';

  @override
  String get notifications_title => 'सूचनाएं';

  @override
  String get notifications_subtitle => 'खेत मौसम अलर्ट';

  @override
  String get crop_doctor_subtitle_short => 'AI आधारित फसल स्वास्थ्य जांच';

  @override
  String get crop_doctor_select_crop => 'अपनी फसल चुनें';

  @override
  String get crop_doctor_select_crop_hint =>
      'वह फसल चुनें जिसकी आप जांच करना चाहते हैं।';

  @override
  String get crop_doctor_scan_card_title => 'पत्ती की जांच करें';

  @override
  String get crop_doctor_camera_btn => 'कैमरा · फोटो लें';

  @override
  String get crop_doctor_gallery_btn => 'गैलरी · फोटो अपलोड करें';

  @override
  String get crop_doctor_no_scans_title => 'अभी तक कोई जांच नहीं';

  @override
  String get scan_result_title => 'पत्ती जांच परिणाम';

  @override
  String get scan_visible_symptoms => 'दिखने वाले लक्षण';

  @override
  String get scan_possible_issues => 'संभावित समस्याएं';

  @override
  String get scan_general_care_tips => 'सामान्य देखभाल सुझाव';

  @override
  String get scan_ask_farmbrain => 'इस जांच के बारे में FarmBrain से पूछें';

  @override
  String get scan_treatment_options => 'उपचार के विकल्प';

  @override
  String get scan_pending_review_banner =>
      'संदर्भ मार्गदर्शन, विशेषज्ञ समीक्षा बाकी';

  @override
  String scan_usage_label(String amount) {
    return 'मात्रा: $amount';
  }

  @override
  String scan_frequency_label(String freq) {
    return 'कब डालें: $freq';
  }

  @override
  String scan_phi_label(String phi) {
    return 'कटाई से पहले अंतराल: $phi';
  }

  @override
  String get farmbrain_reload_tooltip => 'पुराना इतिहास लोड करें';

  @override
  String farmbrain_powered_by(String context) {
    return 'Gemini द्वारा · $context';
  }

  @override
  String get farmbrain_request_failed => 'अनुरोध विफल रहा।';

  @override
  String get farmbrain_read_aloud_tooltip => 'ज़ोर से पढ़ें';

  @override
  String get farmbrain_chip_latest_scan => 'ताज़ा जांच';

  @override
  String get farmbrain_chip_spray_safety => 'छिड़काव सुरक्षा';

  @override
  String get farmbrain_chip_irrigation => 'सिंचाई';

  @override
  String get farmbrain_chip_soil_care => 'मिट्टी की देखभाल';

  @override
  String get farmbrain_chip_crop_health => 'फसल स्वास्थ्य';

  @override
  String get farmbrain_chip_pest_prevention => 'कीट रोकथाम';

  @override
  String get my_farm_subtitle => 'खेत प्रबंधन';

  @override
  String get my_farm_sign_out => 'लॉग आउट';

  @override
  String get my_farm_your_farm => 'आपका खेत';

  @override
  String get my_farm_registered => 'पंजीकृत';

  @override
  String get my_farm_edit_details => 'खेत का विवरण बदलें →';

  @override
  String get my_farm_field_monitoring => 'खेत निगरानी';

  @override
  String get my_farm_no_sensors => 'कोई सेंसर नहीं';

  @override
  String my_farm_no_sensors_note(String plotName) {
    return '$plotName से कोई सेंसर नहीं जुड़ा है। सत्यापित डेटा होने पर ही रीडिंग दिखेगी।';
  }

  @override
  String get my_farm_your_plots => 'आपके प्लॉट';

  @override
  String get my_farm_no_plots_yet => 'अभी कोई प्लॉट नहीं जोड़ा गया';

  @override
  String get my_farm_no_plots_desc =>
      'फसल, क्षेत्रफल, अवस्था और बुवाई की तारीख देखने के लिए पहला प्लॉट जोड़ें।';

  @override
  String get my_farm_add_first_plot => 'पहला प्लॉट जोड़ें';

  @override
  String get my_farm_location_not_set => 'लोकेशन सेट नहीं है';

  @override
  String get my_farm_area_not_set => 'क्षेत्रफल सेट नहीं है';

  @override
  String get farm_reg_edit_title => 'खेत संपादित करें';

  @override
  String get farm_reg_new_title => 'अपना खेत पंजीकृत करें';

  @override
  String get farm_reg_step => 'चरण 1 / 2';

  @override
  String get farm_reg_details => 'खेत का विवरण';

  @override
  String get farm_reg_name_label => 'खेत का नाम *';

  @override
  String get farm_reg_name_hint => 'जैसे, ग्रीन वैली फार्म';

  @override
  String get farm_reg_location_label =>
      'खेत की लोकेशन (निर्देशांक सेट करने के लिए खोजें)';

  @override
  String get farm_reg_location_hint => 'जैसे, नासिक या इरोड';

  @override
  String get farm_reg_search_btn => 'खोजें';

  @override
  String get farm_reg_type_label => 'खेत का प्रकार';

  @override
  String get farm_reg_area_label => 'खेत का कुल क्षेत्रफल';

  @override
  String get farm_reg_area_hint => 'जैसे, 4.5';

  @override
  String get farm_reg_area_invalid => 'सही सकारात्मक संख्या डालें';

  @override
  String get farm_reg_unit_label => 'क्षेत्रफल इकाई';

  @override
  String get farm_reg_save_btn => 'बदलाव सहेजें';

  @override
  String get farm_reg_continue_btn => 'प्लॉट जोड़ने के लिए आगे बढ़ें →';

  @override
  String get add_plot_edit_title => 'प्लॉट संपादित करें';

  @override
  String get add_plot_new_title => 'नया प्लॉट जोड़ें';

  @override
  String get add_plot_step => 'चरण 2 / 2';

  @override
  String get add_plot_details => 'प्लॉट का विवरण';

  @override
  String get add_plot_name_label => 'प्लॉट का नाम *';

  @override
  String get add_plot_name_hint => 'जैसे, उत्तरी खेत / ज़ोन A';

  @override
  String get add_plot_area_label => 'प्लॉट का क्षेत्रफल *';

  @override
  String get add_plot_area_hint => 'जैसे, 2.0';

  @override
  String get add_plot_area_invalid => 'सही क्षेत्रफल डालें';

  @override
  String get add_plot_unit_label => 'क्षेत्रफल इकाई *';

  @override
  String get add_plot_growing_label => 'आप कौन सी फसल उगा रहे हैं?';

  @override
  String get add_plot_crop_details => 'फसल का विवरण';

  @override
  String get add_plot_stage_label => 'बढ़वार की अवस्था *';

  @override
  String get add_plot_sowing_label => 'बुवाई की तारीख (YYYY-MM-DD)';

  @override
  String get add_plot_sowing_hint => 'बुवाई की तारीख चुनें';

  @override
  String get add_plot_save_btn => 'बदलाव सहेजें';

  @override
  String get add_plot_create_btn => 'सहेजें और प्लॉट बनाएं';

  @override
  String get plot_details_title => 'प्लॉट विवरण';

  @override
  String get plot_details_not_found => 'प्लॉट नहीं मिला।';

  @override
  String get plot_details_delete_title => 'प्लॉट हटाएं?';

  @override
  String plot_details_delete_body(String name) {
    return 'क्या आप वाकई $name को हटाना चाहते हैं?';
  }

  @override
  String get plot_details_delete_btn => 'हटाएं';

  @override
  String get plot_details_deleting => 'हटाया जा रहा है...';

  @override
  String get plot_details_delete_plot_btn => 'प्लॉट हटाएं';

  @override
  String get plot_details_sown_label => 'बुवाई';

  @override
  String get plot_details_area_label => 'क्षेत्रफल';

  @override
  String get plot_details_stage_label => 'अवस्था';

  @override
  String get plot_details_env_readings => 'पर्यावरणीय रीडिंग';

  @override
  String get activity_history_title => 'गतिविधि इतिहास';

  @override
  String get irrigation_soil_moisture => 'मिट्टी की नमी';

  @override
  String get irrigation_water_today => 'आज का पानी';

  @override
  String get irrigation_last_irrigation => 'पिछली सिंचाई';

  @override
  String get irrigation_schedule_tile => 'सिंचाई\nशेड्यूल';

  @override
  String get irrigation_zone_tile => 'ज़ोन\nनियंत्रण';

  @override
  String get irrigation_usage_tile => 'पानी का\nउपयोग';

  @override
  String get irrigation_settings_tile => 'सिंचाई\nसेटिंग्स';

  @override
  String get irrigation_log_btn => 'सिंचाई दर्ज करें';

  @override
  String get irrigation_recommendation => 'सिंचाई सलाह';

  @override
  String get irrigation_moisture_trend => 'नमी का रुझान (7 दिन)';

  @override
  String get irrigation_no_trend => 'मॉडल किया गया नमी रुझान उपलब्ध नहीं है।';

  @override
  String get irrigation_plot_label => 'प्लॉट';

  @override
  String get irrigation_litres_label => 'लीटर (वैकल्पिक)';

  @override
  String get irrigation_minutes_label => 'मिनट (वैकल्पिक)';

  @override
  String get irrigation_method_label => 'तरीका';

  @override
  String get irrigation_note_label => 'नोट (वैकल्पिक)';

  @override
  String get irrigation_saving => 'सहेजा जा रहा है...';

  @override
  String get irrigation_save_log => 'सिंचाई रिकॉर्ड सहेजें';

  @override
  String get irrigation_schedule_title => 'सिंचाई शेड्यूल';

  @override
  String get irrigation_new_reminder => 'नया रिमाइंडर';

  @override
  String get irrigation_reminder_title => 'शीर्षक';

  @override
  String get irrigation_reminder_time => 'समय (HH:MM)';

  @override
  String get irrigation_no_reminders =>
      'अभी कोई सिंचाई रिमाइंडर नहीं है। बनाने के लिए + दबाएं।';

  @override
  String get irrigation_zone_control => 'ज़ोन नियंत्रण';

  @override
  String get irrigation_no_farm_plots =>
      'इस खेत के लिए अभी कोई प्लॉट पंजीकृत नहीं है।';

  @override
  String get irrigation_water_usage => 'पानी का उपयोग';

  @override
  String get irrigation_today_log => 'आज (आपका रिकॉर्ड)';

  @override
  String get irrigation_last_7d_log => 'पिछले 7 दिन (आपका रिकॉर्ड)';

  @override
  String get irrigation_no_logs_yet => 'अभी तक कोई सिंचाई दर्ज नहीं की गई।';

  @override
  String get irrigation_settings_title => 'सिंचाई सेटिंग्स';

  @override
  String get irrigation_soil_type => 'मिट्टी का प्रकार';

  @override
  String get irrigation_method => 'सिंचाई का तरीका';

  @override
  String get irrigation_flow_rate => 'प्रवाह दर (लीटर प्रति मिनट, वैकल्पिक)';

  @override
  String get irrigation_save_settings => 'सेटिंग्स सहेजें';

  @override
  String get cond_clear_sky => 'साफ आसमान';

  @override
  String get cond_partly_cloudy => 'हल्के बादल';

  @override
  String get cond_overcast => 'घने बादल';

  @override
  String get cond_foggy => 'कोहरा';

  @override
  String get cond_drizzle => 'बूंदाबांदी';

  @override
  String get cond_rain => 'बारिश';

  @override
  String get cond_thunderstorm => 'आंधी-तूफ़ान';

  @override
  String get cond_snow => 'बर्फ़बारी';

  @override
  String get cond_mixed => 'मिला-जुला मौसम';

  @override
  String get cond_unavailable => 'उपलब्ध नहीं';

  @override
  String get src_live => 'लाइव';

  @override
  String get src_cached => 'कैश्ड';

  @override
  String get src_stale_cached => 'पुराना · कैश्ड';

  @override
  String get src_demo => 'डेमो';

  @override
  String get src_unavailable => 'उपलब्ध नहीं';

  @override
  String get irr_status_today => 'आज सिंचाई करें';

  @override
  String get irr_status_within_24h => '24 घंटे के भीतर';

  @override
  String get irr_status_not_needed => 'ज़रूरत नहीं';

  @override
  String get irr_status_insufficient => 'पर्याप्त डेटा नहीं';

  @override
  String get stage_seedling => 'पौध अवस्था';

  @override
  String get stage_vegetative => 'वानस्पतिक अवस्था';

  @override
  String get stage_flowering => 'फूल आने की अवस्था';

  @override
  String get stage_fruiting => 'फल लगने की अवस्था';

  @override
  String get stage_harvest => 'कटाई की अवस्था';

  @override
  String get stage_tillering => 'कल्ले निकलना';

  @override
  String get stage_panicle => 'बाली निकलना';

  @override
  String get crop_tomato => 'टमाटर';

  @override
  String get crop_green_gram => 'मूंग';

  @override
  String get crop_black_gram => 'उड़द';

  @override
  String get crop_maize => 'मक्का';

  @override
  String get crop_rice => 'धान / चावल';

  @override
  String get crop_wheat => 'गेहूं';

  @override
  String get crop_cotton => 'कपास';

  @override
  String get crop_chilli => 'मिर्च';

  @override
  String get crop_onion => 'प्याज';

  @override
  String get crop_other => 'अन्य';

  @override
  String unit_acre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'एकड़',
      one: 'एकड़',
    );
    return '$_temp0';
  }

  @override
  String unit_hectare(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हेक्टेयर',
      one: 'हेक्टेयर',
    );
    return '$_temp0';
  }

  @override
  String unit_cent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सेंट',
      one: 'सेंट',
    );
    return '$_temp0';
  }

  @override
  String get severity_high => 'उच्च';

  @override
  String get severity_medium => 'मध्यम';

  @override
  String get severity_low => 'कम';

  @override
  String get err_timeout =>
      'अनुरोध का समय समाप्त हो गया। कनेक्शन जांचें और फिर कोशिश करें।';

  @override
  String get err_network => 'सर्वर से संपर्क नहीं हो सका। अपना इंटरनेट जांचें।';

  @override
  String get err_rate_limit =>
      'AI अभी व्यस्त है, कृपया थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get err_ai_failed =>
      'AI सेवा से जवाब नहीं मिला। कृपया फिर कोशिश करें।';

  @override
  String get err_missing_api_url => 'इस बिल्ड में सर्वर URL सेट नहीं है।';

  @override
  String get err_generic => 'कुछ गलत हो गया। कृपया फिर कोशिश करें।';

  @override
  String irr_reason_missing_inputs(String missing) {
    return 'जरूरी जानकारी नहीं है: $missing।';
  }

  @override
  String irr_reason_rain_covers_need(
    String rainMm,
    String crop,
    String needMm,
  ) {
    return 'हाल की/संभावित बारिश ($rainMm mm) आज की $crop की पानी की ज़रूरत ($needMm mm) पूरी करती है।';
  }

  @override
  String irr_reason_moderate_deficit(String crop, String stage) {
    return '$crop ($stage) के लिए हल्की पानी की कमी है; 24 घंटे के भीतर सिंचाई करें।';
  }

  @override
  String irr_reason_today_deficit(String et0Mm, String crop, String stage) {
    return 'मॉडल वाष्पोत्सर्जन ($et0Mm mm) बारिश से अधिक है; आज $crop ($stage) की सिंचाई करें।';
  }

  @override
  String get treatment_translation_pending => 'अनुवाद समीक्षा बाकी है';

  @override
  String get treatment_english_only => 'केवल अंग्रेज़ी में';
}
