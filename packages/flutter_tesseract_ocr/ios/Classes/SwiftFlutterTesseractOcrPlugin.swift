import Flutter
import UIKit
import Vision
import ImageIO

/// iOS side of flutter_tesseract_ocr.
///
/// The published plugin shells out to SwiftyTesseract, whose prebuilt C libraries
/// ship no arm64 simulator slice, which makes the whole app unbuildable for the
/// simulator. This implementation keeps the exact same method channel and argument
/// map but does the recognition with Apple's Vision framework, which needs no
/// prebuilt binaries and works on device and simulator alike.
public class SwiftFlutterTesseractOcrPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "flutter_tesseract_ocr", binaryMessenger: registrar.messenger())
    let instance = SwiftFlutterTesseractOcrPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "extractText":
      guard let params = call.arguments as? [String: Any],
            let imagePath = params["imagePath"] as? String else {
        result(FlutterError(code: "bad_arguments",
                            message: "imagePath is required",
                            details: nil))
        return
      }
      let requested = params["language"] as? String
      DispatchQueue.global(qos: .userInitiated).async {
        let text = SwiftFlutterTesseractOcrPlugin.recognizeText(atPath: imagePath,
                                                               requestedLanguages: requested)
        DispatchQueue.main.async { result(text) }
      }
    default:
      // Vision has no hOCR output; the Android implementation still provides it.
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Vision

  /// Tesseract language codes the Dart side may pass, mapped to Vision identifiers.
  private static let languageMap: [String: String] = [
    "ara": "ar-SA",
    "eng": "en-US",
    "fra": "fr-FR",
    "fre": "fr-FR",
    "deu": "de-DE",
    "ger": "de-DE",
    "spa": "es-ES",
    "ita": "it-IT",
    "por": "pt-BR",
    "rus": "ru-RU",
    "ukr": "uk-UA",
    "jpn": "ja-JP",
    "kor": "ko-KR",
    "chi_sim": "zh-Hans",
    "chi_tra": "zh-Hant",
    "tur": "tr-TR",
    "vie": "vi-VT",
  ]

  private static func supportedLanguages() -> [String] {
    let probe = VNRecognizeTextRequest()
    probe.recognitionLevel = .accurate
    if let languages = try? probe.supportedRecognitionLanguages(), !languages.isEmpty {
      return languages
    }
    return ["en-US"]
  }

  /// Returns the Vision languages to request plus whether Vision should detect the
  /// language itself. Never fails: if nothing requested is supported, it falls back
  /// to automatic detection over the system's own list.
  private static func resolution(for requested: String?) -> (languages: [String], autoDetect: Bool) {
    let supported = supportedLanguages()
    var picked: [String] = []
    if let requested = requested {
      for piece in requested.split(separator: "+") {
        let code = piece.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let vision = languageMap[code], supported.contains(vision), !picked.contains(vision) {
          picked.append(vision)
        }
      }
    }
    if picked.isEmpty {
      return ([supported.first ?? "en-US"], true)
    }
    return (picked, false)
  }

  private static func orientation(of image: UIImage) -> CGImagePropertyOrientation {
    switch image.imageOrientation {
    case .up: return .up
    case .down: return .down
    case .left: return .left
    case .right: return .right
    case .upMirrored: return .upMirrored
    case .downMirrored: return .downMirrored
    case .leftMirrored: return .leftMirrored
    case .rightMirrored: return .rightMirrored
    @unknown default: return .up
    }
  }

  private static func recognizeText(atPath path: String, requestedLanguages: String?) -> String {
    guard let image = UIImage(contentsOfFile: path), let cgImage = image.cgImage else {
      return ""
    }

    let config = resolution(for: requestedLanguages)
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    request.recognitionLanguages = config.languages
    if #available(iOS 16.0, *) {
      request.automaticallyDetectsLanguage = config.autoDetect
    }

    let handler = VNImageRequestHandler(cgImage: cgImage,
                                        orientation: orientation(of: image),
                                        options: [:])
    do {
      try handler.perform([request])
    } catch {
      return ""
    }

    let observations = request.results ?? []
    return observations
      .compactMap { $0.topCandidates(1).first?.string }
      .joined(separator: "\n")
  }
}
