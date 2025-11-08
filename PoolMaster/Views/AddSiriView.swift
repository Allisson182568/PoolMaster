import Foundation
import SwiftUI
import Intents
import IntentsUI

/// SwiftUI wrapper for "Add to Siri" view controller, now with confirmation
struct AddSiriView: UIViewControllerRepresentable {
    let activity: NSUserActivity
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = UIViewController()
        let shortcut = INShortcut(userActivity: activity)
        let addController = INUIAddVoiceShortcutViewController(shortcut: shortcut)
        addController.delegate = context.coordinator
        vc.view.backgroundColor = .clear
        DispatchQueue.main.async {
            vc.present(addController, animated: true, completion: nil)
        }
        return vc
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, INUIAddVoiceShortcutViewControllerDelegate {
        let parent: AddSiriView
        init(_ parent: AddSiriView) { self.parent = parent }

        func addVoiceShortcutViewController(_ controller: INUIAddVoiceShortcutViewController,
                                            didFinishWith voiceShortcut: INVoiceShortcut?,
                                            error: Error?) {
            controller.dismiss(animated: true) {
                if error == nil {
                    // explicit 'self' required by compiler in this closure
                    self.showAlert(title: "Atalho adicionado ✅",
                                   message: "Agora você pode dizer ao Siri: \"\(voiceShortcut?.invocationPhrase ?? "Verificar status da piscina")\"")
                }
                self.parent.dismiss()
            }
        }

        func addVoiceShortcutViewControllerDidCancel(_ controller: INUIAddVoiceShortcutViewController) {
            controller.dismiss(animated: true) {
                self.parent.dismiss()
            }
        }

        private func showAlert(title: String, message: String) {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .first { $0.isKeyWindow }?
                .rootViewController?
                .present(alert, animated: true)
        }
    }
}
