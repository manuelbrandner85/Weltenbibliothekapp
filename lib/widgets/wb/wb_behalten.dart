// Keeps one page of a TabBarView alive while another one is in front, so a
// search text, a half filled form or loaded results are still there on the
// way back. The page is disposed together with the whole TabBarView.

import 'package:flutter/widgets.dart';

class WBBehalten extends StatefulWidget {
  const WBBehalten({super.key, required this.child});

  final Widget child;

  @override
  State<WBBehalten> createState() => _WBBehaltenState();
}

class _WBBehaltenState extends State<WBBehalten>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
