import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

// ignore_for_file: type=lint

/// Debug-only pseudo-localization that wraps every string in [brackets]
/// and pads it by ~40% to surface layout overflow issues.
String pseudoize(String input) {
  if (input.isEmpty) return '[]';
  final targetExtra = (input.length * 0.4).ceil().clamp(2, 40);
  const padSource = ' ~áéíóú~';
  final buf = StringBuffer('[');
  buf.write(input);
  for (var i = 0; i < targetExtra; i++) {
    buf.write(padSource[i % padSource.length]);
  }
  buf.write(']');
  return buf.toString();
}

class PseudoAppLocalizations extends AppLocalizations {
  PseudoAppLocalizations(this._inner) : super(_inner.localeName);

  final AppLocalizations _inner;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _PseudoAppLocalizationsDelegate();

  @override
  String get appName => pseudoize(_inner.appName);
  @override
  String get navHome => pseudoize(_inner.navHome);
  @override
  String get navCropDoctor => pseudoize(_inner.navCropDoctor);
  @override
  String get navFarmBrain => pseudoize(_inner.navFarmBrain);
  @override
  String get navMyFarm => pseudoize(_inner.navMyFarm);
  @override
  String get retry => pseudoize(_inner.retry);
  @override
  String get cancel => pseudoize(_inner.cancel);
  @override
  String get save => pseudoize(_inner.save);
  @override
  String get continueBtn => pseudoize(_inner.continueBtn);
  @override
  String get comingSoon => pseudoize(_inner.comingSoon);
  @override
  String get loading => pseudoize(_inner.loading);
  @override
  String get languagePickerTitle => pseudoize(_inner.languagePickerTitle);
  @override
  String get languagePickerSubtitle => pseudoize(_inner.languagePickerSubtitle);
  @override
  String get langEnglish => pseudoize(_inner.langEnglish);
  @override
  String get langTamil => pseudoize(_inner.langTamil);
  @override
  String get langHindi => pseudoize(_inner.langHindi);
  @override
  String get settingsTitle => pseudoize(_inner.settingsTitle);
  @override
  String get settingsLanguageSection => pseudoize(_inner.settingsLanguageSection);
  @override
  String get settingsAppearanceSection => pseudoize(_inner.settingsAppearanceSection);
  @override
  String get themeSystem => pseudoize(_inner.themeSystem);
  @override
  String get themeLight => pseudoize(_inner.themeLight);
  @override
  String get themeDark => pseudoize(_inner.themeDark);
  @override
  String get settingsVoiceSection => pseudoize(_inner.settingsVoiceSection);
  @override
  String get settingsReadRepliesAloud => pseudoize(_inner.settingsReadRepliesAloud);
  @override
  String get settingsReadRepliesSubtitle => pseudoize(_inner.settingsReadRepliesSubtitle);
  @override
  String get settingsVoiceLanguage => pseudoize(_inner.settingsVoiceLanguage);
  @override
  String get settingsVoiceFollowApp => pseudoize(_inner.settingsVoiceFollowApp);
  @override
  String get settingsNotificationsSection => pseudoize(_inner.settingsNotificationsSection);
  @override
  String get settingsWeatherAlerts => pseudoize(_inner.settingsWeatherAlerts);
  @override
  String get settingsWeatherAlertsSubtitle => pseudoize(_inner.settingsWeatherAlertsSubtitle);
  @override
  String get settingsAboutSection => pseudoize(_inner.settingsAboutSection);
  @override
  String get settingsAppVersion => pseudoize(_inner.settingsAppVersion);
  @override
  String get settingsPrivacyPolicy => pseudoize(_inner.settingsPrivacyPolicy);
  @override
  String get settingsPrivacyPlaceholder => pseudoize(_inner.settingsPrivacyPlaceholder);
  @override
  String get settingsExitDemo => pseudoize(_inner.settingsExitDemo);
  @override
  String get settingsAccountSection => pseudoize(_inner.settingsAccountSection);
  @override
  String get settingsSignedInAs => pseudoize(_inner.settingsSignedInAs);
  @override
  String get settingsDemoAccount => pseudoize(_inner.settingsDemoAccount);
  @override
  String get settingsLogOut => pseudoize(_inner.settingsLogOut);
  @override
  String get settingsDebugSection => pseudoize(_inner.settingsDebugSection);
  @override
  String get settingsPseudoLanguage => pseudoize(_inner.settingsPseudoLanguage);
  @override
  String get settingsPseudoLanguageSubtitle => pseudoize(_inner.settingsPseudoLanguageSubtitle);
  @override
  String get loginTitle => pseudoize(_inner.loginTitle);
  @override
  String get loginSubtitle => pseudoize(_inner.loginSubtitle);
  @override
  String get loginEmailLabel => pseudoize(_inner.loginEmailLabel);
  @override
  String get loginPasswordLabel => pseudoize(_inner.loginPasswordLabel);
  @override
  String get loginButton => pseudoize(_inner.loginButton);
  @override
  String get loginTryDemo => pseudoize(_inner.loginTryDemo);
  @override
  String get loginNoAccount => pseudoize(_inner.loginNoAccount);
  @override
  String get signupTitle => pseudoize(_inner.signupTitle);
  @override
  String get signupSubtitle => pseudoize(_inner.signupSubtitle);
  @override
  String get signupButton => pseudoize(_inner.signupButton);
  @override
  String get signupHasAccount => pseudoize(_inner.signupHasAccount);
  @override
  String get homeGreetingFarmer => pseudoize(_inner.homeGreetingFarmer);
  @override
  String get homeWeatherError => pseudoize(_inner.homeWeatherError);
  @override
  String get homeQuickActions => pseudoize(_inner.homeQuickActions);
  @override
  String get homeActionScanLeaf => pseudoize(_inner.homeActionScanLeaf);
  @override
  String get homeActionAskAi => pseudoize(_inner.homeActionAskAi);
  @override
  String get homeActionLogWater => pseudoize(_inner.homeActionLogWater);
  @override
  String get homeActionMyPlots => pseudoize(_inner.homeActionMyPlots);
  @override
  String get homeSetLocationTitle => pseudoize(_inner.homeSetLocationTitle);
  @override
  String get homeSetLocationBody => pseudoize(_inner.homeSetLocationBody);
  @override
  String get homeUpdateFarm => pseudoize(_inner.homeUpdateFarm);
  @override
  String get homeClimateShield => pseudoize(_inner.homeClimateShield);
  @override
  String get homeNeuroIrrigation => pseudoize(_inner.homeNeuroIrrigation);
  @override
  String get homeViewForecast => pseudoize(_inner.homeViewForecast);
  @override
  String get myFarmTitle => pseudoize(_inner.myFarmTitle);
  @override
  String get myFarmError => pseudoize(_inner.myFarmError);
  @override
  String get myFarmEmptyTitle => pseudoize(_inner.myFarmEmptyTitle);
  @override
  String get myFarmEmptyBody => pseudoize(_inner.myFarmEmptyBody);
  @override
  String get myFarmAddFarm => pseudoize(_inner.myFarmAddFarm);
  @override
  String get myFarmAddPlot => pseudoize(_inner.myFarmAddPlot);
  @override
  String get myFarmEditFarm => pseudoize(_inner.myFarmEditFarm);
  @override
  String get cropDoctorTitle => pseudoize(_inner.cropDoctorTitle);
  @override
  String get cropDoctorSubtitle => pseudoize(_inner.cropDoctorSubtitle);
  @override
  String get cropDoctorTakePhoto => pseudoize(_inner.cropDoctorTakePhoto);
  @override
  String get cropDoctorUploadGallery => pseudoize(_inner.cropDoctorUploadGallery);
  @override
  String get cropDoctorRecentScans => pseudoize(_inner.cropDoctorRecentScans);
  @override
  String get cropDoctorError => pseudoize(_inner.cropDoctorError);
  @override
  String get cropDoctorEmpty => pseudoize(_inner.cropDoctorEmpty);
  @override
  String get cropDoctorDisclaimer => pseudoize(_inner.cropDoctorDisclaimer);
  @override
  String get cropDoctorScanAnother => pseudoize(_inner.cropDoctorScanAnother);
  @override
  String get farmBrainTitle => pseudoize(_inner.farmBrainTitle);
  @override
  String get farmBrainError => pseudoize(_inner.farmBrainError);
  @override
  String get farmBrainWelcomeTitle => pseudoize(_inner.farmBrainWelcomeTitle);
  @override
  String get farmBrainWelcomeSubtitle => pseudoize(_inner.farmBrainWelcomeSubtitle);
  @override
  String get farmBrainWelcomeHint => pseudoize(_inner.farmBrainWelcomeHint);
  @override
  String get farmBrainSuggestionsTitle => pseudoize(_inner.farmBrainSuggestionsTitle);
  @override
  String get farmBrainInputHint => pseudoize(_inner.farmBrainInputHint);
  @override
  String get farmBrainContinueHint => pseudoize(_inner.farmBrainContinueHint);
  @override
  String get farmBrainNewChat => pseudoize(_inner.farmBrainNewChat);
  @override
  String get farmBrainNoFarmContext => pseudoize(_inner.farmBrainNoFarmContext);
  @override
  String get irrigationTitle => pseudoize(_inner.irrigationTitle);
  @override
  String get irrigationNoLogs => pseudoize(_inner.irrigationNoLogs);
  @override
  String get irrigationModelEstimate => pseudoize(_inner.irrigationModelEstimate);
  @override
  String get weatherHumidity => pseudoize(_inner.weatherHumidity);
  @override
  String get weatherWind => pseudoize(_inner.weatherWind);
  @override
  String get weatherRain => pseudoize(_inner.weatherRain);
  @override
  String get weatherAqi => pseudoize(_inner.weatherAqi);
  @override
  String get weatherCloud => pseudoize(_inner.weatherCloud);
  @override
  String get missingConfigMessage => pseudoize(_inner.missingConfigMessage);
  @override
  String get auth_login_welcome => pseudoize(_inner.auth_login_welcome);
  @override
  String get auth_email_hint => pseudoize(_inner.auth_email_hint);
  @override
  String get auth_email_invalid => pseudoize(_inner.auth_email_invalid);
  @override
  String get auth_password_hint => pseudoize(_inner.auth_password_hint);
  @override
  String get auth_password_min => pseudoize(_inner.auth_password_min);
  @override
  String get auth_password_too_short => pseudoize(_inner.auth_password_too_short);
  @override
  String get auth_full_name_label => pseudoize(_inner.auth_full_name_label);
  @override
  String get auth_full_name_hint => pseudoize(_inner.auth_full_name_hint);
  @override
  String get auth_sign_in_btn => pseudoize(_inner.auth_sign_in_btn);
  @override
  String get auth_sign_up_btn => pseudoize(_inner.auth_sign_up_btn);
  @override
  String get auth_already_account => pseudoize(_inner.auth_already_account);
  @override
  String get auth_no_account => pseudoize(_inner.auth_no_account);
  @override
  String get demo_banner_text => pseudoize(_inner.demo_banner_text);
  @override
  String get demo_reset => pseudoize(_inner.demo_reset);
  @override
  String get demo_exit => pseudoize(_inner.demo_exit);
  @override
  String get demo_scenario_dry => pseudoize(_inner.demo_scenario_dry);
  @override
  String get demo_scenario_rainy => pseudoize(_inner.demo_scenario_rainy);
  @override
  String get demo_scenario_normal => pseudoize(_inner.demo_scenario_normal);
  @override
  String get home_notifications_tooltip => pseudoize(_inner.home_notifications_tooltip);
  @override
  String get home_set_location_desc => pseudoize(_inner.home_set_location_desc);
  @override
  String get home_weather_unavailable_generic => pseudoize(_inner.home_weather_unavailable_generic);
  @override
  String get home_not_yet_updated => pseudoize(_inner.home_not_yet_updated);
  @override
  String get home_open_climate_shield => pseudoize(_inner.home_open_climate_shield);
  @override
  String get home_open_neuro_irrigation => pseudoize(_inner.home_open_neuro_irrigation);
  @override
  String get home_neuro_subtitle => pseudoize(_inner.home_neuro_subtitle);
  @override
  String get weather_temperature => pseudoize(_inner.weather_temperature);
  @override
  String get weather_rainfall => pseudoize(_inner.weather_rainfall);
  @override
  String get weather_wind_speed => pseudoize(_inner.weather_wind_speed);
  @override
  String get weather_aqi_full => pseudoize(_inner.weather_aqi_full);
  @override
  String get weather_cloud_cover => pseudoize(_inner.weather_cloud_cover);
  @override
  String get climate_shield_title => pseudoize(_inner.climate_shield_title);
  @override
  String get climate_hourly_forecast => pseudoize(_inner.climate_hourly_forecast);
  @override
  String get climate_next_5h => pseudoize(_inner.climate_next_5h);
  @override
  String get climate_weather_alerts => pseudoize(_inner.climate_weather_alerts);
  @override
  String get climate_no_alerts => pseudoize(_inner.climate_no_alerts);
  @override
  String get climate_dismiss => pseudoize(_inner.climate_dismiss);
  @override
  String get climate_full_forecast => pseudoize(_inner.climate_full_forecast);
  @override
  String get notifications_title => pseudoize(_inner.notifications_title);
  @override
  String get notifications_subtitle => pseudoize(_inner.notifications_subtitle);
  @override
  String get crop_doctor_subtitle_short => pseudoize(_inner.crop_doctor_subtitle_short);
  @override
  String get crop_doctor_select_crop => pseudoize(_inner.crop_doctor_select_crop);
  @override
  String get crop_doctor_select_crop_hint => pseudoize(_inner.crop_doctor_select_crop_hint);
  @override
  String get crop_doctor_scan_card_title => pseudoize(_inner.crop_doctor_scan_card_title);
  @override
  String get crop_doctor_camera_btn => pseudoize(_inner.crop_doctor_camera_btn);
  @override
  String get crop_doctor_gallery_btn => pseudoize(_inner.crop_doctor_gallery_btn);
  @override
  String get crop_doctor_no_scans_title => pseudoize(_inner.crop_doctor_no_scans_title);
  @override
  String get scan_result_title => pseudoize(_inner.scan_result_title);
  @override
  String get scan_visible_symptoms => pseudoize(_inner.scan_visible_symptoms);
  @override
  String get scan_possible_issues => pseudoize(_inner.scan_possible_issues);
  @override
  String get scan_general_care_tips => pseudoize(_inner.scan_general_care_tips);
  @override
  String get scan_ask_farmbrain => pseudoize(_inner.scan_ask_farmbrain);
  @override
  String get scan_treatment_options => pseudoize(_inner.scan_treatment_options);
  @override
  String get scan_pending_review_banner => pseudoize(_inner.scan_pending_review_banner);
  @override
  String get farmbrain_reload_tooltip => pseudoize(_inner.farmbrain_reload_tooltip);
  @override
  String get farmbrain_request_failed => pseudoize(_inner.farmbrain_request_failed);
  @override
  String get farmbrain_read_aloud_tooltip => pseudoize(_inner.farmbrain_read_aloud_tooltip);
  @override
  String get farmbrain_chip_latest_scan => pseudoize(_inner.farmbrain_chip_latest_scan);
  @override
  String get farmbrain_chip_spray_safety => pseudoize(_inner.farmbrain_chip_spray_safety);
  @override
  String get farmbrain_chip_irrigation => pseudoize(_inner.farmbrain_chip_irrigation);
  @override
  String get farmbrain_chip_soil_care => pseudoize(_inner.farmbrain_chip_soil_care);
  @override
  String get farmbrain_chip_crop_health => pseudoize(_inner.farmbrain_chip_crop_health);
  @override
  String get farmbrain_chip_pest_prevention => pseudoize(_inner.farmbrain_chip_pest_prevention);
  @override
  String get my_farm_subtitle => pseudoize(_inner.my_farm_subtitle);
  @override
  String get my_farm_sign_out => pseudoize(_inner.my_farm_sign_out);
  @override
  String get my_farm_your_farm => pseudoize(_inner.my_farm_your_farm);
  @override
  String get my_farm_registered => pseudoize(_inner.my_farm_registered);
  @override
  String get my_farm_edit_details => pseudoize(_inner.my_farm_edit_details);
  @override
  String get my_farm_field_monitoring => pseudoize(_inner.my_farm_field_monitoring);
  @override
  String get my_farm_no_sensors => pseudoize(_inner.my_farm_no_sensors);
  @override
  String get my_farm_your_plots => pseudoize(_inner.my_farm_your_plots);
  @override
  String get my_farm_no_plots_yet => pseudoize(_inner.my_farm_no_plots_yet);
  @override
  String get my_farm_no_plots_desc => pseudoize(_inner.my_farm_no_plots_desc);
  @override
  String get my_farm_add_first_plot => pseudoize(_inner.my_farm_add_first_plot);
  @override
  String get my_farm_location_not_set => pseudoize(_inner.my_farm_location_not_set);
  @override
  String get my_farm_area_not_set => pseudoize(_inner.my_farm_area_not_set);
  @override
  String get farm_reg_edit_title => pseudoize(_inner.farm_reg_edit_title);
  @override
  String get farm_reg_new_title => pseudoize(_inner.farm_reg_new_title);
  @override
  String get farm_reg_step => pseudoize(_inner.farm_reg_step);
  @override
  String get farm_reg_details => pseudoize(_inner.farm_reg_details);
  @override
  String get farm_reg_name_label => pseudoize(_inner.farm_reg_name_label);
  @override
  String get farm_reg_name_hint => pseudoize(_inner.farm_reg_name_hint);
  @override
  String get farm_reg_location_label => pseudoize(_inner.farm_reg_location_label);
  @override
  String get farm_reg_location_hint => pseudoize(_inner.farm_reg_location_hint);
  @override
  String get farm_reg_search_btn => pseudoize(_inner.farm_reg_search_btn);
  @override
  String get farm_reg_type_label => pseudoize(_inner.farm_reg_type_label);
  @override
  String get farm_reg_area_label => pseudoize(_inner.farm_reg_area_label);
  @override
  String get farm_reg_area_hint => pseudoize(_inner.farm_reg_area_hint);
  @override
  String get farm_reg_area_invalid => pseudoize(_inner.farm_reg_area_invalid);
  @override
  String get farm_reg_unit_label => pseudoize(_inner.farm_reg_unit_label);
  @override
  String get farm_reg_save_btn => pseudoize(_inner.farm_reg_save_btn);
  @override
  String get farm_reg_continue_btn => pseudoize(_inner.farm_reg_continue_btn);
  @override
  String get add_plot_edit_title => pseudoize(_inner.add_plot_edit_title);
  @override
  String get add_plot_new_title => pseudoize(_inner.add_plot_new_title);
  @override
  String get add_plot_step => pseudoize(_inner.add_plot_step);
  @override
  String get add_plot_details => pseudoize(_inner.add_plot_details);
  @override
  String get add_plot_name_label => pseudoize(_inner.add_plot_name_label);
  @override
  String get add_plot_name_hint => pseudoize(_inner.add_plot_name_hint);
  @override
  String get add_plot_area_label => pseudoize(_inner.add_plot_area_label);
  @override
  String get add_plot_area_hint => pseudoize(_inner.add_plot_area_hint);
  @override
  String get add_plot_area_invalid => pseudoize(_inner.add_plot_area_invalid);
  @override
  String get add_plot_unit_label => pseudoize(_inner.add_plot_unit_label);
  @override
  String get add_plot_growing_label => pseudoize(_inner.add_plot_growing_label);
  @override
  String get add_plot_crop_details => pseudoize(_inner.add_plot_crop_details);
  @override
  String get add_plot_stage_label => pseudoize(_inner.add_plot_stage_label);
  @override
  String get add_plot_sowing_label => pseudoize(_inner.add_plot_sowing_label);
  @override
  String get add_plot_sowing_hint => pseudoize(_inner.add_plot_sowing_hint);
  @override
  String get add_plot_save_btn => pseudoize(_inner.add_plot_save_btn);
  @override
  String get add_plot_create_btn => pseudoize(_inner.add_plot_create_btn);
  @override
  String get plot_details_title => pseudoize(_inner.plot_details_title);
  @override
  String get plot_details_not_found => pseudoize(_inner.plot_details_not_found);
  @override
  String get plot_details_delete_title => pseudoize(_inner.plot_details_delete_title);
  @override
  String get plot_details_delete_btn => pseudoize(_inner.plot_details_delete_btn);
  @override
  String get plot_details_deleting => pseudoize(_inner.plot_details_deleting);
  @override
  String get plot_details_delete_plot_btn => pseudoize(_inner.plot_details_delete_plot_btn);
  @override
  String get plot_details_sown_label => pseudoize(_inner.plot_details_sown_label);
  @override
  String get plot_details_area_label => pseudoize(_inner.plot_details_area_label);
  @override
  String get plot_details_stage_label => pseudoize(_inner.plot_details_stage_label);
  @override
  String get plot_details_env_readings => pseudoize(_inner.plot_details_env_readings);
  @override
  String get activity_history_title => pseudoize(_inner.activity_history_title);
  @override
  String get irrigation_soil_moisture => pseudoize(_inner.irrigation_soil_moisture);
  @override
  String get irrigation_water_today => pseudoize(_inner.irrigation_water_today);
  @override
  String get irrigation_last_irrigation => pseudoize(_inner.irrigation_last_irrigation);
  @override
  String get irrigation_schedule_tile => pseudoize(_inner.irrigation_schedule_tile);
  @override
  String get irrigation_zone_tile => pseudoize(_inner.irrigation_zone_tile);
  @override
  String get irrigation_usage_tile => pseudoize(_inner.irrigation_usage_tile);
  @override
  String get irrigation_settings_tile => pseudoize(_inner.irrigation_settings_tile);
  @override
  String get irrigation_log_btn => pseudoize(_inner.irrigation_log_btn);
  @override
  String get irrigation_recommendation => pseudoize(_inner.irrigation_recommendation);
  @override
  String get irrigation_moisture_trend => pseudoize(_inner.irrigation_moisture_trend);
  @override
  String get irrigation_no_trend => pseudoize(_inner.irrigation_no_trend);
  @override
  String get irrigation_plot_label => pseudoize(_inner.irrigation_plot_label);
  @override
  String get irrigation_litres_label => pseudoize(_inner.irrigation_litres_label);
  @override
  String get irrigation_minutes_label => pseudoize(_inner.irrigation_minutes_label);
  @override
  String get irrigation_method_label => pseudoize(_inner.irrigation_method_label);
  @override
  String get irrigation_note_label => pseudoize(_inner.irrigation_note_label);
  @override
  String get irrigation_saving => pseudoize(_inner.irrigation_saving);
  @override
  String get irrigation_save_log => pseudoize(_inner.irrigation_save_log);
  @override
  String get irrigation_schedule_title => pseudoize(_inner.irrigation_schedule_title);
  @override
  String get irrigation_new_reminder => pseudoize(_inner.irrigation_new_reminder);
  @override
  String get irrigation_reminder_title => pseudoize(_inner.irrigation_reminder_title);
  @override
  String get irrigation_reminder_time => pseudoize(_inner.irrigation_reminder_time);
  @override
  String get irrigation_no_reminders => pseudoize(_inner.irrigation_no_reminders);
  @override
  String get irrigation_zone_control => pseudoize(_inner.irrigation_zone_control);
  @override
  String get irrigation_no_farm_plots => pseudoize(_inner.irrigation_no_farm_plots);
  @override
  String get irrigation_water_usage => pseudoize(_inner.irrigation_water_usage);
  @override
  String get irrigation_today_log => pseudoize(_inner.irrigation_today_log);
  @override
  String get irrigation_last_7d_log => pseudoize(_inner.irrigation_last_7d_log);
  @override
  String get irrigation_no_logs_yet => pseudoize(_inner.irrigation_no_logs_yet);
  @override
  String get irrigation_settings_title => pseudoize(_inner.irrigation_settings_title);
  @override
  String get irrigation_soil_type => pseudoize(_inner.irrigation_soil_type);
  @override
  String get irrigation_method => pseudoize(_inner.irrigation_method);
  @override
  String get irrigation_flow_rate => pseudoize(_inner.irrigation_flow_rate);
  @override
  String get irrigation_save_settings => pseudoize(_inner.irrigation_save_settings);
  @override
  String get cond_clear_sky => pseudoize(_inner.cond_clear_sky);
  @override
  String get cond_partly_cloudy => pseudoize(_inner.cond_partly_cloudy);
  @override
  String get cond_overcast => pseudoize(_inner.cond_overcast);
  @override
  String get cond_foggy => pseudoize(_inner.cond_foggy);
  @override
  String get cond_drizzle => pseudoize(_inner.cond_drizzle);
  @override
  String get cond_rain => pseudoize(_inner.cond_rain);
  @override
  String get cond_thunderstorm => pseudoize(_inner.cond_thunderstorm);
  @override
  String get cond_snow => pseudoize(_inner.cond_snow);
  @override
  String get cond_mixed => pseudoize(_inner.cond_mixed);
  @override
  String get cond_unavailable => pseudoize(_inner.cond_unavailable);
  @override
  String get src_live => pseudoize(_inner.src_live);
  @override
  String get src_cached => pseudoize(_inner.src_cached);
  @override
  String get src_stale_cached => pseudoize(_inner.src_stale_cached);
  @override
  String get src_demo => pseudoize(_inner.src_demo);
  @override
  String get src_unavailable => pseudoize(_inner.src_unavailable);
  @override
  String get irr_status_today => pseudoize(_inner.irr_status_today);
  @override
  String get irr_status_within_24h => pseudoize(_inner.irr_status_within_24h);
  @override
  String get irr_status_not_needed => pseudoize(_inner.irr_status_not_needed);
  @override
  String get irr_status_insufficient => pseudoize(_inner.irr_status_insufficient);
  @override
  String get stage_seedling => pseudoize(_inner.stage_seedling);
  @override
  String get stage_vegetative => pseudoize(_inner.stage_vegetative);
  @override
  String get stage_flowering => pseudoize(_inner.stage_flowering);
  @override
  String get stage_fruiting => pseudoize(_inner.stage_fruiting);
  @override
  String get stage_harvest => pseudoize(_inner.stage_harvest);
  @override
  String get stage_tillering => pseudoize(_inner.stage_tillering);
  @override
  String get stage_panicle => pseudoize(_inner.stage_panicle);
  @override
  String get crop_tomato => pseudoize(_inner.crop_tomato);
  @override
  String get crop_green_gram => pseudoize(_inner.crop_green_gram);
  @override
  String get crop_black_gram => pseudoize(_inner.crop_black_gram);
  @override
  String get crop_maize => pseudoize(_inner.crop_maize);
  @override
  String get crop_rice => pseudoize(_inner.crop_rice);
  @override
  String get crop_wheat => pseudoize(_inner.crop_wheat);
  @override
  String get crop_cotton => pseudoize(_inner.crop_cotton);
  @override
  String get crop_chilli => pseudoize(_inner.crop_chilli);
  @override
  String get crop_onion => pseudoize(_inner.crop_onion);
  @override
  String get crop_other => pseudoize(_inner.crop_other);
  @override
  String get severity_high => pseudoize(_inner.severity_high);
  @override
  String get severity_medium => pseudoize(_inner.severity_medium);
  @override
  String get severity_low => pseudoize(_inner.severity_low);
  @override
  String get err_timeout => pseudoize(_inner.err_timeout);
  @override
  String get err_network => pseudoize(_inner.err_network);
  @override
  String get err_rate_limit => pseudoize(_inner.err_rate_limit);
  @override
  String get err_ai_failed => pseudoize(_inner.err_ai_failed);
  @override
  String get err_missing_api_url => pseudoize(_inner.err_missing_api_url);
  @override
  String get err_generic => pseudoize(_inner.err_generic);
  @override
  String get treatment_translation_pending => pseudoize(_inner.treatment_translation_pending);
  @override
  String get treatment_english_only => pseudoize(_inner.treatment_english_only);
  @override
  String homeGreetingMorning(String name) => pseudoize(_inner.homeGreetingMorning(name));
  @override
  String homeGreetingAfternoon(String name) => pseudoize(_inner.homeGreetingAfternoon(name));
  @override
  String homeGreetingEvening(String name) => pseudoize(_inner.homeGreetingEvening(name));
  @override
  String myFarmPlotCount(int count) => pseudoize(_inner.myFarmPlotCount(count));
  @override
  String myFarmAreaLabel(String area, String unit) => pseudoize(_inner.myFarmAreaLabel(area, unit));
  @override
  String farmBrainContextSummary(String farmName, int plotCount) => pseudoize(_inner.farmBrainContextSummary(farmName, plotCount));
  @override
  String home_weather_unavailable_reason(String reason) => pseudoize(_inner.home_weather_unavailable_reason(reason));
  @override
  String home_updated_at(String time) => pseudoize(_inner.home_updated_at(time));
  @override
  String scan_usage_label(String amount) => pseudoize(_inner.scan_usage_label(amount));
  @override
  String scan_frequency_label(String freq) => pseudoize(_inner.scan_frequency_label(freq));
  @override
  String scan_phi_label(String phi) => pseudoize(_inner.scan_phi_label(phi));
  @override
  String farmbrain_powered_by(String context) => pseudoize(_inner.farmbrain_powered_by(context));
  @override
  String my_farm_no_sensors_note(String plotName) => pseudoize(_inner.my_farm_no_sensors_note(plotName));
  @override
  String plot_details_delete_body(String name) => pseudoize(_inner.plot_details_delete_body(name));
  @override
  String unit_acre(int count) => pseudoize(_inner.unit_acre(count));
  @override
  String unit_hectare(int count) => pseudoize(_inner.unit_hectare(count));
  @override
  String unit_cent(int count) => pseudoize(_inner.unit_cent(count));
  @override
  String irr_reason_missing_inputs(String missing) => pseudoize(_inner.irr_reason_missing_inputs(missing));
  @override
  String irr_reason_rain_covers_need(String rainMm, String crop, String needMm) => pseudoize(_inner.irr_reason_rain_covers_need(rainMm, crop, needMm));
  @override
  String irr_reason_moderate_deficit(String crop, String stage) => pseudoize(_inner.irr_reason_moderate_deficit(crop, stage));
  @override
  String irr_reason_today_deficit(String et0Mm, String crop, String stage) => pseudoize(_inner.irr_reason_today_deficit(et0Mm, crop, stage));
}

class _PseudoAppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _PseudoAppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.delegate.isSupported(locale);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(
      PseudoAppLocalizations(lookupAppLocalizations(locale)),
    );
  }

  @override
  bool shouldReload(_PseudoAppLocalizationsDelegate old) => true;
}
