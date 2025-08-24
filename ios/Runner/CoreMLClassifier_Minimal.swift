import Foundation
import Vision
import CoreML
import UIKit

@objc class CoreMLClassifier: NSObject {
    private let vnModel: VNCoreMLModel
    
    override init() {
        print("🔥 SWIFT MINIMAL: Iniciando...")
        
        guard let url = Bundle.main.url(forResource: "best", withExtension: "mlpackage") else {
            print("❌ SWIFT: Modelo não encontrado")
            fatalError("Modelo não encontrado")
        }
        
        do {
            let ml = try MLModel(contentsOf: url)
            let vnm = try VNCoreMLModel(for: ml)
            vnModel = vnm
            print("✅ SWIFT MINIMAL: Modelo carregado")
        } catch {
            print("❌ SWIFT: Erro: \(error)")
            fatalError("Erro: \(error)")
        }
        
        super.init()
    }
    
    @objc func classifyImage(atPath path: String, topK: Int = 5, completion: @escaping ([[String: Any]]) -> Void) {
        print("🚀 SWIFT MINIMAL: classifyImage")
        
        guard let img = UIImage(contentsOfFile: path),
              let cg = img.cgImage else {
            print("❌ SWIFT: Falha na imagem")
            completion([])
            return
        }
        
        print("✅ SWIFT: Imagem: \(cg.width)x\(cg.height)")
        
        let req = VNCoreMLRequest(model: vnModel) { request, error in
            print("🎯 SWIFT: Callback executado")
            
            if let error = error {
                print("❌ SWIFT: ERRO: \(error)")
                completion([])
                return
            }
            
            print("📊 SWIFT: request.results = \(request.results?.count ?? -1) itens")
            
            // Log RAW dos resultados
            if let results = request.results {
                print("📋 SWIFT: Tipos dos resultados:")
                for (i, result) in results.enumerated() {
                    print("   \(i): \(type(of: result))")
                }
            }
            
            // Tenta VNClassificationObservation
            if let classifications = request.results as? [VNClassificationObservation] {
                print("✅ SWIFT: \(classifications.count) classificações")
                
                if classifications.isEmpty {
                    print("⚠️ SWIFT: LISTA VAZIA!")
                } else {
                    print("🎯 SWIFT: Primeira: \(classifications[0].identifier) = \(classifications[0].confidence)")
                    
                    let top = classifications.prefix(topK).map { obs in
                        return ["label": obs.identifier, "confidence": obs.confidence] as [String: Any]
                    }
                    
                    completion(Array(top))
                    return
                }
            } else {
                print("❌ SWIFT: NÃO é VNClassificationObservation!")
            }
            
            completion([])
        }
        
        req.imageCropAndScaleOption = .centerCrop
        
        let handler = VNImageRequestHandler(cgImage: cg, orientation: .up)
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([req])
            } catch {
                print("❌ SWIFT: Erro perform: \(error)")
                completion([])
            }
        }
    }
    
    @objc func isAvailable() -> Bool {
        return true
    }
}