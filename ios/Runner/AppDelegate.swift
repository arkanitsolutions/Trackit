import UIKit
import Flutter
import CoreHaptics

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    private var hapticEngine: CHHapticEngine?
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
        let hapticChannel = FlutterMethodChannel(name: "com.alltracker/haptic",
                                                  binaryMessenger: controller.binaryMessenger)
        
        hapticChannel.setMethodCallHandler({
            [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
            guard let self = self else { return }
            
            switch call.method {
            case "isAvailable":
                result(CHHapticEngine.capabilitiesForHardware().supportsHaptics)
                
            case "light":
                self.triggerImpact(style: .light)
                result(nil)
                
            case "medium":
                self.triggerImpact(style: .medium)
                result(nil)
                
            case "heavy":
                self.triggerImpact(style: .heavy)
                result(nil)
                
            case "selection":
                self.triggerSelection()
                result(nil)
                
            case "success":
                self.triggerNotification(type: .success)
                result(nil)
                
            case "warning":
                self.triggerNotification(type: .warning)
                result(nil)
                
            case "error":
                self.triggerNotification(type: .error)
                result(nil)
                
            case "custom":
                if let args = call.arguments as? [String: Any],
                   let intensity = args["intensity"] as? Double,
                   let duration = args["duration"] as? Int {
                    self.triggerCustomHaptic(intensity: intensity, duration: duration)
                }
                result(nil)
                
            case "dispose":
                self.disposeHapticEngine()
                result(nil)
                
            default:
                result(FlutterMethodNotImplemented)
            }
        })
        
        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    private func initializeHapticEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
        do {
            hapticEngine = try CHHapticEngine()
            try hapticEngine?.start()
        } catch {
            print("Haptic engine creation error: \(error)")
        }
    }
    
    private func triggerImpact(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }
    
    private func triggerSelection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }
    
    private func triggerNotification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }
    
    private func triggerCustomHaptic(intensity: Double, duration: Int) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            triggerImpact(style: .medium)
            return
        }
        
        if hapticEngine == nil {
            initializeHapticEngine()
        }
        
        guard let engine = hapticEngine else { return }
        
        let intensityParam = CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(intensity))
        let sharpnessParam = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
        
        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [intensityParam, sharpnessParam],
            relativeTime: 0,
            duration: TimeInterval(duration) / 1000.0
        )
        
        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            print("Failed to play custom haptic: \(error)")
        }
    }
    
    private func disposeHapticEngine() {
        hapticEngine?.stop()
        hapticEngine = nil
    }
}

