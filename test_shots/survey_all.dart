// Pictures of every screen that opens without arguments, with a sample
// profile and without a backend. Looking aid, not a check:
// flutter test test_shots/survey_all.dart || true
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:weltenbibliothek/data/unseen.dart';
import 'package:weltenbibliothek/data/unseen_archive.dart';
import 'package:weltenbibliothek/data/unseen_world.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_archive_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_checker_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_people_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_world_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/unseen/unseen_screen.dart';
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/services/leaderboard_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_text.dart' show loadWBSymbols;
import 'package:weltenbibliothek/config/enhanced_app_themes.dart';
import 'package:weltenbibliothek/screens/energie/deine_muster_screen.dart' as ww1;
import 'package:weltenbibliothek/screens/vorhang/quellen_muster_screen.dart' as ww2;
import 'package:weltenbibliothek/screens/vorhang/symbol_ursprung_screen.dart' as ww3;
import 'package:weltenbibliothek/data/akten/akten_katalog.dart' as ak1;
import 'package:weltenbibliothek/screens/ursprung/alte_kulturen_screen.dart' as ak9;
import 'package:weltenbibliothek/data/heilkunde/pflanzen.dart' as hk7;
import 'package:weltenbibliothek/data/heilkunde/hausmittel.dart' as hk8;
import 'package:weltenbibliothek/screens/energie/mudras_screen.dart' as hk9;
import 'package:weltenbibliothek/screens/ursprung/heilkunde/heilkunde_screen.dart' as hk1;
import 'package:weltenbibliothek/screens/ursprung/heilkunde/pflanzen_screen.dart' as hk2;
import 'package:weltenbibliothek/screens/ursprung/heilkunde/hausmittel_screen.dart' as hk3;
import 'package:weltenbibliothek/screens/ursprung/heilkunde/wissen_screens.dart' as hk4;
import 'package:weltenbibliothek/screens/ursprung/heilkunde/hausapotheke_screen.dart' as hk5;
import 'package:weltenbibliothek/screens/ursprung/heilkunde/tagesplan_screen.dart' as hk6;
import 'package:weltenbibliothek/data/vorhang/mappen.dart' as vh1;
import 'package:weltenbibliothek/screens/vorhang/bilder_luegen_screen.dart' as vh6;
import 'package:weltenbibliothek/screens/vorhang/versuche_screen.dart' as vh5;
import 'package:weltenbibliothek/data/vorhang/koerpersprache.dart' as vh4;
import 'package:weltenbibliothek/screens/vorhang/gespraech_screen.dart' as vh2;
import 'package:weltenbibliothek/data/vorhang/gespraeche.dart' as vh3;
import 'package:weltenbibliothek/screens/shared/knowledge_reader_mode.dart' as ar1;
import 'package:weltenbibliothek/services/unified_knowledge_service.dart' as ar2;
import 'package:weltenbibliothek/screens/shared/akten/akten_screen.dart' as ak2;
import 'package:weltenbibliothek/data/versteckte_botschaften/kapitel.dart' as vb1;
import 'package:weltenbibliothek/data/versteckte_botschaften/dokumente.dart' as vb4;
import 'package:weltenbibliothek/screens/vorhang/botschaften/botschaften_screen.dart' as vb2;
import 'package:weltenbibliothek/services/botschaften_service.dart' as vb3;
import 'package:weltenbibliothek/services/spirit_muster.dart' as ww4;
import 'package:weltenbibliothek/services/welten_wissen_service.dart' as ww5;
import 'package:weltenbibliothek/widgets/energie/uebung_tag_karte.dart' as ww6;
import 'package:weltenbibliothek/widgets/goetter/lebendiger_gott.dart' as ww7;
import 'package:weltenbibliothek/screens/ursprung/alte_texte_screen.dart' as ww8;
import 'package:weltenbibliothek/screens/ursprung/wortlinie_screen.dart' as ww9;
import 'package:weltenbibliothek/data/ursprung/alte_texte.dart' as ur1;
import 'package:weltenbibliothek/data/ursprung/grosse_fragen.dart' as ur2;
import 'package:weltenbibliothek/screens/ursprung/grosse_fragen_screen.dart' as ur3;
import 'package:weltenbibliothek/screens/ursprung/planet/planetenmuster_screen.dart' as ur4;
import 'package:weltenbibliothek/screens/ursprung/draussen_screen.dart' as ww10;
import 'package:weltenbibliothek/widgets/welten/wissenskarte_blatt.dart' as ww11;
import 'package:weltenbibliothek/data/unified_map_data.dart' as ww12;
import 'package:latlong2/latlong.dart' as ww13;
import 'package:weltenbibliothek/screens/achievements_screen.dart' as s0;
import 'package:weltenbibliothek/screens/daily_challenges_screen.dart' as s3;
import 'package:weltenbibliothek/screens/energie/astral_journal_screen.dart' as s5;
import 'package:weltenbibliothek/screens/energie/calculators/affirmations_studio_screen.dart' as s6;
import 'package:weltenbibliothek/screens/energie/calculators/akasha_chronicle_screen.dart' as s7;
import 'package:weltenbibliothek/screens/energie/calculators/ancestral_work_tool_screen.dart' as s8;
import 'package:weltenbibliothek/screens/energie/calculators/animated_sacred_geometry_screen.dart' as s9;
import 'package:weltenbibliothek/screens/energie/calculators/archetype_calculator_screen.dart' as s10;
import 'package:weltenbibliothek/screens/energie/calculators/archetype_quiz_screen.dart' as s11;
import 'package:weltenbibliothek/screens/energie/calculators/audio_body_scan_screen.dart' as s12;
import 'package:weltenbibliothek/screens/energie/calculators/audio_meditation_screen.dart' as s13;
import 'package:weltenbibliothek/screens/energie/calculators/aura_quiz_screen.dart' as s14;
import 'package:weltenbibliothek/screens/energie/calculators/bind_rune_screen.dart' as s15;
import 'package:weltenbibliothek/screens/energie/calculators/biorhythm_chart_screen.dart' as s16;
import 'package:weltenbibliothek/screens/energie/calculators/biorhythm_compatibility_screen.dart' as s17;
import 'package:weltenbibliothek/screens/energie/calculators/birth_chart_360_screen.dart' as s18;
import 'package:weltenbibliothek/screens/energie/calculators/birthstone_matcher_screen.dart' as s19;
import 'package:weltenbibliothek/screens/energie/calculators/body_scan_tool_screen.dart' as s20;
import 'package:weltenbibliothek/screens/energie/calculators/chakra_calculator_screen.dart' as s21;
import 'package:weltenbibliothek/screens/energie/calculators/crystal_combiner_screen.dart' as s22;
import 'package:weltenbibliothek/screens/energie/calculators/crystal_finder_screen.dart' as s23;
import 'package:weltenbibliothek/screens/energie/calculators/dream_interpretation_tool_screen.dart' as s24;
import 'package:weltenbibliothek/screens/energie/calculators/dream_pattern_analysis_screen.dart' as s25;
import 'package:weltenbibliothek/screens/energie/calculators/epigenetik_coach_screen.dart' as s26;
import 'package:weltenbibliothek/screens/energie/calculators/everyday_numerology_screen.dart' as s27;
import 'package:weltenbibliothek/screens/energie/calculators/galdr_meditation_screen.dart' as s29;
import 'package:weltenbibliothek/screens/energie/calculators/gematria_calculator_screen.dart' as s30;
import 'package:weltenbibliothek/screens/energie/calculators/god_oracle_chat_screen.dart' as s31;
import 'package:weltenbibliothek/screens/energie/calculators/hermetic_calculator_screen.dart' as s32;
import 'package:weltenbibliothek/screens/energie/calculators/hermetic_reality_check_screen.dart' as s33;
import 'package:weltenbibliothek/screens/energie/calculators/human_design_bodygraph_screen.dart' as s34;
import 'package:weltenbibliothek/screens/energie/calculators/human_design_tool_screen.dart' as s35;
import 'package:weltenbibliothek/screens/energie/calculators/iching_oracle_screen.dart' as s36;
import 'package:weltenbibliothek/screens/energie/calculators/kabbalah_calculator_screen.dart' as s37;
import 'package:weltenbibliothek/screens/energie/calculators/lernreihen_index_screen.dart' as s38;
import 'package:weltenbibliothek/screens/energie/calculators/mantra_guide_screen.dart' as s39;
import 'package:weltenbibliothek/screens/energie/calculators/mantra_practice_screen.dart' as s40;
import 'package:weltenbibliothek/screens/energie/calculators/moon_calendar_tool_screen.dart' as s41;
import 'package:weltenbibliothek/screens/energie/calculators/my_crystals_screen.dart' as s42;
import 'package:weltenbibliothek/screens/energie/calculators/natal_chart_tool_screen.dart' as s43;
import 'package:weltenbibliothek/screens/energie/calculators/new_spirit_tool_screens.dart' as s44;
import 'package:weltenbibliothek/screens/energie/calculators/numerology_calculator_screen.dart' as s45;
import 'package:weltenbibliothek/screens/energie/calculators/numerology_quiz_screen.dart' as s46;
import 'package:weltenbibliothek/screens/energie/calculators/pendulum_oracle_screen.dart' as s47;
import 'package:weltenbibliothek/screens/energie/calculators/relationship_numerology_screen.dart' as s48;
import 'package:weltenbibliothek/screens/energie/calculators/runes_oracle_screen.dart' as s49;
import 'package:weltenbibliothek/screens/energie/calculators/sacred_geometry_constructor_screen.dart' as s50;
import 'package:weltenbibliothek/screens/energie/calculators/sacred_symbols_screen.dart' as s51;
import 'package:weltenbibliothek/screens/energie/calculators/shamanic_guided_journey_screen.dart' as s52;
import 'package:weltenbibliothek/screens/energie/calculators/shamanic_journey_tool_screen.dart' as s53;
import 'package:weltenbibliothek/screens/energie/calculators/spirit_profile_screen.dart' as s55;
import 'package:weltenbibliothek/screens/energie/calculators/synastry_chart_screen.dart' as s56;
import 'package:weltenbibliothek/screens/energie/calculators/tarot_lexicon_screen.dart' as s57;
import 'package:weltenbibliothek/screens/energie/calculators/tarot_oracle_screen.dart' as s58;
import 'package:weltenbibliothek/screens/energie/calculators/transformation_journey_screen.dart' as s60;
import 'package:weltenbibliothek/screens/energie/chakra_history_screen.dart' as s61;
import 'package:weltenbibliothek/screens/energie/chakra_hub_screen.dart' as s62;
import 'package:weltenbibliothek/screens/energie/chakra_scan_screen.dart' as s63;
import 'package:weltenbibliothek/screens/energie/crystal_library_screen.dart' as s64;
import 'package:weltenbibliothek/screens/energie/dream_journal_screen.dart' as s65;
import 'package:weltenbibliothek/screens/energie/energie_community_tab_modern.dart' as s66;
import 'package:weltenbibliothek/screens/energie/energie_karte_tab_pro.dart' as s67;
import 'package:weltenbibliothek/screens/energie/energie_recherche_screen.dart' as s68;
import 'package:weltenbibliothek/screens/energie/frequency_generator_screen.dart' as s69;
import 'package:weltenbibliothek/screens/energie/meditation_timer_screen.dart' as s70;
import 'package:weltenbibliothek/screens/energie/planetary_transit_screen.dart' as s73;
import 'package:weltenbibliothek/screens/energie/spirit_tab_modern.dart' as s74;
import 'package:weltenbibliothek/screens/energie/spirit_diary_screen.dart';
import 'package:weltenbibliothek/screens/energie/pair_screen.dart';
import 'package:weltenbibliothek/screens/energie/spirit_people_screen.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tool_host.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/screens/energie/tools/cosmic_energy_tools.dart' as s75;
import 'package:weltenbibliothek/screens/leaderboard_screen.dart' as s77;
import 'package:weltenbibliothek/screens/materie/community_tab_modern.dart' as s78;
import 'package:weltenbibliothek/screens/materie/critical_health_screen.dart' as s79;
import 'package:weltenbibliothek/screens/materie/event_predictor_screen.dart' as s80;
import 'package:weltenbibliothek/screens/materie/kaninchenbau/kaninchenbau_screen.dart' as s82;
import 'package:weltenbibliothek/screens/materie/kaninchenbau/screens/investigation_board_screen.dart' as s83;
import 'package:weltenbibliothek/screens/materie/kaninchenbau/screens/my_investigations_screen.dart' as s84;
import 'package:weltenbibliothek/screens/materie/materie_karte_tab_pro.dart' as s85;
import 'package:weltenbibliothek/screens/materie/power_network_mapper_screen.dart' as s86;
import 'package:weltenbibliothek/screens/materie/recherche_screen.dart' as s88;
import 'package:weltenbibliothek/screens/materie/tools/ai_detector_tool.dart' as s90;
import 'package:weltenbibliothek/screens/materie/tools/conflict_database_screen.dart' as s91;
import 'package:weltenbibliothek/screens/materie/tools/country_compare_tool.dart' as s92;
import 'package:weltenbibliothek/screens/materie/tools/crypto_tracker_tool.dart' as s93;
import 'package:weltenbibliothek/screens/materie/tools/cyber_threat_feed_screen.dart' as s94;
import 'package:weltenbibliothek/screens/materie/tools/domain_osint_tool.dart' as s95;
import 'package:weltenbibliothek/screens/materie/tools/economic_indicators_screen.dart' as s96;
import 'package:weltenbibliothek/screens/materie/tools/email_osint_tool.dart' as s97;
import 'package:weltenbibliothek/screens/materie/tools/eu_parliament_tracker_screen.dart' as s98;
import 'package:weltenbibliothek/screens/materie/tools/flight_tracker_screen.dart' as s99;
import 'package:weltenbibliothek/screens/materie/tools/gdelt_tone_screen.dart' as s100;
import 'package:weltenbibliothek/screens/materie/tools/geo_analysis_tool.dart' as s101;
import 'package:weltenbibliothek/screens/materie/tools/image_analysis_tool.dart' as s102;
import 'package:weltenbibliothek/screens/materie/tools/internet_outages_screen.dart' as s103;
import 'package:weltenbibliothek/screens/materie/tools/ip_osint_tool.dart' as s104;
import 'package:weltenbibliothek/screens/materie/tools/manipulation_analysis_screen.dart' as s105;
import 'package:weltenbibliothek/screens/materie/tools/osint_tools_hub.dart' as s106;
import 'package:weltenbibliothek/screens/materie/tools/person_osint_tool.dart' as s107;
import 'package:weltenbibliothek/screens/materie/tools/phone_osint_tool.dart' as s108;
import 'package:weltenbibliothek/screens/materie/tools/power_network_explorer_screen.dart' as s109;
import 'package:weltenbibliothek/screens/materie/tools/prediction_markets_screen.dart' as s110;
import 'package:weltenbibliothek/screens/materie/tools/propaganda_compare_screen.dart' as s111;
import 'package:weltenbibliothek/screens/materie/tools/study_analyst_screen.dart' as s112;
import 'package:weltenbibliothek/screens/materie/tools/travel_advisories_screen.dart' as s113;
import 'package:weltenbibliothek/screens/materie/tools/version_watcher_screen.dart' as s114;
import 'package:weltenbibliothek/screens/materie/tools/world_event_radar_screen.dart' as s115;
import 'package:weltenbibliothek/screens/materie/ufo_sightings_screen.dart' as s116;
import 'package:weltenbibliothek/screens/mentor_tour_screen.dart' as s117;
import 'package:weltenbibliothek/screens/portal_home_screen.dart' as s118;
import 'package:weltenbibliothek/screens/profile_settings_screen.dart' as s119;
import 'package:weltenbibliothek/screens/research/additional_sources_screen.dart' as s120;
import 'package:weltenbibliothek/screens/research/cross_reference_screen.dart' as s121;
import 'package:weltenbibliothek/screens/research/document_archive_screen.dart' as s122;
import 'package:weltenbibliothek/screens/research/epstein_files_simple.dart' as s123;
import 'package:weltenbibliothek/screens/research/research_hub_screen.dart' as s124;
import 'package:weltenbibliothek/screens/research/timeline_screen.dart' as s125;
import 'package:weltenbibliothek/screens/settings/push_preferences_screen.dart' as s127;
import 'package:weltenbibliothek/screens/shared/artifact_collection_screen.dart' as s128;
import 'package:weltenbibliothek/screens/shared/avatar_screen.dart' as s129;
import 'package:weltenbibliothek/screens/shared/destiny_card_screen.dart' as s131;
import 'package:weltenbibliothek/screens/energie/energie_day_screen.dart' as n1;
import 'package:weltenbibliothek/screens/shared/world_posts_screen.dart' as n5;
import 'package:weltenbibliothek/screens/shared/world_learn_screen.dart' as n2;
import 'package:weltenbibliothek/screens/shared/world_saved_screen.dart' as n3;
import 'package:weltenbibliothek/screens/shared/world_news_screen.dart' as n4;
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart' as nt;
import 'package:weltenbibliothek/screens/shared/global_bookmarks_screen.dart' as s132;
import 'package:weltenbibliothek/screens/shared/global_profile_dashboard.dart' as s133;
import 'package:weltenbibliothek/screens/shared/guild_list_screen.dart' as s134;
import 'package:weltenbibliothek/screens/shared/onboarding_enhanced_screen.dart' as s135;
import 'package:weltenbibliothek/screens/shared/onboarding_screen.dart' as s136;
import 'package:weltenbibliothek/screens/shared/secret_library_screen.dart' as s137;
import 'package:weltenbibliothek/screens/shared/update_history_screen.dart' as s138;
import 'package:weltenbibliothek/screens/ursprung/quantenphysik_screen.dart' as s140;
import 'package:weltenbibliothek/screens/ursprung/tools/breath_hold_timer_screen.dart' as s141;
import 'package:weltenbibliothek/screens/ursprung/tools/breathmaster_screen.dart' as s142;
import 'package:weltenbibliothek/screens/shared/abschluss_pruefung_screen.dart' as lp1;
import 'package:weltenbibliothek/services/branch_boss_test_service.dart' as lp2;
import 'package:weltenbibliothek/services/lektion_fragen.dart' as lp3;
import 'package:weltenbibliothek/screens/energie/frequenz_regler_screen.dart' as s143;
import 'package:weltenbibliothek/screens/energie/merkaba_screen.dart' as s143b;
import 'package:weltenbibliothek/screens/energie/enneagramm_screen.dart' as s143c;
import 'package:weltenbibliothek/screens/energie/ikigai_screen.dart' as s143d;
import 'package:weltenbibliothek/screens/energie/handlinien_screen.dart' as s143e;
import 'package:weltenbibliothek/screens/energie/krafttiere_screen.dart' as s143f;
import 'package:weltenbibliothek/screens/energie/goetter_stammbaum_screen.dart' as s143g;
import 'package:weltenbibliothek/screens/energie/runen_schatz_screen.dart' as s143h;
import 'package:weltenbibliothek/screens/ursprung/tools/gateway_room_screen.dart' as s144;
import 'package:weltenbibliothek/screens/ursprung/tools/origin_tools.dart' as s145;
import 'package:weltenbibliothek/screens/ursprung/tools/reality_architect_screen.dart' as s146;
import 'package:weltenbibliothek/screens/ursprung/tools/rv_trainer_screen.dart' as s147;
import 'package:weltenbibliothek/screens/ursprung/ursprung_chat_tab.dart' as s148;
import 'package:weltenbibliothek/screens/ursprung/ursprung_community_tab.dart' as s149;
import 'package:weltenbibliothek/screens/ursprung/ursprung_home_tab.dart' as s150;
import 'package:weltenbibliothek/screens/ursprung/ursprung_map_tab.dart' as s151;
import 'package:weltenbibliothek/screens/ursprung/ursprung_modules_screen.dart' as s152;
import 'package:weltenbibliothek/screens/ursprung/ursprung_research_tab.dart' as s153;
import 'package:weltenbibliothek/screens/ursprung/ursprung_timeline_screen.dart' as s154;
import 'package:weltenbibliothek/screens/vorhang/tools/koerpersprache_decoder_screen.dart' as s155;
import 'package:weltenbibliothek/screens/vorhang/tools/power_tools.dart' as s156;
import 'package:weltenbibliothek/screens/vorhang/vorhang_community_tab.dart' as s157;
import 'package:weltenbibliothek/screens/vorhang/vorhang_home_tab.dart' as s158;
import 'package:weltenbibliothek/screens/vorhang/vorhang_map_tab.dart' as s159;
import 'package:weltenbibliothek/widgets/karten/karten_ort_seite.dart' as ks1;
import 'package:weltenbibliothek/screens/vorhang/vorhang_research_tab.dart' as s161;
import 'package:weltenbibliothek/screens/vorhang/vorhang_symbol_decoder_screen.dart' as s162;
import 'package:weltenbibliothek/data/symbole/symbol_lexikon.dart' as sy1;
import 'package:weltenbibliothek/screens/vorhang/symbole/symbol_liste_screen.dart' as sy2;
import 'package:weltenbibliothek/screens/vorhang/symbole/symbol_detail_screen.dart' as sy3;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weltenbibliothek/screens/energie_world_screen.dart';
import 'package:weltenbibliothek/screens/materie/claim_check_screen.dart';
import 'package:weltenbibliothek/screens/materie/world_today_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/nature_place_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/see_through_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/vorhang_world_screen.dart';

import 'memory_database.dart';
import 'package:flutter/material.dart' as lm;
import 'package:weltenbibliothek/data/besondere_orte.dart' as m2o;
import 'package:weltenbibliothek/data/erklaert/enthuellungen.dart' as m2e;
import 'package:weltenbibliothek/data/erklaert/erklaert_katalog.dart' as m2k;
import 'package:weltenbibliothek/screens/easter_egg/geheime_karte_screen.dart' as m2g;
import 'package:weltenbibliothek/screens/easter_egg/hidden_facts_screen.dart' as m2f;
import 'package:weltenbibliothek/screens/materie/verstehen_screen.dart' as m2v;
import 'package:weltenbibliothek/screens/shared/erklaert/erklaert_screen.dart' as m2s;
import 'package:weltenbibliothek/screens/shared/vier_linsen_screen.dart' as m2l;
import 'package:weltenbibliothek/services/cross_world_topics_service.dart' as m2c;
import 'package:weltenbibliothek/data/lehre/lehre_48_gesetze.dart' as l48;
import 'package:weltenbibliothek/screens/shared/lehre_screens.dart' as ls;
import 'package:weltenbibliothek/screens/materie/home_tab_v5.dart' as mh;
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart' as lt;
import 'package:weltenbibliothek/widgets/visualisierung/wb_photo_network.dart' as pn;
import 'package:weltenbibliothek/screens/vorhang/manipulation_detector_screen.dart' as mdet;
import 'package:weltenbibliothek/screens/materie/spurensuche_screen.dart' as spur;
import 'package:weltenbibliothek/services/spurensuche_service.dart' as spur_svc;
import 'spur_fixture.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_ermitteln_screen.dart' as te1;
import 'package:weltenbibliothek/screens/materie/tresor/tresor_geld_screen.dart' as te2;
import 'package:weltenbibliothek/screens/materie/tresor/tresor_zeugen_screen.dart' as te3;
import 'package:weltenbibliothek/screens/materie/tresor/tresor_panorama_screen.dart' as te4;
import 'package:weltenbibliothek/data/tresor/tresor_ermitteln.dart' as te5;
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart' as te6;
import 'tresor_ermitteln_fixture.dart' as te7;
import 'package:weltenbibliothek/screens/materie/recherche_tief/aenderungen_screen.dart' as rt_diff;
import 'package:weltenbibliothek/screens/materie/recherche_tief/beobachten_screen.dart' as rt_watch;
import 'package:weltenbibliothek/screens/materie/recherche_tief/live_rueckblick_screen.dart' as rt_live;
import 'package:weltenbibliothek/screens/materie/recherche_tief/partner_screen.dart' as rt_partner;
import 'package:weltenbibliothek/screens/materie/recherche_tief/tiefer_graben_screen.dart' as rt_tief;
import 'package:weltenbibliothek/screens/materie/recherche_tief/video_kapitel_screen.dart' as rt_video;
import 'package:weltenbibliothek/services/recherche_abo_service.dart' as rt_abo;
import 'package:weltenbibliothek/services/recherche_tief_service.dart' as rt_svc;
import 'package:weltenbibliothek/services/youtube_service.dart' as rt_yt;
import 'tief_fixture.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'buecher_fixture.dart';
import 'seiten_bilder.dart';
import 'package:weltenbibliothek/data/buecher/buch_katalog.dart' as bk;
import 'package:weltenbibliothek/screens/shared/unified_knowledge_tab.dart' as bwt;
import 'package:weltenbibliothek/screens/wissen/buecher/buchseite.dart' as bs;
import 'package:weltenbibliothek/screens/wissen/buecher/leser.dart' as bl;
import 'package:weltenbibliothek/screens/wissen/buecher/leser_blaetter.dart' as blb;
import 'package:weltenbibliothek/screens/wissen/buecher/papier.dart' as bp;
import 'package:weltenbibliothek/screens/wissen/buecher/regal.dart' as br;
import 'package:weltenbibliothek/services/buecher_service.dart' as bsv;
import 'package:weltenbibliothek/screens/onboarding/welcome_tour_screen.dart' as tour;
import 'package:weltenbibliothek/screens/onboarding/whats_new_screen.dart' as wnew;
import 'package:weltenbibliothek/screens/onboarding/world_intro.dart' as wintro;
import 'package:weltenbibliothek/services/live_tools.dart' as lv;
import 'package:weltenbibliothek/services/live_tools_service.dart' as lvs;
import 'package:weltenbibliothek/widgets/live/live_picture.dart' as lvp;
import 'package:weltenbibliothek/widgets/live/live_tools_panels.dart' as lvt;
import 'package:http/http.dart' as wh;
import 'package:http/testing.dart' as wht;
import 'package:weltenbibliothek/screens/energie/home_tab_v5.dart' as eh;
import 'package:weltenbibliothek/data/jahresfeste.dart' as jl;
import 'package:weltenbibliothek/data/raunaechte.dart' as jl;
import 'package:weltenbibliothek/services/jahreslauf.dart' as jl;
import 'package:weltenbibliothek/screens/energie/calculators/haeuser_screen.dart' as jl;
import 'package:weltenbibliothek/screens/energie/jahreslauf/jahresfest_screen.dart' as jl;
import 'package:weltenbibliothek/screens/energie/jahreslauf/jahreslauf_screen.dart' as jl;
import 'package:weltenbibliothek/screens/energie/jahreslauf/raunacht_screen.dart' as jl;
import 'package:weltenbibliothek/screens/energie/jahreslauf/raunaechte_screen.dart' as jl;
import 'package:weltenbibliothek/screens/energie/jahreslauf/sternnamen_screen.dart' as jl;
import 'package:weltenbibliothek/screens/wissen/begriff_screen.dart' as wb;
import 'package:weltenbibliothek/screens/wissen/lernkarten_screen.dart' as wl;
import 'package:weltenbibliothek/screens/wissen/wissen_luecken_section.dart' as wlu;
import 'package:weltenbibliothek/screens/wissen/wissen_screen.dart' as ws;
import 'package:weltenbibliothek/services/wissen_service.dart' as wsvc;
import 'package:weltenbibliothek/screens/shared/notification_center_screen.dart'
    as sn;
import 'package:weltenbibliothek/widgets/global_search_sheet.dart' as sg;
import 'package:weltenbibliothek/widgets/wissen/mentor_begleiter.dart' as wmb;

// Sample answers of the library memory, so the pictures need no backend.
const _wissenFundstellen = [
  {
    'id': 1,
    'welt': 'vorhang',
    'titel': 'Hermetik: Wie oben, so unten',
    'ort': {'art': 'vorhang_modul', 'code': 'V-07'},
    'auszug': 'Die Smaragdtafel fasst die hermetische Lehre in wenigen Sätzen.',
    'beleg': {'stufe': 'berichtet', 'grund': 'Überliefert, Herkunft unsicher.'},
  },
  {
    'id': 2,
    'welt': 'ursprung',
    'titel': 'Alchemie als frühe Chemie',
    'ort': {'art': 'ursprung_modul', 'code': 'U-03'},
    'auszug': 'Viele Laborverfahren stammen aus alchemistischen Werkstätten.',
    'beleg': {'stufe': 'belegt', 'grund': 'Durch Handschriften gut belegt.'},
  },
];

wsvc.WissenService _wissenFake() => wsvc.WissenService(
      baseUrl: 'https://wissen.test',
      client: wht.MockClient((r) async {
        if (r.url.path.endsWith('/frage')) {
          return wh.Response(
            jsonEncode({
              'nichts': false,
              'saetze': [
                {
                  'text': 'Beide gehen davon aus, dass sich Stoff und Geist entsprechen.',
                  'quellen': [1]
                },
                {
                  'text': 'Die Alchemie setzte diese Idee in Werkstätten praktisch um.',
                  'quellen': [2]
                },
              ],
              'fundstellen': _wissenFundstellen,
              'beleg': {
                'stufe': 'umstritten',
                'grund': 'Fachleute deuten den Zusammenhang unterschiedlich.'
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return wh.Response(
          jsonEncode({'treffer': _wissenFundstellen, 'art': 'bedeutung'}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );


Future<void> _font(String family, String file) async {
  final bytes = File('${Platform.environment['FLUTTER_ROOT']}'
          '/bin/cache/artifacts/material_fonts/$file')
      .readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes))))
      .load();
}

/// Puts the sample book in place before a page of the library is built.
Widget _buecher(Widget Function() seite, [String papier = 'hell']) {
  bsv.BuecherService.instance = BeispielBuecher(papier);
  return seite();
}

Widget _regal(String welt, {bool liste = false}) => _buecher(() => Material(
      color: const Color(0xFF15110D),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 32),
        child: br.BuecherBereich(welt: welt, liste: liste),
      ),
    ));

void main() {
  final screens = <String, Widget Function()>{
    'world_vorhang': () => const ProviderScope(child: VorhangWorldScreen()),
    'world_energie': () => const ProviderScope(child: EnergieWorldScreen()),
    'claim_check': () => const ClaimCheckScreen(),
    'world_today': () => const WorldTodayScreen(),
    'nature_places': () => const NaturePlacesScreen(),
    'unseen': () => const UnseenScreen(),
    'unseen_places': () => const UnseenListScreen(title: 'Spukorte', entries: unseenPlaces),
    'unseen_being': () => UnseenEntryScreen(entry: unseenBeings.first),
    'unseen_case': () => UnseenEntryScreen(entry: unseenCases.first),
    'unseen_checker': () => const UnseenCheckerScreen(),
    'unseen_pictures': () => ArchivePicturesScreen(title: 'Alte Aufnahmen', pictures: archivePictures),
    'unseen_picture': () => ArchivePictureScreen(picture: archivePictures[11]),
    'unseen_quiz': () => const ArchiveQuizScreen(),
    'unseen_listen': () => ArchiveListenScreen(item: archiveAudiobooks.first),
    'unseen_files': () => const ArchiveItemsScreen(title: 'Geheimakten', items: archiveFiles),
    'unseen_read': () => ArchiveReadScreen(item: archiveFiles.first),
    'unseen_beings': () => const UnseenListScreen(title: 'Lexikon der Wesen', entries: unseenBeings, arten: unseenArten),
    'unseen_legends': () => const LegendsScreen(),
    'unseen_same': () => SameBeingScreen(group: sameBeings.first),
    'unseen_world': () => const HauntedWorldScreen(),
    'raetsel_ufo': () => ak2.AktenBereichScreen(
        world: lt.WBWorld.materie,
        bereich: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'raetsel_ufo')),
    'raetsel_wunder': () => ak2.AktenThemaScreen(world: lt.WBWorld.vorhang, thema: ak1.aktenUebernatuerlich[5].themen.first),
    'unseen_today': () => const EarthTodayScreen(),
    'unseen_magnet': () => const MagnetScreen(),
    'unseen_stories': () => const UnseenStoriesScreen(),
    'unseen_hour': () => const GhostHourScreen(),
    'unseen_ask': () => const AskArchiveScreen(),
    'see_through': () => const SeeThroughScreen(),
    'achievements': () => const s0.AchievementsScreen(),
    'daily_challenges': () => const s3.DailyChallengesScreen(),
    'astral_journal': () => const s5.AstralJournalScreen(),
    'affirmations_studio': () => const s6.AffirmationsStudioScreen(),
    'akasha_chronicle': () => const s7.AkashaChronicleScreen(),
    'ancestral_work_tool': () => const s8.AncestralWorkToolScreen(),
    'animated_sacred_geometry': () => const s9.AnimatedSacredGeometryScreen(),
    'archetype_calculator': () => const s10.ArchetypeCalculatorScreen(),
    'archetype_quiz': () => const s11.ArchetypeQuizScreen(),
    'audio_body_scan': () => const s12.AudioBodyScanScreen(),
    'audio_meditation': () => const s13.AudioMeditationScreen(),
    'aura_quiz': () => const s14.AuraQuizScreen(),
    'bind_rune': () => const s15.BindRuneScreen(),
    'biorhythm_chart': () => const s16.BiorhythmChartScreen(),
    'biorhythm_compatibility': () => const s17.BiorhythmCompatibilityScreen(),
    'birth_chart_360': () => const s18.BirthChart360Screen(),
    'birthstone_matcher': () => const s19.BirthstoneMatcherScreen(),
    'body_scan_tool': () => const s20.BodyScanToolScreen(),
    'chakra_calculator': () => const s21.ChakraCalculatorScreen(),
    'crystal_combiner': () => const s22.CrystalCombinerScreen(),
    'crystal_finder': () => const s23.CrystalFinderScreen(),
    'dream_interpretation_tool': () => const s24.DreamInterpretationToolScreen(),
    'dream_pattern_analysis': () => const s25.DreamPatternAnalysisScreen(),
    'epigenetik_coach': () => const s26.EpigenetikCoachScreen(),
    'everyday_numerology': () => const s27.EverydayNumerologyScreen(),
    'galdr_meditation': () => const s29.GaldrMeditationScreen(),
    'gematria_calculator': () => const s30.GematriaCalculatorScreen(),
    'god_oracle_chat': () => const s31.GodOracleChatScreen(),
    'hermetic_calculator': () => const s32.HermeticCalculatorScreen(),
    'hermetic_reality_check': () => const s33.HermeticRealityCheckScreen(),
    'human_design_bodygraph': () => const s34.HumanDesignBodyGraphScreen(),
    'human_design_tool': () => const s35.HumanDesignToolScreen(),
    'iching_oracle': () => const s36.IChingOracleScreen(),
    'kabbalah_calculator': () => const s37.KabbalahCalculatorScreen(),
    'lernreihen_index': () => const s38.LernreihenIndexScreen(),
    'mantra_guide': () => const s39.MantraGuideScreen(),
    'mantra_practice': () => const s40.MantraPracticeScreen(),
    'moon_calendar_tool': () => const s41.MoonCalendarToolScreen(),
    'my_crystals': () => const s42.MyCrystalsScreen(),
    'natal_chart_tool': () => const s43.NatalChartToolScreen(),
    'numerology_calculator': () => const s45.NumerologyCalculatorScreen(),
    'numerology_quiz': () => const s46.NumerologyQuizScreen(),
    'pendulum_oracle': () => const s47.PendulumOracleScreen(),
    'relationship_numerology': () => const s48.RelationshipNumerologyScreen(),
    'runes_oracle': () => const s49.RunesOracleScreen(),
    'runes_oracle_result': () => const s49.RunesOracleScreen(),
    'tarot_oracle_result': () => const s58.TarotOracleScreen(),
    'birth_chart_360_result': () => const s18.BirthChart360Screen(),
    'sacred_geometry_constructor': () => const s50.SacredGeometryConstructorScreen(),
    'sacred_symbols': () => const s51.SacredSymbolsScreen(),
    'shamanic_guided_journey': () => const s52.ShamanicGuidedJourneyScreen(),
    'shamanic_journey_tool': () => const s53.ShamanicJourneyToolScreen(),
    'spirit_profile': () => const s55.SpiritProfileScreen(),
    'synastry_chart': () => const s56.SynastryChartScreen(),
    'tarot_lexicon': () => const s57.TarotLexiconScreen(),
    'tarot_oracle': () => const s58.TarotOracleScreen(),
    'transformation_journey': () => const s60.TransformationJourneyScreen(),
    'chakra_history': () => const s61.ChakraHistoryScreen(),
    'chakra_hub': () => const s62.ChakraHubScreen(),
    'chakra_scan': () => const s63.ChakraScanScreen(),
    'chakra_scan_frage': () => const s63.ChakraScanScreen(),
    'chakra_scan_ergebnis': () => const s63.ChakraScanScreen(),
    'crystal_library': () => const s64.CrystalLibraryScreen(),
    'dream_journal': () => const s65.DreamJournalScreen(),
    'energie_community_tab_modern': () => const s66.EnergieCommunityTabModern(),
    'energie_karte_tab_pro': () => const s67.EnergieKarteTabPro(),
    'energie_recherche': () => const s68.EnergieRechercheScreen(),
    'frequency_generator': () => const s69.FrequencyGeneratorScreen(),
    'meditation_timer': () => const s70.MeditationTimerScreen(),
    'planetary_transit': () => const s73.PlanetaryTransitScreen(),
    'spirit_tab_modern': () => const s74.SpiritTabModern(),
    'spirit_diary': () => const SpiritDiaryScreen(),
    'spirit_people': () => const SpiritPeopleScreen(),
    'pair': () => SpiritPairScreen(
        person: SpiritPerson(
            id: 'p', firstName: 'Jonas', birthDate: DateTime(1988, 11, 3))),
    'tarot_day': () => const s44.TarotDailyDrawScreen(),
    'yoga': () => const s44.YogaAsanaGuideScreen(),
    'grounding': () => const s44.GroundingExercisesScreen(),
    'goddess_oracle': () => const s44.GoddessOracleScreen(),
    'crystals': () => const s44.CrystalDatabaseScreen(),
    'mantras': () => const s44.MantraLibraryScreen(),
    'spirit_host_synastry': () => SpiritToolHost(
        title: 'Tarot',
        screenOf: (_) => const s56.SynastryChartScreen()),
    'cosmic_energy_tools_moonphasescreen': () => const s75.MoonPhaseScreen(),
    'cosmic_energy_tools_schumannresonancescreen': () => const s75.SchumannResonanceScreen(),
    'cosmic_energy_tools_dailymantrascreen': () => const s75.DailyMantraScreen(),
    'leaderboard': () => const s77.LeaderboardScreen(),
    'community_tab_modern_materiecommunitytabmodern': () => const s78.MaterieCommunityTabModern(),
    'critical_health': () => const s79.CriticalHealthScreen(),
    'event_predictor': () => const s80.EventPredictorScreen(),
    'kaninchenbau': () => const s82.KaninchenbauScreen(),
    'lehre_bibliothek_vorhang': () =>
        const ls.LehreBibliothekScreen(world: lt.WBWorld.vorhang),
    'lehre_48_gesetze': () =>
        const ls.LehreScreen(world: lt.WBWorld.vorhang, lehre: l48.lehre48Gesetze),
    'lehre_lektion_1': () => const ls.LektionScreen(
        world: lt.WBWorld.vorhang, lehre: l48.lehre48Gesetze, index: 0),
    'materie_home': () => const mh.MaterieHomeTabV5(),
    // Every world start page with its mentor at the top.
    'energie_home': () => const eh.EnergieHomeTabV5(),
    'mentor_bereich_vorhang': () => const SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 120, 20, 20),
          child: wmb.MentorBereich(
            world: lt.WBWorld.vorhang,
            lage: wmb.MentorLage(faellig: 3),
          ),
        ),
    'wissen_frage': () => ws.WissenScreen(
          welt: 'vorhang',
          frage: 'Was verbindet Hermetik und Alchemie?',
          service: _wissenFake(),
          lokal: (_) async => const [],
        ),
    'wissen_begriff': () => wb.BegriffScreen(
          name: 'Hermetik',
          welt: 'vorhang',
          laden: () async => wsvc.WissenBegriffDetails(
            begriff: const wsvc.WissenBegriff(
              name: 'Hermetik',
              beschreibung: 'Lehre, die auf Hermes Trismegistos zurückgeführt wird.',
              welten: ['vorhang', 'ursprung'],
              anzahl: 7,
            ),
            fundstellen: [
              for (final f in _wissenFundstellen)
                wsvc.WissenTreffer.fromJson(f),
            ],
            verbunden: const [
              wsvc.WissenBegriff(name: 'Alchemie'),
              wsvc.WissenBegriff(name: 'Smaragdtafel'),
              wsvc.WissenBegriff(name: 'Paracelsus'),
            ],
          ),
        ),
    'wissen_lernkarten': () => const wl.LernkartenScreen(),
    'wissen_luecken': () => wlu.WissenLueckenSection(
          accent: const Color(0xFFE0C872),
          laden: () async => [
            wsvc.WissenLuecke('Wer schrieb die Kybalion?', 'vorhang', 4,
                DateTime(2026, 12, 11)),
            wsvc.WissenLuecke('Was ist ein Morphisches Feld?', 'ursprung', 2,
                DateTime(2026, 12, 10)),
          ],
          standLaden: () async =>
              {'abschnitte': 412, 'eingebettet': 398, 'begriffe': 1260},
        ),
    'detektor_leer': () => const mdet.ManipulationDetectorScreen(),
    'spur_leer': () => const spur.SpurensucheScreen(),
    'tour_1': () => tour.WelcomeTourScreen(onDone: () {}),
    'tour_3': () => tour.WelcomeTourScreen(onDone: () {}, startPage: 2),
    'neu_update': () => const wnew.WhatsNewScreen(),
    'intro_vorhang': () => const wintro.WorldIntroScreen(world: lt.WBWorld.vorhang),
    'intro_energie': () => const wintro.WorldIntroScreen(world: lt.WBWorld.energie),
    'spur_scholz': () => spur.SpurensucheScreen(
        initial: spur_svc.SpurResult.fromJson(
            jsonDecode(spurFixtureJson) as Map<String, dynamic>)),
    'detektor_beispiel': () => const mdet.ManipulationDetectorScreen(
        initialText: mdet.detectorExample),
    'tief_mindestlohn': () {
      final f = jsonDecode(tiefFixtureJson) as Map<String, dynamic>;
      return rt_tief.TieferGrabenScreen(
        store: _TiefShotStore(),
        initial: rt_tief.RtInitial(
          evidence: rt_svc.RtEvidence.fromJson(f['evidence'] as Map<String, dynamic>),
          conflicts: [
            for (final c in f['conflicts'] as List)
              rt_svc.RtConflict.fromJson(c as Map<String, dynamic>),
          ],
          counter: rt_svc.RtCounter.fromJson(f['counter'] as Map<String, dynamic>),
          leads: [
            for (final l in f['leads'] as List)
              rt_svc.RtLead.fromJson(l as Map<String, dynamic>),
          ],
          chain: rt_svc.RtChain.fromJson(f['chain'] as Map<String, dynamic>),
        ),
      );
    },
    'tief_leer': () => rt_tief.TieferGrabenScreen(store: _TiefShotStore()),
    'tief_beobachten': () => rt_watch.BeobachtenScreen(
          store: _TiefShotStore(),
          initial: [
            rt_abo.RtWatch(id: '1', topic: 'Mindestlohn', person: false,
                since: DateTime(2026, 11, 2), lastHit: DateTime(2026, 12, 10)),
            rt_abo.RtWatch(id: '2', topic: 'Olaf Scholz', person: true,
                since: DateTime(2026, 12, 1), lastHit: null),
          ],
        ),
    'tief_partner': () => rt_partner.PartnerScreen(
          store: _TiefShotStore(),
          initialInterests: const rt_abo.RtInterests(true, ['Mindestlohn', 'Volkswagen']),
          initialPartners: const [rt_abo.RtPartner('mira', ['Mindestlohn'])],
        ),
    'tief_aenderungen': () => rt_diff.AenderungenScreen(
          url: 'de.wikipedia.org/wiki/Mindestlohn',
          versions: [
            rt_diff.RtVersion('20261204083642', DateTime(2026, 12, 4)),
            rt_diff.RtVersion('20250426124009', DateTime(2025, 4, 26)),
          ],
          initial: rt_svc.RtDiff.fromJson(jsonDecode(tiefDiffJson) as Map<String, dynamic>),
        ),
    'tief_video': () => rt_video.VideoKapitelScreen(
          player: false,
          video: const rt_yt.YoutubeVideo(videoId: 'aaaaaaaaaaa', title: 'Die Schwebebahn',
              channel: '', thumbnail: '', published: '', description: ''),
          initial: rt_svc.RtVideo.fromJson(jsonDecode(tiefVideoJson) as Map<String, dynamic>),
        ),
    'tief_live': () => rt_live.LiveRueckblickScreen(
          world: 'materie',
          session: rt_live.RtLiveSession('Mindestlohn 2026', DateTime(2026, 12, 12, 20)),
          initial: rt_svc.RtLive.fromJson(jsonDecode(tiefLiveJson) as Map<String, dynamic>),
        ),

    // Shared live tools, as they float over the room.
    'live_tafel_materie': () => _liveShot('materie', 'board'),
    'live_pruefen_vorhang': () => _liveShot('vorhang', 'check'),
    'live_lesen_ursprung': () => _liveShot('ursprung', 'read'),
    'live_leute': () => _liveShot('materie', 'people'),
    'photo_network_demo': () => lm.Scaffold(
          body: pn.WBPhotoNetwork(
            nodes: [
              for (var i = 0; i < 14; i++)
                pn.WBNetNode(
                  id: 'n$i',
                  label: const ['Bundesbank', 'EZB', 'Blackrock', 'Siemens AG',
                    'Deutsche Bank', 'Allianz', 'Bundestag', 'Lobbyverband',
                    'Ministerium', 'Stiftung', 'Holding GmbH', 'Vorstand',
                    'Aufsichtsrat', 'Beratung'][i],
                  color: const [lm.Color(0xFFEC407A), lm.Color(0xFF42A5F5),
                    lm.Color(0xFFFFB74D)][i % 3],
                  fallbackPhoto: const [
                    'assets/images/tools/materie_personen.webp',
                    'assets/images/tools/materie_wirtschaft.webp',
                    'assets/images/tools/materie_netz.webp'][i % 3],
                  weight: i == 0 ? 1 : (i % 4) / 4,
                ),
            ],
            edges: [
              for (var i = 1; i < 14; i++) pn.WBNetEdge('n${i ~/ 3}', 'n$i'),
              pn.WBNetEdge('n2', 'n7'),
              pn.WBNetEdge('n5', 'n11'),
            ],
            onTap: (_) {},
          ),
        ),
    'investigation_board': () => const s83.InvestigationBoardScreen(),
    'my_investigations': () => const s84.MyInvestigationsScreen(),
    'materie_karte_tab_pro': () => const s85.MaterieKarteTabPro(),
    'power_network_mapper': () => const s86.PowerNetworkMapperScreen(),
    'recherche': () => const s88.RechercheScreen(),
    'ai_detector': () => const s90.AiDetectorTool(),
    'conflict_database': () => const s91.ConflictDatabaseScreen(),
    'country_compare': () => const s92.CountryCompareTool(),
    'crypto_tracker': () => const s93.CryptoTrackerTool(),
    'cyber_threat_feed': () => const s94.CyberThreatFeedScreen(),
    'domain_osint': () => const s95.DomainOsintTool(),
    'economic_indicators': () => const s96.EconomicIndicatorsScreen(),
    'email_osint': () => const s97.EmailOsintTool(),
    'eu_parliament_tracker': () => const s98.EuParliamentTrackerScreen(),
    'flight_tracker': () => const s99.FlightTrackerScreen(),
    'gdelt_tone': () => const s100.GdeltToneScreen(),
    'geo_analysis': () => const s101.GeoAnalysisTool(),
    'image_analysis': () => const s102.ImageAnalysisTool(),
    'internet_outages': () => const s103.InternetOutagesScreen(),
    'ip_osint': () => const s104.IpOsintTool(),
    'manipulation_analysis': () => const s105.ManipulationAnalysisScreen(),
    'osint_tools_hub': () => const s106.OsintToolsHub(),
    'person_osint': () => const s107.PersonOsintTool(),
    'phone_osint': () => const s108.PhoneOsintTool(),
    'power_network_explorer': () => const s109.PowerNetworkExplorerScreen(),
    'prediction_markets': () => const s110.PredictionMarketsScreen(),
    'propaganda_compare': () => const s111.PropagandaCompareScreen(),
    'study_analyst': () => const s112.StudyAnalystScreen(),
    'travel_advisories': () => const s113.TravelAdvisoriesScreen(),
    'version_watcher': () => const s114.VersionWatcherScreen(),
    'world_event_radar': () => const s115.WorldEventRadarScreen(),
    'ufo_sightings': () => const s116.UfoSightingsScreen(),
    'mentor_tour': () => const s117.MentorTourScreen(),
    'portal_home': () => const s118.PortalHomeScreen(),
    'profile_settings': () => const s119.ProfileSettingsScreen(),
    'additional_sources': () => const s120.AdditionalSourcesScreen(),
    'cross_reference': () => const s121.CrossReferenceScreen(),
    'document_archive': () => const s122.DocumentArchiveScreen(),
    'epstein_files_simple_epsteinfilessimplescreen': () => const s123.EpsteinFilesSimpleScreen(),
    'research_hub': () => const s124.ResearchHubScreen(),
    'timeline_researchtimelinescreen': () => const s125.ResearchTimelineScreen(),
    'enthuellung': () => s125.EnthuellungScreen(m2e.enthuellungen.first),
    'verstehen': () => const m2v.VerstehenScreen(),
    for (final b in m2k.alleErklaertBereiche) ...{
      'erklaert_${b.id}': () =>
          m2s.ErklaertBereichScreen(world: lt.WBWorld.materie, bereich: b),
      'erklaert_${b.id}_thema': () => m2s.ErklaertThemaScreen(
          world: lt.WBWorld.materie, bereich: b, thema: b.themen.first),
    },
    'verborgene_fakten': () => const m2f.HiddenFactsScreen(),
    'geheime_karte': () => const m2g.GeheimeKarteScreen(),
    'besonderer_ort': () => m2g.BesondererOrtScreen(m2o.besondereOrte.first,
        besucht: false, onBesucht: (_) {}),
    'vier_linsen': () => m2l.VierLinsenScreen(
        topic: m2c.CrossWorldTopicsService.ergaenzt(const []).first),
    'push_preferences': () => const s127.PushPreferencesScreen(),
    'artifact_collection': () => const s128.ArtifactCollectionScreen(),
    'avatar': () => const s129.AvatarScreen(),
    'destiny_card': () => const s131.DestinyCardScreen(),
    'world_posts': () => const n5.WorldPostsScreen(world: nt.WBWorld.materie),
    'energie_day': () => const n1.EnergieDayScreen(),
    'jahreslauf': () => jl.JahreslaufScreen(jetzt: DateTime(2026, 12, 20)),
    'raunaechte': () => jl.RaunaechteScreen(jetzt: DateTime(2026, 12, 24, 20)),
    'raunacht_5': () => jl.RaunachtScreen(
        nacht: jl.raunaechte(jl.RaunachtZaehlung.heiligabend, 2026)[4],
        saison: 2026),
    'jahresfest_winter': () => jl.JahresfestScreen(
        fest: jl.jahresfeste.last, tag: DateTime(2026, 12, 21)),
    'sternnamen': () => const jl.SternnamenScreen(),
    'horoskop_haeuser': () =>
        const jl.HaeuserScreen(planetHouses: {'sun': 10, 'moon': 4}),
    'deine_muster': () => ww1.DeineMusterScreen(eintraege: [
          for (final e in const [
            ['Numerologie', 'Lebenszahl', '5', 3],
            ['Geburtshoroskop 360°', 'Sonne', 'Schütze', 3],
            ['Numerologie', 'Persönliches Jahr', '4', 2],
            ['Human Design', 'Typ', 'Generator', 2],
            ['Kabbala', 'Sephira', '5', 1],
          ])
            ww4.MusterEintrag(
              tool: e[0] as String,
              label: e[1] as String,
              wert: e[2] as String,
              thema: ww4.themaFuer(e[2] as String),
              am: DateTime(2026, 12, 9 + (e[3] as int)),
            ),
        ]),
    'uebung_tag': () => Scaffold(
          backgroundColor: const Color(0xFF0B0B0D),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 60, 16, 24),
            children: [
              ww6.UebungTagKarte(
                  jetzt: DateTime(2026, 12, 12, 10, 30), ortSuchen: false),
            ],
          ),
        ),
    'lebendiger_gott': () => Scaffold(
          backgroundColor: const Color(0xFF0B0B0D),
          body: Center(
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final z in ww7.GottZustand.values)
                  ww7.LebendigerGott(
                    name: 'Isis',
                    gottId: 'isis',
                    accent: const Color(0xFFC9A84C),
                    fallbackEmoji: '🌙',
                    zustand: z,
                    sprechText: 'Ich höre dich. Erzähl mir mehr.',
                    size: 150,
                    videos: false,
                  ),
              ],
            ),
          ),
        ),
    'god_chat_isis': () {
      s31.GodOracleChatScreen.openWith = 'Isis';
      return const s31.GodOracleChatScreen();
    },
    'alte_texte': () => const ww8.AlteTexteScreen(),
    'alt_text': () => ww8.AltTextScreen(werk: ur1.altesWerk('ilias1')!),
    'alt_text_ohne_original': () =>
        ww8.AltTextScreen(werk: ur1.altesWerk('totenbuch')!),
    'grosse_frage': () =>
        ur3.GrosseFrageScreen(frage: ur2.grosseFragen.first),
    'spurenkarte': () => const ur3.SpurenkarteScreen(),
    'planetenmuster': () => const ur4.PlanetenMusterScreen(),
    'wortlinie': () => const ww9.WortlinieScreen(
          initial: ww5.WortLinie(
            wort: 'Ritual',
            gefunden: true,
            linie: [
              ww5.WortSchritt(sprache: 'Deutsch', wort: 'Ritual', bedeutung: 'feste Handlung, Brauch', quelle: 'Wiktionary', url: 'https://de.wiktionary.org/wiki/Ritual', beleg: ww5.Beleg.belegt),
              ww5.WortSchritt(sprache: 'Latein', wort: 'rituālis', bedeutung: 'den Brauch betreffend', quelle: 'Wiktionary', url: 'https://en.wiktionary.org/wiki/ritualis'),
              ww5.WortSchritt(sprache: 'Latein', wort: 'rītus', bedeutung: 'Brauch, heilige Handlung', quelle: 'Wiktionary', url: 'https://en.wiktionary.org/wiki/ritus'),
            ],
          ),
        ),
    'draussen': () => ww10.DraussenScreen(
          initialOrt: ('Harz, Brocken', 51.80, 10.62),
          jetzt: DateTime.utc(2026, 12, 12, 21),
          initialNatur: const ww5.NaturLive(
            wetter: ww5.NaturWetter(wetter: 'leichter Schnee', temperatur: -3, wolken: 90, wind: 24, feuchte: 93, tag: false, aufgang: '08:09', untergang: '16:08'),
            arten: [
              ww5.ArtFund(name: 'Kolkrabe', wiss: 'Corvus corax', datum: '10.12.2026', url: 'https://www.inaturalist.org'),
              ww5.ArtFund(name: 'Fichte', wiss: 'Picea abies', datum: '09.12.2026', url: 'https://www.inaturalist.org'),
            ],
            gbifFunde: 18234,
            gbifArten: 1650,
          ),
        ),
    'wissenskarte': () => Scaffold(
          backgroundColor: const Color(0xFF070605),
          body: ww11.WissenskarteBlatt(
            name: 'Externsteine',
            ort: const ww13.LatLng(51.869, 8.917),
            marker: ww12.buildUnifiedMarkers(),
            initialWissen: const ww5.OrtWissen(
              ereignisse: [
                ww5.OrtEreignis(jahr: 1093, titel: 'Erste Erwähnung', url: 'https://de.wikipedia.org/wiki/Externsteine', quelle: 'Wikipedia'),
                ww5.OrtEreignis(jahr: 1926, titel: 'Naturschutzgebiet', url: 'https://www.wikidata.org', quelle: 'Wikidata', entstanden: true),
              ],
              artikel: [ww5.OrtArtikel('Externsteine', 120, 'https://de.wikipedia.org/wiki/Externsteine')],
            ),
          ),
        ),
    'botschaften': () => const vb2.BotschaftenScreen(ohneTor: true),
    'akten_vorhang': () => const ak2.AktenUebersichtScreen(
        world: lt.WBWorld.vorhang, title: 'Akten', bereiche: ak1.aktenVorhang),
    'alte_kulturen': () => const ak9.AlteKulturenScreen(),
    'ursprung_bewusstsein': () => const ak9.BewusstseinScreen(),
    'akten_fabelwesen': () => ak2.AktenBereichScreen(
        world: lt.WBWorld.vorhang, bereich: ak1.aktenUebernatuerlich.first),
    'akten_bewusstsein': () => ak2.AktenBereichScreen(
        world: lt.WBWorld.energie, bereich: ak1.aktenEnergie.first),
    'akten_thema_meerjungfrau': () => ak2.AktenThemaScreen(
        world: lt.WBWorld.vorhang,
        thema: ak1.aktenUebernatuerlich.first.themen.first),
    'artikel_mat_001': () => ar1.KnowledgeReaderMode(
        world: 'vorhang',
        entry: ar2.UnifiedKnowledgeService.mitgelieferteArtikel
            .firstWhere((e) => e.id == 'mat_001')),
    'artikel_ene_049': () => ar1.KnowledgeReaderMode(
        world: 'energie',
        entry: ar2.UnifiedKnowledgeService.mitgelieferteArtikel
            .firstWhere((e) => e.id == 'ene_049')),
    'akten_geheime_orte': () => ak2.AktenBereichScreen(
        world: lt.WBWorld.materie,
        bereich: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'geheime_orte')),
    'akten_thema_orte': () => ak2.AktenThemaScreen(
        world: lt.WBWorld.materie,
        thema: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'geheime_orte').themen.first),
    'akten_thema_orden': () => ak2.AktenThemaScreen(
        world: lt.WBWorld.vorhang,
        thema: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'geheimbuende').themen.first),
    'akten_tesla': () => ak2.AktenBereichScreen(
        world: lt.WBWorld.materie,
        bereich: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'tesla')),
    'akten_thema_pharma': () => ak2.AktenThemaScreen(
        world: lt.WBWorld.materie,
        thema: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'pharma').themen.first),
    'akten_recht': () => ak2.AktenBereichScreen(
        world: lt.WBWorld.materie,
        bereich: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'recht')),
    'akten_deutschland': () => ak2.AktenBereichScreen(
        world: lt.WBWorld.materie,
        bereich: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'deutschland')),
    'akten_thema_rheinwiesen': () => ak2.AktenThemaScreen(
        world: lt.WBWorld.materie,
        thema: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'deutschland').themen[12]),
    'akten_schrank': () => ak2.AktenBereichScreen(
        world: lt.WBWorld.materie,
        bereich: ak1.alleAktenBereiche.firstWhere((b) => b.id == 'akten_schrank')),
    'botschaften_tor': () => vb2.BotschaftenScreen(geburt: () async => null),
    'botschaften_logen': () =>
        vb2.BotschaftKapitelScreen(kapitel: vb1.disneyKapitel[1]),
    'botschaft_reise': () =>
        const vb2.BotschaftThemaScreen(thema: vb4.themaSuedamerika),
    'botschaft_bernard_bianca': () => vb2.BotschaftFallScreen(
          fall: vb1.alleFaelle.firstWhere((f) => f.id == 'bernard_bianca'),
          initial: const vb3.BotschaftStimmen(eigene: 'zufall', summen: {'absicht': 12, 'zufall': 21, 'nichts': 7, 'unklar': 4}, gesamt: 44),
        ),
    'botschaft_arielle_cover': () => vb2.BotschaftFallScreen(
          fall: vb1.alleFaelle.firstWhere((f) => f.id == 'arielle_cover'),
          initial: const vb3.BotschaftStimmen(),
        ),
    'botschaft_loewen_staub': () => vb2.BotschaftFallScreen(
          fall: vb1.alleFaelle.firstWhere((f) => f.id == 'loewen_staub'),
          initial: const vb3.BotschaftStimmen(),
        ),
    'botschaft_sehtafel': () => vb2.BotschaftFallScreen(
          fall: vb1.alleFaelle.firstWhere((f) => f.id == 'sehtafel'),
          initial: const vb3.BotschaftStimmen(),
        ),
    'botschaft_club_33': () => vb2.BotschaftFallScreen(
          fall: vb1.alleFaelle.firstWhere((f) => f.id == 'club_33'),
          initial: const vb3.BotschaftStimmen(),
        ),
    'botschaft_kiste_abiff': () => vb2.BotschaftFallScreen(
          fall: vb1.alleFaelle.firstWhere((f) => f.id == 'kiste_abiff'),
          initial: const vb3.BotschaftStimmen(),
        ),
    'quellen_muster': () => const ww2.QuellenMusterScreen(
          initialListe: [
            ww5.QuelleKurz('Beispiel-Marke', 'marke', 7),
            ww5.QuelleKurz('Beispiel-Sender', 'sender', 4),
          ],
          initialMuster: ww5.QuellenMuster(
            quelle: 'Beispiel-Marke',
            genug: true,
            texte: 7,
            art: 'marke',
            techniken: [
              ww5.QuelleTechnik('zeitdruck', 'Zeitdruck', 5, 71),
              ww5.QuelleTechnik('knappheit', 'Künstlich knapp', 4, 57),
              ww5.QuelleTechnik('sozial', 'Alle machen das', 2, 29),
            ],
          ),
        ),
    'symbol_ursprung': () => const ww3.SymbolUrsprungScreen(
          initial: ww5.SymbolUrsprung(
            name: 'Pentagramm',
            gefunden: true,
            kurz: 'Fünfzackiger Stern aus einem Linienzug',
            beschreibung: 'Ein Stern mit fünf Spitzen, in einem Zug gezeichnet.',
            linie: [
              ww5.LinienPunkt(
                jahr: -3000,
                text: 'Als Zeichen in sumerischen Bilderschriften.',
                quelle: 'Wikipedia: Pentagramm',
                url: 'https://de.wikipedia.org/wiki/Pentagramm',
              ),
              ww5.LinienPunkt(
                jahr: -500,
                text: 'Erkennungszeichen der Pythagoreer.',
                quelle: 'Wikipedia: Pentagramm',
                url: 'https://de.wikipedia.org/wiki/Pentagramm',
              ),
            ],
          ),
        ),
    'world_learn': () => const n2.WorldLearnScreen(world: nt.WBWorld.vorhang),
    'world_saved': () => const n3.WorldSavedScreen(world: nt.WBWorld.materie),
    'world_news': () => const n4.WorldNewsScreen(world: nt.WBWorld.materie),
    'nachrichten': () => sn.NotificationCenterScreen(laden: () async => []),
    'suche': () => const sg.GlobalSearchView(frage: 'Pyramide'),
    'global_bookmarks': () => const s132.GlobalBookmarksScreen(),
    'global_profile_dashboard': () => const s133.GlobalProfileDashboard(),
    'guild_list': () => const s134.GuildListScreen(),
    'onboarding_enhanced': () => const s135.OnboardingEnhancedScreen(),
    'onboarding': () => const s136.OnboardingScreen(),
    'secret_library': () => const s137.SecretLibraryScreen(),
    'update_history': () => const s138.UpdateHistoryScreen(),
    'quantenphysik': () => const s140.QuantenphysikScreen(),
    'breath_hold_timer': () => const s141.BreathHoldTimerScreen(),
    'breathmaster': () => const s142.BreathmasterScreen(),
    'frequenz_regler': () => const s143.FrequenzReglerScreen(),
    'merkaba': () => const s143b.MerkabaScreen(),
    'enneagramm': () => const s143c.EnneagrammScreen(),
    'ikigai': () => const s143d.IkigaiScreen(),
    'handlinien': () => const s143e.HandlinienScreen(),
    'krafttiere': () => const s143f.KrafttiereScreen(),
    'goetter_stammbaum': () => const s143g.GoetterStammbaumScreen(),
    'runen_schatz': () => const s143h.RunenSchatzScreen(),
    'gateway_room': () => const s144.GatewayRoomScreen(),
    'origin_tools_biodiversityscreen': () => const s145.BiodiversityScreen(),
    'origin_tools_nightskyscreen': () => const s145.NightSkyScreen(),
    'origin_tools_naturephenomenascreen': () => const s145.NaturePhenomenaScreen(),
    'origin_tools_indigenouslanguagesscreen': () => const s145.IndigenousLanguagesScreen(),
    'reality_architect': () => const s146.RealityArchitectScreen(),
    'abschluss_pruefung': () => const lp1.AbschlussPruefungScreen(
          world: nt.WBWorld.ursprung,
          titel: 'Das Weltall',
          test: lp2.BossTest(
            id: '1',
            branch: 'kosmologie_und_astrophysik',
            title: 'Abschluss: Das Weltall',
            description: null,
            passPct: 80,
            xpReward: 300,
            questions: [
              lp3.LektionsFrage(
                frage: 'Wie alt ist das Weltall ungefähr?',
                antworten: [
                  '13,8 Milliarden Jahre',
                  '4,6 Milliarden Jahre',
                  '6.000 Jahre',
                  '100 Millionen Jahre',
                ],
                richtig: 0,
              ),
            ],
          ),
        ),
    'rv_trainer': () => const s147.RvTrainerScreen(),
    'ursprung_chat_tab': () => const s148.UrsprungChatTab(),
    'ursprung_community_tab': () => const s149.UrsprungCommunityTab(),
    'ursprung_home_tab': () => const s150.UrsprungHomeTab(),
    'ursprung_map_tab': () => const s151.UrsprungMapTab(),
    'ursprung_modules': () => const s152.UrsprungModulesScreen(),
    'ursprung_research_tab': () => const s153.UrsprungResearchTab(),
    'ursprung_timeline': () => const s154.UrsprungTimelineScreen(),
    'koerpersprache_decoder': () => const s155.KoerperspracheDecoderScreen(),
    'koerpersprache_zeichen': () => s155.KoerperZeichenScreen(vh4.koerperZeichen[1]),
    'koerpersprache_quiz': () => const s155.GesichterQuizScreen(),
    'power_tools_lobbyradarscreen': () => const s156.LobbyRadarScreen(),
    'power_tools_leakssearchscreen': () => const s156.LeaksSearchScreen(),
    'machtkarte': () => const s159.MachtkarteScreen(start: 'Bilderberg-Konferenz'),
    'karten_ort_materie': () => ks1.KartenOrtSeite(welt: 'materie', ort: ks1.kartenOrtFinden('materie', 'Hindenburg Katastrophe - Lakehurst')!),
    'karten_ort_energie': () => ks1.KartenOrtSeite(welt: 'energie', ort: ks1.kartenOrtFinden('energie', 'Kailash')!),
    'vorhang_community_tab': () => const s157.VorhangCommunityTab(),
    'vorhang_home_tab': () => const s158.VorhangHomeTab(),
    'vorhang_map_tab': () => const s159.VorhangMapTab(),
    'vorhang_research_tab': () => const s161.VorhangResearchTab(),
    'vorhang_mappe': () => ak2.AktenThemaScreen(world: lt.WBWorld.vorhang, thema: vh1.vorhangMappen.themen.first),
    'vorhang_bilder_luegen': () => const vh6.BilderLuegenScreen(),
    'heil_start': () => const hk1.HeilkundeScreen(),
    'heil_pflanzen': () => const hk2.PflanzenScreen(),
    'heil_baerlauch': () => hk2.PflanzeScreen(
        pflanze: hk7.heilPflanzen.firstWhere((p) => p.id == 'baerlauch')),
    'heil_jahr': () => const hk2.KraeuterJahrScreen(monat: 5),
    'heil_hausmittel': () =>
        hk3.HausmittelThemaScreen(thema: hk8.hausmittelThemen.first),
    'heil_voelker': () => const hk4.TraditionenScreen(),
    'heil_essen': () => const hk4.ErnaehrungScreen(),
    'heil_apotheke': () => const hk5.HausapothekeScreen(),
    'heil_tagesplan': () => const hk6.TagesplanScreen(),
    'mudras': () => const hk9.MudrasScreen(),
    'vorhang_versuche': () => const vh5.VersucheScreen(),
    'vorhang_milgram': () => const vh5.MilgramScreen(),
    'vorhang_asch': () => const vh5.AschScreen(),
    'vorhang_gespraeche': () => const vh2.GespraecheScreen(),
    'vorhang_gespraech': () => vh2.GespraechScreen(vh3.vorhangGespraeche.first),
    'vorhang_symbol_decoder': () => const s162.VorhangSymbolDecoderScreen(),
    'symbole_gruppe': () => sy2.SymbolListeScreen(
        titel: sy1.symbolGruppe('aegypten')!.name,
        symbole: sy1.symbolGruppe('aegypten')!.symbole),
    'symbole_kultur_liste': () => sy2.SymbolListeScreen(
        titel: 'Nordeuropa',
        alsListe: true,
        symbole: [
          for (final s in sy1.alleSymbole)
            if (s.kultur == sy1.SymbolKultur.nordeuropa) s,
        ]),
    'symbole_detail': () =>
        sy3.SymbolDetailScreen(symbol: sy1.symbolNachId('auge_vorsehung')!),
    'symbole_detail_ohne_bild': () =>
        sy3.SymbolDetailScreen(symbol: sy1.symbolNachId('wolfsangel')!),
    'symbole_detail_zirkel': () =>
        sy3.SymbolDetailScreen(symbol: sy1.symbolNachId('zirkel_winkel')!),
    for (final welt in const ['materie', 'energie', 'vorhang', 'ursprung'])
      'buecher_regal_$welt': () => _regal(welt),
    'buecher_liste': () => _regal('ursprung', liste: true),
    'buecher_wissen_tab': () =>
        _buecher(() => const bwt.UnifiedKnowledgeTab(world: 'vorhang')),
    for (final id in const [
      'golther_mythologie',
      'nietzsche_zarathustra',
      'darwin_arten',
    ])
      'buecher_buch_$id': () =>
          _buecher(() => bs.BuchAnsicht(bk.buchMitId(id)!)),
    'buecher_titelseite': () =>
        _buecher(() => bl.Leser(bk.buchMitId('golther_mythologie')!)),
    'buecher_inhalt': () => _buecher(() {
          final buch = bk.buchMitId('golther_mythologie')!;
          return blb.InhaltSeite(
            buch: buch,
            inhalt: beispielBuch(buch),
            aktuell: 2,
            farben: bp.Lesefarben.hell,
          );
        }),
    for (final papier in const ['hell', 'sepia', 'nacht'])
      'buecher_lesen_$papier': () => _buecher(
            () => bl.Leser(
              bk.buchMitId('golther_mythologie')!,
              start: const bsv.BuchStelle(2, 0),
            ),
            papier,
          ),
    'buecher_lesen_mitte': () => _buecher(
          () => bl.Leser(
            bk.buchMitId('golther_mythologie')!,
            start: const bsv.BuchStelle(2, 1500),
            leisten: true,
          ),
        ),
    'buecher_suche': () => _buecher(
          () => blb.SuchSeite(
            inhalt: beispielBuch(bk.buchMitId('golther_mythologie')!),
            farben: bp.Lesefarben.hell,
            frage: 'meer',
          ),
        ),
    'tresor_ermitteln': () => te1.TresorErmittelnScreen(te7.ermChile,
        beweise: te7.chileBeweise,
        faelle: const [],
        alle: te7.ermittelnAlle),
    'tresor_geldstroeme': () => te2.TresorGeldScreen(
        beweise: te7.ermittelnBeweise, akten: te7.ermittelnAkten),
    'tresor_wer_wusste': () => te2.TresorWissenScreen(
        beweise: te7.ermittelnBeweise, akten: te7.ermittelnAkten),
    'tresor_zeuge': () => te3.TresorZeugeScreen(te7.ermKissinger,
        kiErlaubt: false,
        zitate: te5.tresorZitateVon(te7.ermKissinger, te7.ermittelnBeweise)),
    'tresor_dossier': () => te3.TresorDossierScreen(te7.ermKissinger,
        dossier: const te5.TresorDossier(te7.ermKissinger),
        akten: te7.ermittelnAkten,
        zitate: te5.tresorZitateVon(te7.ermKissinger, te7.ermittelnBeweise)),
    'tresor_panorama': () => te4.TresorPanoramaScreen(
        te6.TresorGruppe('vorhang', 'Kriege und Vorwände', [te7.ermChile]),
        vorschau: true),
  };

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    LeaderboardService().showForTest(LeaderboardType.allTime, [
      for (final (i, name) in ['Anna', 'Cem', 'Mira', 'Jonas', 'Lea'].indexed)
        LeaderboardEntry(
          userId: '$i',
          username: name,
          totalXp: 900 - i * 170,
          level: 4 - i ~/ 2,
          achievementCount: 9 - i,
          rank: i + 1,
          isCurrentUser: i == 3,
        ),
    ]);
    SharedPreferences.setMockInitialValues({
      // The mentor knows where the reader was and what is due again.
      'wissen_zuletzt_materie': jsonEncode({
        'titel': 'Wie Faktenprüfer arbeiten',
        'ort': {'art': 'artikel', 'id': '1'},
        'zeit': '2026-12-11T18:00:00.000',
      }),
      'wissen_zuletzt_ursprung': jsonEncode({
        'titel': 'Die Gateway-Akten',
        'ort': {'art': 'ursprung_modul', 'code': 'U-01'},
        'zeit': '2026-12-11T18:00:00.000',
      }),
      'wissen_lernkarten_v1': jsonEncode([
        for (final (i, f) in [
          ('Was meint „Wie oben, so unten“?', 'Kleines und Großes folgen denselben Regeln.'),
          ('Wer gilt als Urheber der Smaragdtafel?', 'Hermes Trismegistos.'),
        ].indexed)
          {
            'id': 'k$i',
            'frage': f.$1,
            'antwort': f.$2,
            'titel': 'Hermetik: Wie oben, so unten',
            'welt': 'vorhang',
            'ort': {'art': 'vorhang_modul', 'code': 'V-07'},
            'stufe': 0,
            'faellig': '2026-01-01T00:00:00.000',
          },
      ]),
      'sp_energie_profile': jsonEncode({
        'username': 'test',
        'firstName': 'Maria',
        'lastName': 'Muster',
        'birthDate': '1990-05-17T00:00:00.000',
        'birthPlace': 'Berlin',
        'birthTime': '08:30',
        'birth_latitude': 52.52,
        'birth_longitude': 13.405,
        'timezone_offset_hours': 2,
      }),
    });
    for (final family in [
      'Roboto',
      'Inter',
      'Inter_regular',
      'Ahem',
      'FlutterTest',
      for (var w = 100; w < 1000; w += 100) 'Inter_$w',
    ]) {
      await _font(family, 'Roboto-Regular.ttf');
    }
    // Book pages in a real serif where the machine has one.
    final serif = File(
        '/usr/share/fonts/truetype/liberation/LiberationSerif-Regular.ttf');
    if (serif.existsSync()) {
      await (FontLoader('serif')
            ..addFont(Future.value(
                ByteData.sublistView(serif.readAsBytesSync()))))
          .load();
    } else {
      await _font('serif', 'Roboto-Regular.ttf');
    }
    await _font('MaterialIcons', 'MaterialIcons-Regular.otf');
    await loadWBSymbols();
    SqliteStorageService.instance.database = MemoryDatabase();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  screens.forEach((name, build) {
    testWidgets(name, (tester) async {
      debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
      final report = FlutterError.onError;
      FlutterError.onError = (d) {
        if (!d.exceptionAsString().contains('overflowed')) return;
        final at = RegExp(r'lib/\S+\.dart:\d+').firstMatch(d.toString());
        File('build/shots/overflow.txt')
          ..createSync(recursive: true)
          ..writeAsStringSync(
              '$name ${at?[0]} ${d.exceptionAsString().split('\n').first}\n',
              mode: FileMode.append);
      };
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      tester.view.padding = const FakeViewPadding(top: 88);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: EnhancedAppThemes.darkTheme,
          home: Scaffold(backgroundColor: Colors.black, body: build()),
        ),
      ));
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 250)));
        await tester.pump(const Duration(milliseconds: 500));
      }
      if (name.startsWith('chakra_scan_')) {
        await tester.tap(find.text('Los geht es'), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        if (name.endsWith('ergebnis')) {
          for (var i = 0; i < 21; i++) {
            await tester.tap(find.byType(AnimatedContainer).at(i % 5),
                warnIfMissed: false);
            await tester.pump(const Duration(milliseconds: 500));
            await tester.pump(const Duration(milliseconds: 500));
          }
        }
      }
      if (name.endsWith('_result')) {
        // Opens the result: the first spread, or the disc below the form.
        final spread = find.ancestor(
            of: find.byType(AnimatedContainer), matching: find.byType(InkWell));
        if (name.contains('oracle')) {
          await tester.tap(spread.first, warnIfMissed: false);
        } else {
          await tester.drag(
              find.byType(Scrollable).first, const Offset(0, -260));
        }
        for (var i = 0; i < 8; i++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 250)));
          await tester.pump(const Duration(milliseconds: 500));
        }
      }
      await tester.runAsync(() async {
        final box =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await box.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/shots/all_$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
      if (const {
        'pair', 'detektor_beispiel', 'spur_scholz', 'tief_mindestlohn', 'tief_aenderungen', 'tief_video', 'neu_update', 'intro_vorhang', 'spirit_profile', 'birth_chart_360', 'planetary_transit',
        'human_design_bodygraph', 'biorhythm_chart', 'numerology_calculator',
        'gematria_calculator', 'chakra_calculator', 'kabbalah_calculator',
        'archetype_calculator', 'hermetic_calculator', 'energie_day',
        'deine_muster', 'uebung_tag', 'god_chat_isis', 'symbol_ursprung',
        'vorhang_symbol_decoder', 'symbole_gruppe', 'symbole_kultur_liste',
        'symbole_detail', 'symbole_detail_ohne_bild', 'symbole_detail_zirkel',
        'alt_text', 'alt_text_ohne_original', 'grosse_frage', 'spurenkarte',
        'planetenmuster', 'wortlinie', 'draussen', 'wissenskarte',
        'buecher_regal_materie', 'buecher_regal_energie',
        'buecher_regal_vorhang', 'buecher_regal_ursprung', 'buecher_liste',
        'botschaften', 'botschaften_logen', 'botschaft_reise',
        'botschaft_bernard_bianca', 'botschaft_arielle_cover',
        'botschaft_loewen_staub', 'botschaft_sehtafel', 'botschaft_club_33',
        'botschaft_kiste_abiff',
        'artikel_mat_001', 'artikel_ene_049',
        'akten_vorhang', 'akten_ursprung', 'akten_geheime_orte',
        'akten_fabelwesen', 'akten_bewusstsein', 'akten_thema_orte',
        'akten_thema_orden', 'akten_thema_meerjungfrau',
        'akten_tesla', 'akten_thema_pharma', 'akten_recht',
        'akten_deutschland', 'akten_thema_rheinwiesen', 'akten_schrank',
      }.contains(name)) {
        tester.view.physicalSize = const Size(1080, 6000);
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 250)));
          await tester.pump(const Duration(milliseconds: 500));
        }
        await tester.runAsync(() async {
          final box =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final png = await (await box.toImage())
              .toByteData(format: ui.ImageByteFormat.png);
          File('build/shots/tall_$name.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      // The same page in a browser window on a PC.
      if (const {
        'buecher_regal_ursprung', 'buecher_lesen_hell',
        'web_login', 'portal_home', 'world_vorhang', 'world_energie',
        'spirit_tab_modern', 'numerology_calculator', 'birth_chart_360',
        'tarot_oracle', 'ursprung_chat_tab', 'world_news', 'world_learn',
        'kaninchenbau', 'profile_settings', 'nature_places', 'see_through',
        'materie_karte_tab_pro', 'crystal_library', 'recherche',
        'world_today', 'achievements', 'planetary_transit', 'hermetic_calculator',
        'chakra_hub', 'destiny_card', 'mentor_tour',
      }.contains(name)) {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding.zero;
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 250)));
          await tester.pump(const Duration(milliseconds: 500));
        }
        await tester.runAsync(() async {
          final box =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final png = await (await box.toImage())
              .toByteData(format: ui.ImageByteFormat.png);
          File('build/shots/wide_$name.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
        tester.view.devicePixelRatio = 2.75;
      }
      // Lays out what lies below the fold to find texts that do not fit.
      tester.view.physicalSize = const Size(1080, 12000);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
      FlutterError.onError = report;
      debugNetworkImageHttpClientProvider = null;
    }, timeout: const Timeout(Duration(seconds: 40)));
  });
}

/// Watches in memory, so the pictures need no account.
class _TiefShotStore implements rt_abo.RechercheAboStore {
  @override
  bool get signedIn => true;
  @override
  Future<List<rt_abo.RtWatch>> watches() async => const [];
  @override
  Future<void> addWatch(String topic, {required bool person}) async {}
  @override
  Future<void> removeWatch(String id) async {}
  @override
  Future<rt_abo.RtInterests> interests() async => const rt_abo.RtInterests(false, []);
  @override
  Future<void> setInterests(bool optedIn, List<String> topics) async {}
  @override
  Future<List<rt_abo.RtPartner>> partners() async => const [];

}

// ── Shared live tools with a sample room ─────────────────────────────────────

const _liveT0 = 1765500000000;

lv.LivePerson _livePerson(String id, String name, int sec,
        {bool hand = false, int? handAt}) =>
    lv.LivePerson(
        identity: id,
        name: name,
        joinedAtMs: _liveT0 + sec * 1000,
        handUp: hand,
        handAtMs: handAt);

Widget _liveShot(String world, String kind) {
  final tools = lvs.LiveToolsService.detached()
    ..preview(
      me: 'u1',
      people: [
        _livePerson('u1', 'Mira', 0),
        _livePerson('u2', 'Jonas', 40, hand: true, handAt: _liveT0 + 90000),
        _livePerson('u3', 'Selin', 70, hand: true, handAt: _liveT0 + 80000),
        _livePerson('u4', 'Tom', 95),
      ],
      turn: kind == 'people' ? 'u4' : null,
      packets: [
        if (kind == 'board') ...[
          {
            '_from': 'u2',
            'kind': 'source',
            'id': 's1',
            'title': 'Lobbyregister des Bundestages: Eintrag und Ausgaben',
            'url': 'https://www.lobbyregister.bundestag.de/',
            'strength': 'belegt',
          },
          {
            '_from': 'u3',
            'kind': 'source',
            'id': 's2',
            'title': 'Zeitungsbericht über das Treffen im März',
            'url': 'https://www.tagesschau.de/',
            'strength': 'berichtet',
          },
          {
            '_from': 'u4',
            'kind': 'source',
            'id': 's3',
            'title': 'Blogbeitrag mit Gegenthese',
            'url': 'https://example.org/blog',
            'strength': 'umstritten',
          },
          {
            '_from': 'u2',
            'kind': 'poll',
            'id': 'p1',
            'q': 'Reichen die Belege für einen Artikel?',
            'options': ['Ja, reicht', 'Noch eine Quelle', 'Nein'],
            'closed': false,
          },
        ],
        if (kind == 'check')
          {
            '_from': 'u2',
            'kind': 'check',
            'id': 'c1',
            'text': 'Nur noch heute! Alle Experten sind sich einig: Wer jetzt '
                'nicht handelt, verliert alles. Die Medien verschweigen es.',
          },
        if (kind == 'read')
          {
            '_from': 'u1',
            'kind': 'reading',
            'lehre': 'tao_te_king',
            'ch': 0,
            'p': 0,
          },
      ],
    );
  if (kind == 'board') {
    tools
      ..previewVote('u1', 'u2', 'p1', 0)
      ..previewVote('u3', 'u2', 'p1', 1)
      ..previewVote('u4', 'u2', 'p1', 0);
  }
  Future<List<(String, String)>?> sample(String _) async => const [
        (
          'Erstes Kapitel',
          'Das Tao, das sich sagen lässt, ist nicht das ewige Tao.\n\n'
              'Der Name, der sich nennen lässt, ist nicht der ewige Name.\n\n'
              'Namenlos ist es der Anfang von Himmel und Erde.'
        ),
      ];
  final (icon, title, child) = switch (kind) {
    'board' => (
        Icons.how_to_vote_outlined,
        'Recherche-Tafel',
        lvt.LiveBoardPanel(tools: tools, world: world) as Widget
      ),
    'check' => (
        Icons.shield_outlined,
        'Gemeinsam prüfen',
        lvt.LiveCheckPanel(tools: tools, world: world) as Widget
      ),
    'read' => (
        Icons.menu_book_rounded,
        'Gemeinsam lesen',
        lvt.LiveReadingPanel(tools: tools, world: world, loader: sample)
            as Widget
      ),
    _ => (
        Icons.people_rounded,
        'Leute und Handzeichen',
        lvt.LivePeopleList(
          tools: tools,
          world: world,
          volumeOf: (id) => id == 'u2' ? 1.5 : 1.0,
          onVolume: (_, __) {},
          qualityWeak: (id) => id == 'u4',
        ) as Widget
      ),
  };
  return Stack(
    fit: StackFit.expand,
    children: [
      lvp.LivePicture.room(world),
      Positioned(
        left: 12,
        right: 12,
        top: 120,
        bottom: 100,
        child: lvt.LivePanelFrame(
          world: world,
          icon: icon,
          title: title,
          onClose: () {},
          child: child,
        ),
      ),
    ],
  );
}
