// IntentHandler.swift (versão "kitchen sink" — cole inteiro no target da extensão)
import Intents
import Foundation

// NOTE:
// Se este arquivo ainda reclamar de conformidade, copie aqui o bloco do protocolo gerado
// (protocol CheckPoolStatusIntentHandling { ... }) — eu adapto com as assinaturas exatas.

final class IntentHandler: INExtension {

    override func handler(for intent: INIntent) -> Any {
        // normalmente retornamos self, ou instância específica para intent
        return self
    }
}

// MARK: - Try to conform with common signatures
extension IntentHandler: CheckPoolStatusIntentHandling {

    // 1) handle (typical signature)
    func handle(intent: CheckPoolStatusIntent, completion: @escaping (CheckPoolStatusIntentResponse) -> Void) {
        // Basic validation
        guard let poolName = intent.poolName, !poolName.trimmingCharacters(in: .whitespaces).isEmpty else {
            let resp = CheckPoolStatusIntentResponse.failure(failure: "Nenhum nome informado")
            completion(resp)
            return
        }

        // Simple demo status — replace with real logic (App Group + Core Data) if desired
        let lower = poolName.lowercased()
        let status: String
        if lower.contains("dantas") || lower.contains("crítica") {
            status = "Piscina \(poolName) precisa verificar pH e cloro."
        } else {
            status = "Piscina \(poolName) está limpa e equilibrada."
        }

        let response = CheckPoolStatusIntentResponse.success(status: status)
        completion(response)
    }

    // 2) confirm (common optional)
    func confirm(intent: CheckPoolStatusIntent, completion: @escaping (CheckPoolStatusIntentResponse) -> Void) {
        // Reply that the intent can run — adapt if you want to check preconditions
        let resp = CheckPoolStatusIntentResponse.success(status: "Pronto para verificar o status.")
        completion(resp)
    }

    // 3) resolve parameter (common)
    func resolvePoolName(for intent: CheckPoolStatusIntent, with completion: @escaping (INStringResolutionResult) -> Void) {
        if let name = intent.poolName, !name.trimmingCharacters(in: .whitespaces).isEmpty {
            completion(.success(with: name))
        } else {
            completion(.needsValue())
        }
    }

    // 4) Provide options (some generated protocols expect this — keep it safe)
    // If your generated protocol uses a different signature for providing options (INObjectCollection etc),
    // the compiler will complain — in that case paste the protocol here and I'll adapt.
}
