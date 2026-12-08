// Icon, but a big one shows a photoreal object instead of a flat drawing.
// Exported by wb_material.dart in place of the Material one.

import 'package:flutter/material.dart' hide Icon;
import 'package:flutter/material.dart' as m show Icon;

import 'wb_craft.dart';
import 'wb_remote_picture.dart';

final Map<IconData, String> _art = {
  Icons.broken_image: 'camera',
  Icons.image_not_supported: 'camera',
  Icons.image_not_supported_outlined: 'camera',
  Icons.image: 'camera',
  Icons.add_a_photo: 'camera',
  Icons.error_outline: 'cab_gear',
  Icons.error: 'cab_gear',
  Icons.info_outline: 'cab_bulb',
  Icons.cloud_off: 'cab_satellite_dish',
  Icons.cloud_off_rounded: 'cab_satellite_dish',
  Icons.wifi_off: 'cab_satellite_dish',
  Icons.wifi_off_rounded: 'cab_satellite_dish',
  Icons.radar: 'cab_satellite_dish',
  Icons.search: 'magnifier',
  Icons.search_rounded: 'magnifier',
  Icons.search_off: 'magnifier',
  Icons.search_off_rounded: 'magnifier',
  Icons.filter_list_off_rounded: 'magnifier',
  Icons.find_in_page_outlined: 'magnifier',
  Icons.travel_explore: 'cab_globe',
  Icons.travel_explore_rounded: 'cab_globe',
  Icons.public: 'cab_globe',
  Icons.public_rounded: 'cab_globe',
  Icons.auto_awesome: 'crystal_ball',
  Icons.auto_awesome_rounded: 'crystal_ball',
  Icons.self_improvement: 'meditation',
  Icons.hub: 'chain',
  Icons.hub_outlined: 'chain',
  Icons.hub_rounded: 'chain',
  Icons.account_tree: 'chain',
  Icons.account_tree_outlined: 'chain',
  Icons.history: 'hourglass',
  Icons.history_rounded: 'hourglass',
  Icons.hourglass_bottom_rounded: 'hourglass',
  Icons.timeline: 'hourglass',
  Icons.timeline_rounded: 'hourglass',
  Icons.notifications_none: 'cab_bell',
  Icons.notifications_active: 'cab_bell',
  Icons.notifications_off_rounded: 'cab_bell',
  Icons.healing: 'cab_herbs',
  Icons.health_and_safety_outlined: 'cab_herbs',
  Icons.auto_stories: 'book',
  Icons.auto_stories_rounded: 'book',
  Icons.auto_stories_outlined: 'book',
  Icons.book_outlined: 'book',
  Icons.article: 'book',
  Icons.article_outlined: 'book',
  Icons.menu_book_rounded: 'book',
  Icons.bookmark_outline: 'book',
  Icons.bookmark_outline_rounded: 'book',
  Icons.diamond: 'gem',
  Icons.diamond_outlined: 'gem',
  Icons.video_library: 'cab_film',
  Icons.video_library_outlined: 'cab_film',
  Icons.ondemand_video_rounded: 'cab_film',
  Icons.videocam_off: 'cab_film',
  Icons.videocam_off_rounded: 'cab_film',
  Icons.picture_as_pdf: 'scroll',
  Icons.picture_as_pdf_outlined: 'scroll',
  Icons.description: 'scroll',
  Icons.archive_outlined: 'scroll',
  Icons.inbox: 'scroll',
  Icons.inventory_2_outlined: 'scroll',
  Icons.format_quote: 'cab_quill',
  Icons.format_quote_rounded: 'cab_quill',
  Icons.translate: 'cab_quill',
  Icons.family_restroom: 'tree',
  Icons.nature_people: 'tree',
  Icons.calendar_month: 'cab_calendar_dial',
  Icons.nightlight_round: 'moon_sickle',
  Icons.nights_stay_rounded: 'moon_sickle',
  Icons.pets: 'cab_paw',
  Icons.music_note: 'cab_violin',
  Icons.trending_up: 'chart',
  Icons.show_chart: 'chart',
  Icons.pie_chart_outline: 'chart',
  Icons.analytics: 'chart',
  Icons.how_to_vote_outlined: 'scales',
  Icons.handshake_rounded: 'scales',
  Icons.science_rounded: 'cab_flask',
  Icons.science: 'cab_flask',
  Icons.emoji_events_outlined: 'cab_trophy',
  Icons.shield_outlined: 'cab_shield',
  Icons.lock_outline: 'cab_lock',
  Icons.lock_rounded: 'cab_lock',
  Icons.location_on: 'compass',
  Icons.map: 'compass',
  Icons.spa_rounded: 'lotus',
  Icons.remove_red_eye: 'eye',
  Icons.visibility: 'eye',
  Icons.visibility_rounded: 'eye',
  Icons.psychology_rounded: 'brain',
  Icons.psychology: 'brain',
  Icons.theater_comedy_rounded: 'cab_masks',
  Icons.accessibility_new_rounded: 'cab_mirror',
  Icons.flag_rounded: 'cab_target',
  Icons.air: 'cab_wind',
  Icons.accessibility_new: 'chakras',
  Icons.favorite: 'heart',
  Icons.spa: 'lotus',
  Icons.landscape: 'cab_mountain',
  Icons.do_not_disturb: 'bowl',
  Icons.blur_on: 'galaxy',
  Icons.blur_on_rounded: 'galaxy',
  Icons.graphic_eq: 'headphones',
  Icons.graphic_eq_rounded: 'headphones',
  Icons.account_balance: 'temple',
  Icons.account_balance_rounded: 'temple',
  Icons.online_prediction: 'crystal_ball',
};

final Map<IconData, IconData> _buttons = {
  Icons.play_circle: Icons.play_arrow_rounded,
  Icons.play_circle_fill: Icons.play_arrow_rounded,
  Icons.play_circle_filled_rounded: Icons.play_arrow_rounded,
  Icons.play_circle_outline: Icons.play_arrow_rounded,
  Icons.play_circle_outline_rounded: Icons.play_arrow_rounded,
  Icons.pause_circle: Icons.pause_rounded,
  Icons.stop_circle: Icons.stop_rounded,
};

/// Picture of the object that stands for [icon], or null.
String? wbIconArt(IconData? icon) {
  final slug = _art[icon];
  return slug == null ? null : 'assets/images/icons3d/$slug.webp';
}

class Icon extends m.Icon {
  const Icon(
    super.icon, {
    super.key,
    super.size,
    super.fill,
    super.weight,
    super.grade,
    super.opticalSize,
    super.color,
    super.shadows,
    super.semanticLabel,
    super.textDirection,
    super.applyTextScaling,
    super.blendMode,
    super.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    final side = size ?? 0;
    if (side < 36) return super.build(context);
    final button = _buttons[icon];
    if (button != null) {
      return Semantics(
        label: semanticLabel,
        child: Container(
          width: side,
          height: side,
          decoration: const WBCoinDecoration(Color(0xFF2A2622)),
          alignment: Alignment.center,
          child: m.Icon(button, size: side * 0.55, color: WBCoinDecoration.ink),
        ),
      );
    }
    final art = wbIconArt(icon);
    if (art == null) return super.build(context);
    // A little bigger than the flat one: details need room.
    final big = side < 56 ? side : side * 1.4;
    return WBRemotePicture(
      art,
      width: big,
      height: big,
      fallback: super.build(context),
      semanticLabel: semanticLabel,
    );
  }
}
