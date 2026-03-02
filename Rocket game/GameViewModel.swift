import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var unlockedParts: Set<RocketPart> = []
    @Published var partColors: [RocketPart: Color] = [:]
    @Published var unlockedCarParts: Set<CarPart> = []
    @Published var carPartColors: [CarPart: Color] = [:]
    @Published var currentProblem: Problem?
    @Published var currentPart: RocketPart?
    @Published var currentCarPart: CarPart?
    @Published var isLaunching = false
    @Published var savedRockets: [SavedRocket] = []
    @Published var selectedColor: Color = .blue
    
    init() {
        loadSavedRockets()
    }
    
    // MARK: - Rocket Methods
    func startProblem(for part: RocketPart) {
        currentPart = part
        currentCarPart = nil
        currentProblem = generateProblem()
    }
    
    func isPartUnlocked(_ part: RocketPart) -> Bool {
        unlockedParts.contains(part)
    }
    
    func getPartColor(_ part: RocketPart) -> Color {
        return partColors[part] ?? .gray
    }
    
    func allPartsUnlocked() -> Bool {
        unlockedParts.count == RocketPart.allCases.count
    }
    
    // MARK: - Car Methods
    func startCarProblem(for part: CarPart) {
        currentCarPart = part
        currentPart = nil
        currentProblem = generateProblem()
    }
    
    func isCarPartUnlocked(_ part: CarPart) -> Bool {
        unlockedCarParts.contains(part)
    }
    
    func getCarPartColor(_ part: CarPart) -> Color {
        return carPartColors[part] ?? .gray
    }
    
    func allCarPartsUnlocked() -> Bool {
        unlockedCarParts.count == CarPart.allCases.count
    }
    
    // MARK: - Common Methods
    func checkAnswer(_ answer: Int) -> Bool {
        guard let problem = currentProblem else { return false }
        
        if answer == problem.answer {
            if let part = currentPart {
                unlockedParts.insert(part)
                partColors[part] = selectedColor
            } else if let carPart = currentCarPart {
                unlockedCarParts.insert(carPart)
                carPartColors[carPart] = selectedColor
            }
            currentProblem = nil
            currentPart = nil
            currentCarPart = nil
            return true
        }
        return false
    }
    
    func launchRocket() {
        isLaunching = true
    }
    
    func resetGame() {
        unlockedParts.removeAll()
        partColors.removeAll()
        unlockedCarParts.removeAll()
        carPartColors.removeAll()
        currentProblem = nil
        currentPart = nil
        currentCarPart = nil
        isLaunching = false
    }
    
    func saveRocket(name: String) {
        let colorName = colorToString(selectedColor)
        let rocket = SavedRocket(name: name, color: colorName)
        savedRockets.append(rocket)
        saveToDisk()
    }
    
    private func generateProblem() -> Problem {
        let types: [ProblemType] = [.addition, .subtraction]
        let type = types.randomElement()!
        
        switch type {
        case .addition:
            // Two digit + one digit (e.g., 15+2, 79+9)
            let num1 = Int.random(in: 10...89)
            let num2 = Int.random(in: 1...9)
            return Problem(type: .addition, num1: num1, num2: num2, answer: num1 + num2)
        case .subtraction:
            // Two digit - one digit (e.g., 43-4, 25-3)
            let num1 = Int.random(in: 10...50)
            let num2 = Int.random(in: 1...min(9, num1 - 1))
            return Problem(type: .subtraction, num1: num1, num2: num2, answer: num1 - num2)
        case .multiplication:
            // Not used yet
            let num1 = Int.random(in: 2...3)
            let num2 = Int.random(in: 2...4)
            return Problem(type: .multiplication, num1: num1, num2: num2, answer: num1 * num2)
        }
    }
    
    private func colorToString(_ color: Color) -> String {
        if color == .blue { return "blue" }
        if color == .red { return "red" }
        if color == .green { return "green" }
        if color == .orange { return "orange" }
        if color == .purple { return "purple" }
        if color == .pink { return "pink" }
        return "blue"
    }
    
    private func saveToDisk() {
        if let encoded = try? JSONEncoder().encode(savedRockets) {
            UserDefaults.standard.set(encoded, forKey: "savedRockets")
        }
    }
    
    private func loadSavedRockets() {
        if let data = UserDefaults.standard.data(forKey: "savedRockets"),
           let decoded = try? JSONDecoder().decode([SavedRocket].self, from: data) {
            savedRockets = decoded
        }
    }
}
