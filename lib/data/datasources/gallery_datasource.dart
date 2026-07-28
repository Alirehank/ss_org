import 'package:photo_manager/photo_manager.dart';

class GalleryDatasource {
  /// Fetches ALL images from the device.
  Future<List<AssetEntity>> fetchAllImages() async {
    // Get every album, including the virtual "All" album
    final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      hasAll: true, // ← This adds the "All/Recent" virtual album
    );

    if (albums.isEmpty) return [];

    // ── Strategy 1: Try dedicated screenshot folders first ──
    final List<AssetEntity> screenshotAssets = [];

    for (final album in albums) {
      final name = album.name.toLowerCase();
      final isScreenshotFolder = name.contains('screenshot') ||
          name.contains('screen shot') ||
          name.contains('screen_shot') ||
          name.contains('captures') ||
          name == 'screenshots';

      if (isScreenshotFolder) {
        final count = await album.assetCountAsync;
        if (count > 0) {
          final assets =
          await album.getAssetListRange(start: 0, end: count);
          screenshotAssets.addAll(assets);
        }
      }
    }

    // If we found screenshot folders with images, return them
    if (screenshotAssets.isNotEmpty) {
      // De-duplicate by asset ID
      final Map<String, AssetEntity> unique = {};
      for (final asset in screenshotAssets) {
        unique[asset.id] = asset;
      }
      return unique.values.toList();
    }

    // ── Strategy 2: Fallback — use the "All" album ──
    // Find the virtual "All" album which contains EVERY image
    AssetPathEntity? allAlbum;
    for (final album in albums) {
      if (album.isAll) {
        allAlbum = album;
        break;
      }
    }
    allAlbum ??= albums.first;

    final int totalCount = await allAlbum.assetCountAsync;
    if (totalCount == 0) return [];

    final List<AssetEntity> allAssets =
    await allAlbum.getAssetListRange(start: 0, end: totalCount);

    return allAssets;
  }
}