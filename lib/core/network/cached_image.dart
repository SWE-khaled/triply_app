import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Single disk cache for every remote image in the app. Keeping one manager
/// means the same URL is downloaded once and reused across screens/restarts,
/// instead of every `Image.network` starting a fresh request.
final CacheManager appImageCache = CacheManager(
  Config(
    'triply_network_images',
    stalePeriod: const Duration(days: 7),
    maxNrOfCacheObjects: 1000,
  ),
);

/// Cached provider for places that need an [ImageProvider] (CircleAvatar,
/// DecorationImage) rather than a widget.
ImageProvider cachedImageProvider(String url) =>
    CachedNetworkImageProvider(url, cacheManager: appImageCache);

/// Drop-in replacement for `Image.network` with the same call signature used
/// across the app, backed by [appImageCache] instead of the memory-only cache.
class AppCachedImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Widget Function(BuildContext context, Object error, StackTrace stack)?
  errorBuilder;
  final Widget Function(
    BuildContext context,
    Widget child,
    ImageChunkEvent? loadingProgress,
  )?
  loadingBuilder;

  const AppCachedImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit,
    this.errorBuilder,
    this.loadingBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      cacheManager: appImageCache,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.medium,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      progressIndicatorBuilder: loadingBuilder == null
          ? null
          : (context, url, progress) => loadingBuilder!(
              context,
              const SizedBox.shrink(),
              ImageChunkEvent(
                cumulativeBytesLoaded: progress.downloaded,
                expectedTotalBytes: progress.totalSize,
              ),
            ),
      errorWidget: errorBuilder == null
          ? null
          : (context, url, error) =>
                errorBuilder!(context, error, StackTrace.current),
    );
  }
}
