import Foundation
import SwiftUI

// MARK: - Rocket Part
enum RocketPart: String, CaseIterable {
    case noseCone = "Nose Cone"
    case window = "Window"
    case body = "Body"
    case fins = "Fins"
    case fire = "Fire"
}

// MARK: - Car Part
enum CarPart: String, CaseIterable {
    case roof = "Roof"
    case windshield = "Windshield"
    case body = "Body"
    case wheels = "Wheels"
    case exhaust = "Exhaust"
}

// MARK: - Problem Types
enum ProblemType {
    case addition
    case subtraction
    case multiplication
}

struct Problem {
    let type: ProblemType
    let num1: Int
    let num2: Int
    let answer: Int
    
    var question: String {
        switch type {
        case .addition:
            return "\(num1) + \(num2)"
        case .subtraction:
            return "\(num1) − \(num2)"
        case .multiplication:
            return "\(num1) × \(num2)"
        }
    }
}

// MARK: - Saved Rocket
struct SavedRocket: Identifiable, Codable {
    let id: UUID
    let name: String
    let color: String
    let date: Date
    
    init(name: String, color: String) {
        self.id = UUID()
        self.name = name
        self.color = color
        self.date = Date()
    }
}
