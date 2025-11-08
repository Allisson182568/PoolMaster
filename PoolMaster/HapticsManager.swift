//
//  HapticsManager.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


// HapticsManager.swift
import Foundation
import UIKit
import AudioToolbox

/// Gerenciador central para feedback háptico e som curto.
/// - Usa UINotificationFeedbackGenerator e UIImpactFeedbackGenerator para haptics oficiais.
/// - Toca um som curto via AudioServicesPlaySystemSound (opcional).
final class HapticsManager {
    static let shared = HapticsManager()
    private init() {}

    /// Tipos de feedback suportados
    enum FeedbackType {
        case success
        case warning
        case error
        case light
    }

    /// Play a combined haptic + optional short sound.
    /// Use em eventos como "tarefa marcada" (success) ou "erro ao salvar" (error).
    func play(_ type: FeedbackType, withSound: Bool = false) {
        // Haptic
        DispatchQueue.main.async {
            switch type {
            case .success:
                let gen = UINotificationFeedbackGenerator()
                gen.prepare()
                gen.notificationOccurred(.success)
            case .warning:
                let gen = UINotificationFeedbackGenerator()
                gen.prepare()
                gen.notificationOccurred(.warning)
            case .error:
                let gen = UINotificationFeedbackGenerator()
                gen.prepare()
                gen.notificationOccurred(.error)
            case .light:
                let gen = UIImpactFeedbackGenerator(style: .light)
                gen.prepare()
                gen.impactOccurred()
            }
        }

        // Optional short system sound
        if withSound {
            playShortSystemSound()
        }
    }

    /// Play a short system sound. Uses a common system sound id; may vary across iOS versions.
    /// If you prefer a custom audio file, use AVAudioPlayer and bundle the file in the app.
    private func playShortSystemSound() {
        // Common short 'tap' sound ID - works on most devices
        // Note: system sound IDs are not public API for all sounds; this is a pragmatic choice.
        let soundID: SystemSoundID = 1104 // short 'tap' / keypress-like effect on many iPhones
        AudioServicesPlaySystemSound(soundID)
    }

    // If you want to play a bundled custom sound instead, use this helper:
    func playBundledSound(named filename: String, ext: String) {
        guard let url = Bundle.main.url(forResource: filename, withExtension: ext) else { return }
        var soundID: SystemSoundID = 0
        AudioServicesCreateSystemSoundID(url as CFURL, &soundID)
        AudioServicesPlaySystemSound(soundID)
    }
}