import Flutter
import UIKit
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate {
  
  // 내보내기 세션을 유지하기 위한 멤버 변수
  var currentExportSession: AVAssetExportSession?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    print("AppDelegate: application launching")
    GeneratedPluginRegistrant.register(with: self)
    
    guard let controller = window?.rootViewController as? FlutterViewController else {
        print("AppDelegate: Failed to get FlutterViewController")
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    let ffmpegChannel = FlutterMethodChannel(
        name: "com.example.app/ffmpeg",
        binaryMessenger: controller.binaryMessenger)
    
    print("AppDelegate: Setting up method channel")
    ffmpegChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
        guard let self = self else {
            print("AppDelegate: Self is nil in method handler")
            return
        }
        
        print("AppDelegate: Received method call: \(call.method)")
        switch call.method {
        case "probeVideo":
            // FFprobe 기능은 현재 사용하지 않음 (또는 별도 구현 필요)
            print("AppDelegate: probeVideo called, but FFprobe logic is removed/commented.")
            result(FlutterMethodNotImplemented)
            // self.handleFFprobeCommand(call, result: result) // 주석 처리 유지
        case "cropVideo":
             // AVFoundation 로직을 포함한 handleCropVideo 호출
             self.handleCropVideo(call, result: result)
        case "generateThumbnailAV": // 썸네일 생성 케이스 추가
             self.handleGenerateThumbnailAV(call, result: result)
        default:
            print("AppDelegate: Method not implemented: \(call.method)")
            result(FlutterMethodNotImplemented)
        }
    }
    
    // 핸들러 외부의 잘못된 호출 제거
    // self.handleFFprobeCommand(call, result: result)
    // self.handleCropVideo(call, result: result)

    print("AppDelegate: Setup completed")
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // 기존 handleFFprobeCommand 함수 정의 제거 또는 주석 처리
  /*
  private func handleFFprobeCommand(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
      // ... (기존 FFprobe 관련 내용)
  }
  */

  // AVFoundation 구현을 포함한 handleCropVideo 함수
  private func handleCropVideo(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
      print("AppDelegate: Handling crop video with AVFoundation")
      
      // exportSession 변수를 함수 스코프에 선언
      var exportSession: AVAssetExportSession? 
      
      guard let args = call.arguments as? [String: Any],
            let inputPath = args["inputPath"] as? String,
            let outputPath = args["outputPath"] as? String,
            let cropX = args["cropX"] as? Double,
            let cropY = args["cropY"] as? Double,
            let cropWidth = args["cropWidth"] as? Double,
            let cropHeight = args["cropHeight"] as? Double else {
          result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments for AVFoundation crop", details: nil))
          return
      }
      
      let inputURL = URL(fileURLWithPath: inputPath)
      let outputURL = URL(fileURLWithPath: outputPath)
      
      if FileManager.default.fileExists(atPath: outputURL.path) {
          do {
              try FileManager.default.removeItem(at: outputURL)
              print("AppDelegate: Removed existing output file at \(outputURL.path)")
          } catch {
              print("AppDelegate: Failed to remove existing output file: \(error)")
              result(FlutterError(code: "FILE_DELETE_ERROR", message: "Failed to remove existing output file", details: error.localizedDescription))
              return
          }
      }
      
      let asset = AVURLAsset(url: inputURL)
      
      asset.loadTracks(withMediaType: .video) { tracks, error in
          if let error = error {
              print("AppDelegate: Error loading video tracks: \(error)")
              DispatchQueue.main.async {
                  result(FlutterError(code: "TRACK_LOAD_ERROR", message: "Failed to load video tracks", details: error.localizedDescription))
              }
              return
          }
          
          guard let videoTrack = tracks?.first else {
              print("AppDelegate: No video track found in the asset")
              DispatchQueue.main.async {
                  result(FlutterError(code: "NO_VIDEO_TRACK", message: "No video track found", details: nil))
              }
              return
          }
          let naturalSize = videoTrack.naturalSize
          let preferredTransform = videoTrack.preferredTransform
          
          print("AppDelegate: Video track loaded. Size: \(naturalSize), Transform: \(preferredTransform)")
          
          // 강제 언래핑(!) 제거
          let cropRect = CGRect(x: cropX, y: cropY, width: cropWidth, height: cropHeight)
          
          var transform = preferredTransform
          let videoAngleInDegrees = atan2(preferredTransform.b, preferredTransform.a) * 180 / .pi
          var outputSize = CGSize(width: cropRect.width, height: cropRect.height)
          var translation = CGPoint.zero
          
          // TODO: 비디오 회전(videoAngleInDegrees) 및 naturalSize 고려하여 transform 계산 필요
          if videoAngleInDegrees == 90 {
             translation.x = -cropRect.minY 
             translation.y = cropRect.minX 
             transform = transform.concatenating(CGAffineTransform(translationX: translation.x, y: translation.y))
          } else if videoAngleInDegrees == 0 { 
             translation.x = -cropRect.minX
             translation.y = -cropRect.minY
             transform = transform.concatenating(CGAffineTransform(translationX: translation.x, y: translation.y))
          } // 다른 각도 처리 필요
            
          let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: videoTrack)
          layerInstruction.setTransform(transform, at: .zero)
          
          let mainInstruction = AVMutableVideoCompositionInstruction()
          mainInstruction.timeRange = CMTimeRangeMake(start: .zero, duration: asset.duration)
          mainInstruction.layerInstructions = [layerInstruction]
          
          let videoComposition = AVMutableVideoComposition()
          videoComposition.instructions = [mainInstruction]
          videoComposition.renderSize = outputSize
          videoComposition.frameDuration = CMTimeMake(value: 1, timescale: 30)
          
          print("AppDelegate: Video composition created. Render size: \(outputSize)")
          
          // 1. AVAssetExportSession 초기화 및 멤버 변수에 할당
          self.currentExportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPreset1920x1080)
          
          guard let sessionToConfigure = self.currentExportSession else { // 멤버 변수 확인
              print("AppDelegate: Failed to create AVAssetExportSession")
              DispatchQueue.main.async {
                  result(FlutterError(code: "EXPORT_SESSION_ERROR", message: "Failed to create export session", details: nil))
              }
              return
          }
          
          // 2. 내보내기 설정 (sessionToConfigure 사용)
          sessionToConfigure.outputURL = outputURL
          sessionToConfigure.outputFileType = .mp4
          sessionToConfigure.videoComposition = videoComposition
          sessionToConfigure.shouldOptimizeForNetworkUse = true
          
          // --- 오디오 처리 설정 추가 시작 ---
          if let audioTrack = asset.tracks(withMediaType: .audio).first {
              let audioMixInputParams = AVMutableAudioMixInputParameters(track: audioTrack)
              let audioMix = AVMutableAudioMix()
              audioMix.inputParameters = [audioMixInputParams]
              sessionToConfigure.audioMix = audioMix // sessionToConfigure 사용
              print("AppDelegate: Audio track found and included in export.")
          } else {
              print("AppDelegate: No audio track found or skipping audio.")
          }
          // --- 오디오 처리 설정 추가 끝 ---
          
          print("AppDelegate: Starting export session...")
          // 3. 비동기 내보내기 실행
          sessionToConfigure.exportAsynchronously { [weak self] in // self를 약하게 캡처
              // 메인 스레드에서 결과 처리
              DispatchQueue.main.async {
                  guard let strongSelf = self else { // self 확인
                      print("AppDelegate: Self is nil in export completion handler.")
                      return
                  }
                  
                  print("AppDelegate: Export session completion handler entered.") 
                  
                  // 멤버 변수에 저장된 세션 확인
                  guard let session = strongSelf.currentExportSession else { 
                      print("AppDelegate: currentExportSession is nil in completion handler.")
                      // result 호출은 이미 self가 nil인 경우 등에서 처리될 수 있으므로 여기선 생략 가능
                      // 또는 특정 에러 전달: result(FlutterError(code: ...))
                      return 
                  }
                  
                  // 상태 값을 먼저 로그로 출력
                  print("AppDelegate: Export session status raw value: \(session.status.rawValue)")
                  // 에러 객체도 확인 (상태와 별개로)
                  if let error = session.error {
                       print("AppDelegate: Export session error object exists: \(error.localizedDescription)")
                  }

                  switch session.status {
                  case .completed:
                      // 파일 크기 가져오기 (오류 발생 가능성 있음)
                      var outputFileSize: UInt64 = 0
                      do {
                           let attributes = try FileManager.default.attributesOfItem(atPath: outputURL.path)
                           outputFileSize = attributes[.size] as? UInt64 ?? 0
                      } catch {
                           print("AppDelegate: Warning - Could not get output file size: \(error)")
                      }
                      print("AppDelegate: Export completed successfully. Output: \(outputURL.path), Size: \(outputFileSize) bytes")
                      strongSelf.currentExportSession = nil // 완료 후 참조 해제
                      result(true)
                  case .failed:
                      let errorDescription = session.error?.localizedDescription ?? "Unknown failure reason"
                      print("AppDelegate: Export failed. Error: \(errorDescription)")
                      strongSelf.currentExportSession = nil // 완료 후 참조 해제
                      result(FlutterError(code: "EXPORT_FAILED", message: "Video export failed", details: errorDescription))
                  case .cancelled:
                      print("AppDelegate: Export cancelled.")
                      strongSelf.currentExportSession = nil // 완료 후 참조 해제
                      result(FlutterError(code: "EXPORT_CANCELLED", message: "Video export cancelled", details: nil))
                  // .unknown, .exporting, .waiting 등 다른 상태 처리
                  default:
                      let errorDescription = session.error?.localizedDescription ?? "Status is \(session.status.rawValue)"
                      print("AppDelegate: Export session ended with unexpected status: \(session.status.rawValue). Error: \(errorDescription)")
                      strongSelf.currentExportSession = nil // 완료 후 참조 해제
                      result(FlutterError(code: "EXPORT_UNEXPECTED_STATUS", message: "Unexpected export status", details: errorDescription))
                  }
              }
          }
      }
  }

  // --- 썸네일 생성 핸들러 추가 ---
  private func handleGenerateThumbnailAV(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
      print("AppDelegate: Handling generateThumbnailAV with AVFoundation")
      
      guard let args = call.arguments as? [String: Any],
            let inputPath = args["inputPath"] as? String,
            let outputPath = args["outputPath"] as? String,
            let timeMs = args["timeMs"] as? Int,
            let needsCrop = args["needsCrop"] as? Bool else { // needsCrop 파라미터 받기
          result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments for AVFoundation thumbnail (missing needsCrop?)", details: nil))
          return
      }
      
      // 크롭 정보는 needsCrop이 true일 때만 필요함
      let cropX = args["cropX"] as? Double
      let cropY = args["cropY"] as? Double
      let cropWidth = args["cropWidth"] as? Double
      let cropHeight = args["cropHeight"] as? Double
      
      // needsCrop이 true인데 크롭 정보가 없으면 에러
      if needsCrop && (cropX == nil || cropY == nil || cropWidth == nil || cropHeight == nil) {
           result(FlutterError(code: "INVALID_ARGS", message: "Missing crop dimensions when needsCrop is true", details: nil))
           return
      }
      
      let inputURL = URL(fileURLWithPath: inputPath)
      let outputURL = URL(fileURLWithPath: outputPath)
      
      DispatchQueue.global(qos: .userInitiated).async {
          let asset = AVURLAsset(url: inputURL)
          let imageGenerator = AVAssetImageGenerator(asset: asset)
          imageGenerator.appliesPreferredTrackTransform = true
          imageGenerator.requestedTimeToleranceBefore = .zero
          imageGenerator.requestedTimeToleranceAfter = .zero
          let requestedTime = CMTimeMake(value: Int64(timeMs), timescale: 1000)

          do {
              // 원본 프레임 이미지 생성
              let originalCGImage = try imageGenerator.copyCGImage(at: requestedTime, actualTime: nil)
              print("AppDelegate: Generated original CGImage size: \(originalCGImage.width) x \(originalCGImage.height)")

              var finalCGImage: CGImage? = nil

              if needsCrop {
                  // --- 이미지 크롭 로직 --- 
                  print("AppDelegate: Cropping thumbnail...")
                  let cropRect = CGRect(x: cropX!, y: cropY!, width: cropWidth!, height: cropHeight!)
                  finalCGImage = originalCGImage.cropping(to: cropRect)
                  if let cropped = finalCGImage {
                      print("AppDelegate: Cropped CGImage size: \(cropped.width) x \(cropped.height)")
                  } else {
                       throw NSError(domain: "ImageCroppingError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to crop CGImage"]) 
                  }
              } else {
                   print("AppDelegate: Skipping thumbnail cropping (16:9).")
                   finalCGImage = originalCGImage // 크롭 불필요 시 원본 사용
              }
              
              guard let imageToSave = finalCGImage else {
                  // 이 경우는 발생하기 어려움 (needsCrop=false 시 originalCGImage 할당됨)
                   throw NSError(domain: "ImageProcessingError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Final CGImage is nil"]) 
              }
              
              // 최종 이미지로 UIImage 생성 및 저장
              let uiImage = UIImage(cgImage: imageToSave)
              print("AppDelegate: Final UIImage size: \(uiImage.size.width) x \(uiImage.size.height)")
              
              guard let jpegData = uiImage.jpegData(compressionQuality: 0.8) else {
                  throw NSError(domain: "ImageConversionError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to convert UIImage to JPEG data"])
              }
              
              try jpegData.write(to: outputURL)
              
              DispatchQueue.main.async {
                  print("AppDelegate: Thumbnail generated successfully at \(outputURL.path) (Cropped: \(needsCrop))")
                  result(outputURL.path)
              }
              
          } catch { 
              DispatchQueue.main.async {
                  print("AppDelegate: Failed to generate or crop thumbnail: \(error)")
                  result(FlutterError(code: "THUMBNAIL_CROP_ERROR", message: "Failed to generate or crop thumbnail", details: error.localizedDescription))
              }
          }
      }
  }

}

