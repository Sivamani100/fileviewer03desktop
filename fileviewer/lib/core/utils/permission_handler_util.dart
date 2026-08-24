import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionHandlerUtil {
  static Future<bool> checkStoragePermission() async {
    if (!Platform.isAndroid) return true;

    final androidInfo = await DeviceInfoPlugin().androidInfo;
    final sdkInt = androidInfo.version.sdkInt;

    if (sdkInt >= 33) {
      // Android 13+ - Check granular permissions
      final photos = await Permission.photos.status;
      final videos = await Permission.videos.status;
      final audio = await Permission.audio.status;
      
      // Also check for all files access for non-media files
      final manageStorage = await Permission.manageExternalStorage.status;
      
      return (photos.isGranted && videos.isGranted && audio.isGranted) || 
             manageStorage.isGranted;
    } else if (sdkInt >= 30) {
      // Android 11-12
      final status = await Permission.manageExternalStorage.status;
      return status.isGranted;
    } else {
      // Android 10 and below
      final status = await Permission.storage.status;
      return status.isGranted;
    }
  }

  static Future<bool> requestStoragePermission() async {
    if (!Platform.isAndroid) return true;

    final androidInfo = await DeviceInfoPlugin().androidInfo;
    final sdkInt = androidInfo.version.sdkInt;

    if (sdkInt >= 33) {
      // Android 13+ - Request granular permissions
      final results = await [
        Permission.photos,
        Permission.videos,
        Permission.audio,
      ].request();
      
      final allGranted = results.values.every((status) => status.isGranted);
      
      if (!allGranted) {
        // Try requesting manage external storage as fallback
        final manageStatus = await Permission.manageExternalStorage.request();
        return manageStatus.isGranted;
      }
      
      return true;
    } else if (sdkInt >= 30) {
      // Android 11-12
      final status = await Permission.manageExternalStorage.request();
      return status.isGranted;
    } else {
      // Android 10 and below
      final status = await Permission.storage.request();
      return status.isGranted;
    }
  }

  static Future<bool> requestManageExternalStorage() async {
    if (!Platform.isAndroid) return true;

    final status = await Permission.manageExternalStorage.request();
    return status.isGranted;
  }

  static Future<bool> shouldShowRequestRationale() async {
    if (!Platform.isAndroid) return false;

    final androidInfo = await DeviceInfoPlugin().androidInfo;
    final sdkInt = androidInfo.version.sdkInt;

    if (sdkInt >= 33) {
      return await Permission.photos.shouldShowRequestRationale ||
             await Permission.videos.shouldShowRequestRationale ||
             await Permission.audio.shouldShowRequestRationale;
    } else if (sdkInt >= 30) {
      return await Permission.manageExternalStorage.shouldShowRequestRationale;
    } else {
      return await Permission.storage.shouldShowRequestRationale;
    }
  }

  static Future<void> openSettings() async {
    await openAppSettings();
  }

  static Future<PermissionStatus> getPermissionStatus() async {
    if (!Platform.isAndroid) return PermissionStatus.granted;

    final androidInfo = await DeviceInfoPlugin().androidInfo;
    final sdkInt = androidInfo.version.sdkInt;

    if (sdkInt >= 33) {
      final photos = await Permission.photos.status;
      if (!photos.isGranted) return photos;
      
      final videos = await Permission.videos.status;
      if (!videos.isGranted) return videos;
      
      final audio = await Permission.audio.status;
      return audio;
    } else if (sdkInt >= 30) {
      return await Permission.manageExternalStorage.status;
    } else {
      return await Permission.storage.status;
    }
  }

  static bool isPermanentlyDenied(PermissionStatus status) {
    return status.isPermanentlyDenied;
  }

  static bool isGranted(PermissionStatus status) {
    return status.isGranted;
  }

  static bool isDenied(PermissionStatus status) {
    return status.isDenied;
  }
}
