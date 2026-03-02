import AVFoundation
import SwiftUI

class SoundManager {
    static let shared = SoundManager()
    
    private init() {}
    
    func playSuccess() {
        // Play success sound using system sounds
        AudioServicesPlaySystemSound(1054) // Tink sound
    }
    
    func playError() {
        // Play error sound using system sounds
        AudioServicesPlaySystemSound(1053) // Tock sound
    }
    
    func playLaunch() {
        // Play launch sound using system sounds
        AudioServicesPlaySystemSound(1016) // Swoosh sound
    }
    
    func playUnlock() {
        // Play unlock sound
        AudioServicesPlaySystemSound(1057) // Bloom sound
    }
}
