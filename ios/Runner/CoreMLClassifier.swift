import Foundation
import Vision
import CoreML
import UIKit

@objc class CoreMLClassifier: NSObject {
    private var vnModel: VNCoreMLModel?
    private var isModelLoaded = false
    
    override init() {
        print("🔥 SWIFT DEBUG: Iniciando CoreMLClassifier no dispositivo físico...")
        
        // Debug detalhado do dispositivo
        print("📱 SWIFT: Dispositivo: \(UIDevice.current.model)")
        print("📱 SWIFT: Sistema: \(UIDevice.current.systemName) \(UIDevice.current.systemVersion)")
        print("📱 SWIFT: Memória disponível: \(ProcessInfo.processInfo.physicalMemory / 1024 / 1024) MB")
        
        // Debug detalhado do bundle
        print("📂 SWIFT: Bundle path: \(Bundle.main.bundlePath)")
        
        // Listar todos os recursos .mlpackage
        let mlpackages = Bundle.main.paths(forResourcesOfType: "mlpackage", inDirectory: nil)
        print("📦 SWIFT: MLPackages encontrados: \(mlpackages.count)")
        for (i, path) in mlpackages.enumerated() {
            print("   \(i+1). \(path)")
        }
        
        // Listar todo o conteúdo do bundle principal
        if let resourcePath = Bundle.main.resourcePath {
            print("📁 SWIFT: Resource path: \(resourcePath)")
            do {
                let contents = try FileManager.default.contentsOfDirectory(atPath: resourcePath)
                print("📋 SWIFT: Bundle contents (\(contents.count) items):")
                for item in contents.sorted() {
                    print("   - \(item)")
                }
            } catch {
                print("❌ SWIFT: Erro ao listar bundle: \(error)")
            }
        }
        
        // Primeiro tenta encontrar o .mlpackage
        var url: URL?
        
        // Tenta encontrar o .mlpackage
        if let mlpackageURL = Bundle.main.url(forResource: "best", withExtension: "mlpackage") {
            url = mlpackageURL
            print("✅ SWIFT: Modelo .mlpackage encontrado: \(mlpackageURL)")
        }
        // Se não encontrar, tenta o .mlmodelc
        else if let mlmodelcURL = Bundle.main.url(forResource: "best", withExtension: "mlmodelc") {
            url = mlmodelcURL
            print("✅ SWIFT: Modelo .mlmodelc encontrado: \(mlmodelcURL)")
        }
        // Se não encontrar nenhum, tenta procurar em subdiretórios
        else if let resourcePath = Bundle.main.resourcePath {
            let fileManager = FileManager.default
            do {
                let contents = try fileManager.contentsOfDirectory(atPath: resourcePath)
                for item in contents {
                    if item.hasSuffix(".mlpackage") || item.hasSuffix(".mlmodelc") {
                        let fullPath = (resourcePath as NSString).appendingPathComponent(item)
                        url = URL(fileURLWithPath: fullPath)
                        print("✅ SWIFT: Modelo encontrado em subdiretório: \(fullPath)")
                        break
                    }
                }
            } catch {
                print("❌ SWIFT: Erro ao procurar em subdiretórios: \(error)")
            }
        }
        
        if let modelURL = url {
            print("🚀 SWIFT: Tentando carregar modelo: \(modelURL)")
            
            do {
                // Verificar se o arquivo existe e é acessível
                let fileExists = FileManager.default.fileExists(atPath: modelURL.path)
                print("📁 SWIFT: Arquivo existe: \(fileExists)")
                
                if fileExists {
                    let fileSize = try FileManager.default.attributesOfItem(atPath: modelURL.path)[.size] as? Int64 ?? 0
                    print("📏 SWIFT: Tamanho do arquivo: \(fileSize / 1024 / 1024) MB")
                }
                
                let ml = try MLModel(contentsOf: modelURL)
                print("✅ SWIFT: MLModel criado com sucesso")
                
                let vnm = try VNCoreMLModel(for: ml)
                print("✅ SWIFT: VNCoreMLModel criado com sucesso")
                
                vnModel = vnm
                isModelLoaded = true
                print("✅ SWIFT DEBUG: Modelo carregado com sucesso no dispositivo físico!")
                
            } catch {
                print("❌ SWIFT: Erro ao carregar modelo: \(error)")
                print("❌ SWIFT: Tipo de erro: \(type(of: error))")
                
                // Log detalhado do erro
                print("🔍 SWIFT: Erro detalhado: \(error)")
                print("🔍 SWIFT: Tipo de erro: \(type(of: error))")
                print("🔍 SWIFT: Descrição: \(error.localizedDescription)")
                
                print("⚠️ SWIFT: Aplicação continuará sem o classificador")
                isModelLoaded = false
            }
        } else {
            print("❌ SWIFT: Nenhum modelo encontrado")
            print("📂 SWIFT: Bundle path: \(Bundle.main.bundlePath)")
            print("📦 SWIFT: Procurando por arquivos .mlpackage ou .mlmodelc")
            
            // Lista todos os recursos para debug
            if let resourcePath = Bundle.main.resourcePath {
                do {
                    let contents = try FileManager.default.contentsOfDirectory(atPath: resourcePath)
                    print("📋 SWIFT: Todos os recursos do bundle:")
                    for item in contents.sorted() {
                        print("   - \(item)")
                    }
                } catch {
                    print("❌ SWIFT: Erro ao listar recursos: \(error)")
                }
            }
            
            print("⚠️ SWIFT: Aplicação continuará sem o classificador")
            isModelLoaded = false
        }
        
        super.init()
    }
    
    @objc func isAvailable() -> Bool {
        let available = isModelLoaded && vnModel != nil
        print("🔍 SWIFT: isAvailable() retornando: \(available)")
        return available
    }
    
    @objc func classifyImage(atPath path: String, topK: Int = 5, completion: @escaping ([[String: Any]]) -> Void) {
        print("🚀 SWIFT FIXED: classifyImage chamado no dispositivo físico")
        
        // Verifica se o modelo está disponível
        guard isAvailable() else {
            print("❌ SWIFT: Modelo não disponível para classificação")
            completion([])
            return
        }
        
        print("📸 SWIFT: Tentando carregar imagem de: \(path)")
        
        guard let img = UIImage(contentsOfFile: path),
              let cg = img.cgImage else {
            print("❌ SWIFT: Falha ao carregar imagem")
            completion([])
            return
        }
        
        print("✅ SWIFT: Imagem carregada: \(cg.width)x\(cg.height)")
        
        let req = VNCoreMLRequest(model: vnModel!) { request, error in
            print("🎯 SWIFT FIXED: Callback executado no dispositivo físico")
            
            if let error = error {
                print("❌ SWIFT: ERRO na classificação: \(error)")
                completion([])
                return
            }
            
            print("📊 SWIFT: \(request.results?.count ?? -1) resultados recebidos")
            
            // Tenta VNCoreMLFeatureValueObservation para acessar raw output
            if let featureResults = request.results as? [VNCoreMLFeatureValueObservation],
               let firstResult = featureResults.first {
                
                print("✅ SWIFT: VNCoreMLFeatureValueObservation encontrado")
                print("📋 SWIFT: Feature name: \(firstResult.featureName)")
                
                let featureValue = firstResult.featureValue
                
                if let multiArray = featureValue.multiArrayValue {
                    print("✅ SWIFT: MultiArray encontrado")
                    print("📊 SWIFT: Shape: \(multiArray.shape)")
                    print("📊 SWIFT: Count: \(multiArray.count)")
                    
                    // Converte para array de Double
                    var probabilities: [Double] = []
                    for i in 0..<multiArray.count {
                        let prob = multiArray[i].doubleValue
                        probabilities.append(prob)
                    }
                    
                    // Encontra os top-K resultados
                    let sortedIndices = probabilities.enumerated()
                        .sorted { $0.element > $1.element }
                        .prefix(topK)
                        .map { $0.offset }
                    
                    // Cria resultados com nomes reais das raças
                    var results: [[String: Any]] = []
                    for (i, index) in sortedIndices.enumerated() {
                        let confidence = probabilities[index]
                        
                        // Mapeamento das 120 raças (Stanford Dogs Dataset)
                        let breedNames = [
                            "Affenpinscher", "Afghan Hound", "African Hunting Dog", "Airedale", "American Staffordshire Terrier",
                            "Appenzeller", "Australian Terrier", "Basenji", "Basset", "Beagle", "Bedlington Terrier",
                            "Bernese Mountain Dog", "Black and Tan Coonhound", "Blenheim Spaniel", "Bloodhound",
                            "Bluetick", "Border Collie", "Border Terrier", "Borzoi", "Boston Bull", "Bouvier des Flandres",
                            "Boxer", "Brabancon Griffon", "Briard", "Brittany Spaniel", "Bull Mastiff", "Cairn",
                            "Cardigan", "Chesapeake Bay Retriever", "Chow", "Clumber", "Cocker Spaniel", "Collie",
                            "Curly Coated Retriever", "Dandie Dinmont", "Dhole", "Dingo", "Doberman", "English Foxhound",
                            "English Setter", "English Springer", "Entlebucher", "Eskimo Dog", "Flat Coated Retriever",
                            "French Bulldog", "German Shepherd", "German Short Haired Pointer", "Giant Schnauzer",
                            "Golden Retriever", "Gordon Setter", "Great Dane", "Great Pyrenees", "Greater Swiss Mountain Dog",
                            "Groenendael", "Ibizan Hound", "Irish Setter", "Irish Terrier", "Irish Water Spaniel",
                            "Irish Wolfhound", "Italian Greyhound", "Japanese Spaniel", "Keeshond", "Kelpie",
                            "Kerry Blue Terrier", "Komondor", "Kuvasz", "Labrador Retriever", "Lakeland Terrier",
                            "Leonberg", "Lhasa", "Malamute", "Malinois", "Maltese Dog", "Mexican Hairless",
                            "Miniature Pinscher", "Miniature Poodle", "Miniature Schnauzer", "Newfoundland",
                            "Norfolk Terrier", "Norwegian Elkhound", "Norwich Terrier", "Old English Sheepdog",
                            "Otterhound", "Papillon", "Pekinese", "Pembroke", "Pomeranian", "Pug", "Redbone",
                            "Rhodesian Ridgeback", "Rottweiler", "Saint Bernard", "Saluki", "Samoyed", "Schipperke",
                            "Scotch Terrier", "Scottish Deerhound", "Sealyham Terrier", "Shetland Sheepdog",
                            "Shih Tzu", "Siberian Husky", "Silky Terrier", "Soft Coated Wheaten Terrier",
                            "Staffordshire Bullterrier", "Standard Poodle", "Standard Schnauzer", "Sussex Spaniel",
                            "Tibetan Mastiff", "Tibetan Terrier", "Toy Poodle", "Toy Terrier", "Vizsla",
                            "Walker Hound", "Weimaraner", "Welsh Springer Spaniel", "West Highland White Terrier",
                            "Whippet", "Wire Haired Fox Terrier", "Yorkshire Terrier"
                        ]
                        
                        let breedName = index < breedNames.count ? breedNames[index] : "Raça Desconhecida"
                        
                        results.append([
                            "label": breedName,
                            "confidence": confidence,
                            "rank": i + 1
                        ])
                        
                        print("   \(i+1). \(breedName): \(confidence)")
                    }
                    
                    print("🎯 SWIFT: Retornando \(results.count) resultados no dispositivo físico")
                    completion(results)
                    
                } else {
                    print("❌ SWIFT: MultiArray não encontrado")
                    completion([])
                }
                
            } else {
                print("❌ SWIFT: VNCoreMLFeatureValueObservation não encontrado")
                completion([])
            }
        }
        
        // Configura a request
        req.imageCropAndScaleOption = .centerCrop
        
        print("🔄 SWIFT: Executando classificação no dispositivo físico...")
        
        // Executa a request
        let handler = VNImageRequestHandler(cgImage: cg, options: [:])
        
        do {
            try handler.perform([req])
            print("✅ SWIFT: Request de classificação iniciada com sucesso")
        } catch {
            print("❌ SWIFT: Erro ao executar request: \(error)")
            completion([])
        }
    }
}