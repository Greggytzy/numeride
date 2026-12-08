import Flutter
import UIKit
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let synthesizer = AVSpeechSynthesizer()
    let channel = FlutterMethodChannel(
      name: "numeride/progress",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "getProgress":
        result(UserDefaults.standard.string(forKey: "numeride_progress"))
      case "saveProgress":
        guard let value = call.arguments as? String else {
          result(FlutterError(code: "invalid_progress", message: "Expected a JSON string", details: nil))
          return
        }
        UserDefaults.standard.set(value, forKey: "numeride_progress")
        result(nil)
      case "speak":
        guard let text = call.arguments as? String,
              let voice = AVSpeechSynthesisVoice(language: "en-US") else {
          result(FlutterError(code: "voice_unavailable", message: "No English system voice is available", details: nil))
          return
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        synthesizer.speak(utterance)
        result(nil)
      case "stopSpeech":
        synthesizer.stopSpeaking(at: .immediate)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
