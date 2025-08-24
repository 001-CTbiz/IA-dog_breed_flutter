import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    private var classifier: CoreMLClassifier?
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        print("🔥🔥🔥 SWIFT AppDelegate INICIADO! 🔥🔥🔥")
        let controller = window?.rootViewController as! FlutterViewController
        let channel = FlutterMethodChannel(name: "dog_breed/classify",
                                         binaryMessenger: controller.binaryMessenger)
        
        // Inicializar o classificador
        print("🔥 SWIFT: Inicializando CoreMLClassifier...")
        classifier = CoreMLClassifier()
        print("🔥 SWIFT: CoreMLClassifier inicializado!")
        
        channel.setMethodCallHandler { [weak self] call, result in
            switch call.method {
            case "classifyImage":
                print("🔥 SWIFT: AppDelegate recebeu classifyImage")
                guard let args = call.arguments as? [String: Any],
                      let path = args["path"] as? String,
                      let topK = args["topK"] as? Int else {
                    print("🔥 SWIFT: Argumentos inválidos")
                    result(FlutterError(code: "INVALID_ARGUMENTS", 
                                      message: "Argumentos inválidos", 
                                      details: nil))
                    return
                }
                
                print("🔥 SWIFT: Chamando classifier.classifyImage")
                self?.classifier?.classifyImage(atPath: path, topK: topK) { preds in
                    print("🔥 SWIFT: Callback recebido com \(preds.count) resultados")
                    DispatchQueue.main.async {
                        result(preds)
                    }
                }
                
            case "isAvailable":
                let available = self?.classifier?.isAvailable() ?? false
                result(available)
                
            default:
                result(FlutterMethodNotImplemented)
            }
        }
        
        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
