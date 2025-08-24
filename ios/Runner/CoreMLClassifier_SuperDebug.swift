import Foundation
import Vision
import CoreML
import UIKit

@objc class CoreMLClassifier: NSObject {
    private let vnModel: VNCoreMLModel
    
    override init() {
        print("🔥 SWIFT DEBUG: CoreMLClassifier.init() INICIADO")
        
        // Verifica recursos disponíveis
        if let packagePaths = Bundle.main.paths(forResourcesOfType: "mlpackage", inDirectory: nil) {
            print("📦 SWIFT: Modelos encontrados: \(packagePaths.count)")
            for (index, path) in packagePaths.enumerated() {
                print("   \(index + 1). \(path)")
            }
        }
        
        guard let url = Bundle.main.url(forResource: "best", withExtension: "mlpackage") else {
            print("❌ SWIFT: best.mlpackage não encontrado")
            fatalError("Modelo não encontrado")
        }
        
        print("✅ SWIFT: URL do modelo: \(url)")
        
        do {
            let ml = try MLModel(contentsOf: url)
            print("✅ SWIFT: MLModel carregado")
            
            // Log detalhado do modelo
            let description = ml.modelDescription
            print("📋 SWIFT: Metadados do modelo:")
            print("   📝 Descrição: \(description.metadata[.description] ?? "N/A")")
            print("   📊 Inputs: \(description.inputDescriptionsByName.count)")
            print("   📤 Outputs: \(description.outputDescriptionsByName.count)")
            
            // Verifica entrada e saída
            for (name, input) in description.inputDescriptionsByName {
                print("   📥 Input '\(name)': \(input.type)")
                if case .image = input.type {
                    print("      🖼️ É uma imagem")
                }
            }
            
            for (name, output) in description.outputDescriptionsByName {
                print("   📤 Output '\(name)': \(output.type)")
                if case .multiArray(let constraint) = output.type {
                    print("      📊 MultiArray: \(constraint)")
                }
            }
            
            let vnm = try VNCoreMLModel(for: ml)
            vnModel = vnm
            print("✅ SWIFT: VNCoreMLModel criado")
            
        } catch {
            print("❌ SWIFT: Erro ao carregar modelo: \(error)")
            fatalError("Erro: \(error)")
        }
        
        super.init()
        
        if #available(iOS 13.0, *) {
            vnModel.inputImageFeatureName = "image"
            print("✅ SWIFT: inputImageFeatureName configurado")
        }
        
        print("🎉 SWIFT: Inicialização completa!")
    }
    
    @objc func classifyImage(atPath path: String, topK: Int = 5, completion: @escaping ([[String: Any]]) -> Void) {
        print("")
        print("🚀 SWIFT DEBUG: classifyImage INICIADO")
        print("📁 SWIFT: Caminho: \(path)")
        print("🔢 SWIFT: TopK: \(topK)")
        
        // Verifica arquivo
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: path) else {
            print("❌ SWIFT: Arquivo não existe: \(path)")
            completion([])
            return
        }
        
        print("✅ SWIFT: Arquivo existe")
        
        // Verifica atributos do arquivo
        do {
            let attributes = try fileManager.attributesOfItem(atPath: path)
            if let size = attributes[.size] as? Int64 {
                print("📊 SWIFT: Tamanho do arquivo: \(size) bytes")
            }
        } catch {
            print("⚠️ SWIFT: Erro ao ler atributos: \(error)")
        }
        
        // Carrega UIImage
        guard let img = UIImage(contentsOfFile: path) else {
            print("❌ SWIFT: Falha ao carregar UIImage")
            completion([])
            return
        }
        
        print("✅ SWIFT: UIImage carregada")
        print("📐 SWIFT: Dimensões: \(img.size.width)x\(img.size.height)")
        print("🎨 SWIFT: Scale: \(img.scale)")
        
        // Verifica CGImage
        guard let cg = img.cgImage else {
            print("❌ SWIFT: Falha ao obter CGImage")
            completion([])
            return
        }
        
        print("✅ SWIFT: CGImage obtida")
        print("📐 SWIFT: CGImage: \(cg.width)x\(cg.height)")
        print("🎨 SWIFT: Bits per component: \(cg.bitsPerComponent)")
        print("🎨 SWIFT: Color space: \(cg.colorSpace?.name ?? "unknown")")
        
        // Cria requisição Vision
        let req = VNCoreMLRequest(model: vnModel) { request, error in
            print("")
            print("🎯 SWIFT DEBUG: Callback da classificação")
            
            if let error = error {
                print("❌ SWIFT: ERRO na classificação: \(error)")
                print("❌ SWIFT: Descrição: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion([])
                }
                return
            }
            
            print("✅ SWIFT: Classificação sem erro")
            print("🔍 SWIFT: Verificando resultados...")
            
            // Log detalhado dos resultados
            print("📊 SWIFT: request.results tipo: \(type(of: request.results))")
            print("📊 SWIFT: request.results count: \(request.results?.count ?? -1)")
            
            if let results = request.results {
                print("📋 SWIFT: Resultados brutos:")
                for (index, result) in results.enumerated() {
                    print("   \(index): \(type(of: result)) - \(result)")
                }
            }
            
            // Tenta conversão para VNClassificationObservation
            guard let classificationResults = request.results as? [VNClassificationObservation] else {
                print("❌ SWIFT: FALHA na conversão para VNClassificationObservation")
                print("❌ SWIFT: Tipo real: \(type(of: request.results))")
                
                // Tenta outras conversões
                if let results = request.results {
                    print("🔍 SWIFT: Tentando análise alternativa...")
                    for (index, result) in results.enumerated() {
                        print("   \(index): \(result)")
                        
                        // Verifica se é VNCoreMLFeatureValueObservation
                        if let featureResult = result as? VNCoreMLFeatureValueObservation {
                            print("   📊 VNCoreMLFeatureValueObservation: \(featureResult.featureName)")
                            print("   📊 Feature value: \(featureResult.featureValue)")
                        }
                    }
                }
                
                DispatchQueue.main.async {
                    completion([])
                }
                return
            }
            
            print("✅ SWIFT: Conversão bem-sucedida!")
            print("🎯 SWIFT: \(classificationResults.count) classificações encontradas")
            
            if classificationResults.isEmpty {
                print("⚠️ SWIFT: NENHUMA classificação retornada pelo modelo!")
                DispatchQueue.main.async {
                    completion([])
                }
                return
            }
            
            // Log de TODAS as classificações
            print("📋 SWIFT: TODAS as classificações:")
            for (index, observation) in classificationResults.enumerated() {
                let percentage = String(format: "%.4f%%", observation.confidence * 100)
                print("   \(index + 1). \(observation.identifier): \(percentage)")
                
                if index >= 9 { // Mostra apenas top 10
                    print("   ... (total: \(classificationResults.count))")
                    break
                }
            }
            
            // Prepara resposta
            let top = classificationResults.prefix(topK).map { observation in
                let result = [
                    "label": observation.identifier,
                    "confidence": observation.confidence
                ] as [String : Any]
                return result
            }
            
            print("✅ SWIFT: \(top.count) predições preparadas")
            print("🎯 SWIFT: Top predição: \(classificationResults.first?.identifier ?? "N/A") (\(String(format: "%.2f%%", (classificationResults.first?.confidence ?? 0) * 100)))")
            
            DispatchQueue.main.async {
                completion(Array(top))
            }
        }
        
        // Configurações da requisição
        req.imageCropAndScaleOption = .centerCrop
        print("🔧 SWIFT: Configuração centerCrop aplicada")
        
        // Testa diferentes orientações se necessário
        let handler = VNImageRequestHandler(cgImage: cg, orientation: .up)
        print("📐 SWIFT: Handler criado com orientação .up")
        
        DispatchQueue.global(qos: .userInitiated).async {
            print("🚀 SWIFT: Executando classificação...")
            do {
                try handler.perform([req])
                print("✅ SWIFT: handler.perform concluído")
            } catch {
                print("❌ SWIFT: ERRO em handler.perform: \(error)")
                print("❌ SWIFT: Descrição: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion([])
                }
            }
        }
    }
    
    @objc func isAvailable() -> Bool {
        print("🔍 SWIFT: isAvailable() = true")
        return true
    }
}