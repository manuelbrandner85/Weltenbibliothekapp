import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Network image that stays on disk, so it shows up at once on the next visit
/// and also offline. The browser has its own cache, so web uses [NetworkImage].
ImageProvider wbNetworkImage(String url) =>
    kIsWeb ? NetworkImage(url) : CachedNetworkImageProvider(url);
