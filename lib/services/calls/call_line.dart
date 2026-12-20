// Keeps Android's own idea of a call in step with ours.
//
// Every call that rings is registered with Android as a phone call. While it
// is registered, other apps cannot record, normal calls are blocked and the
// volume keys belong to the call. So it must be given back in every case:
// hung up, not reached, page closed, or ended while the page was small.

import 'dart:async';

import 'call_ringer.dart';
import 'call_session.dart';

/// Follows one call from start to end. Tied to the call and not to its page,
/// because the page can be closed while the call goes on.
class CallLine {
  CallLine(this.session, {this.incomingCallId}) {
    session.addListener(_follow);
    _follow();
  }

  final CallSession session;

  /// Known from the start for an answered call, also when the server then
  /// says that it is already over.
  final String? incomingCallId;
  bool _connected = false;

  void _follow() {
    final id = session.call?.id ?? incomingCallId;
    if (session.phase == CallPhase.talking && !_connected && id != null) {
      _connected = true;
      unawaited(CallRinger.connected(id));
    }
    if (session.phase == CallPhase.ended) {
      session.removeListener(_follow);
      for (final i in {id, incomingCallId}) {
        if (i != null) unawaited(CallRinger.ended(i));
      }
    }
  }
}
