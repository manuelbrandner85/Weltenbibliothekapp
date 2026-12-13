/// Shared text sizes for the live area (in-call chat, tool panels,
/// subtitles, co-watch and the live head). One place, so every part of the
/// live room reads the same.
library;

/// Reading size for every body text in the live area.
const double kLiveTextSize = 16;

/// Headings stay a bit larger so the order stays visible.
const double kLiveTitleSize = 18;

/// Small side info (time stamps, counters) stays smaller on purpose.
const double kLiveMetaSize = 13;
