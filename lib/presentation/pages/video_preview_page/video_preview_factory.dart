import 'dart:io' show Platform;
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_platform_interface.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_ios.dart';
import 'package:weclimb_revive/presentation/pages/video_preview_page/video_preview_android.dart';

class VideoPreviewFactory {
  static VideoPreviewPlatformInterface create() {
    if (Platform.isIOS) {
      return VideoPreviewIOS();
    } else {
      return VideoPreviewAndroid();
    }
  }
} 