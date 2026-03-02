
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    @State private var showGarage = false
    @State private var showSaveDialog = false
    @State private var rocketName = ""
    @State private var countdown = 3
    @State private var showCountdown = false
    @State private var showConfetti = false
    @State private var selectedVehicle: VehicleType? = nil
    
    var body: some View {
        Group {
            if selectedVehicle == nil {
                // Show vehicle selection screen
                VehicleSelectionView(selectedVehicle: $selectedVehicle)
            } else {
                // Show game screen
                gameView
            }
        }
    }
    
    private var gameView: some View {
        ZStack {
            backgroundView
            mainContent
            
            // Confetti overlay
            if showConfetti {
                ConfettiView()
                    .allowsHitTesting(false)
            }
        }
        .sheet(isPresented: $showGarage) {
            GarageView(viewModel: viewModel)
        }
        .alert("Save Your Rocket", isPresented: $showSaveDialog) {
            TextField("Rocket name", text: $rocketName)
            Button("Save") {
                if !rocketName.isEmpty {
                    viewModel.saveRocket(name: rocketName)
                    rocketName = ""
                }
                viewModel.resetGame()
                showConfetti = false
            }
            Button("Skip") {
                viewModel.resetGame()
                showConfetti = false
            }
        } message: {
            Text("Give your rocket a name!")
        }
        .onChange(of: viewModel.isLaunching) { isLaunching in
            if isLaunching {
                showConfetti = true
                SoundManager.shared.playLaunch()
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    showSaveDialog = true
                }
            }
        }
    }
    
    private var backgroundView: some View {
        ZStack {
            // Animated gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.1, blue: 0.3),
                    Color(red: 0.1, green: 0.05, blue: 0.25),
                    Color(red: 0.15, green: 0.0, blue: 0.2)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Animated stars
            ForEach(0..<30, id: \.self) { index in
                Circle()
                    .fill(Color.white.opacity(Double.random(in: 0.3...0.9)))
                    .frame(width: CGFloat.random(in: 1...3), height: CGFloat.random(in: 1...3))
                    .position(
                        x: CGFloat.random(in: 0...400),
                        y: CGFloat.random(in: 0...900)
                    )
            }
            
            // Subtle glow effects
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [Color.purple.opacity(0.3), Color.clear]),
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: 300
                    )
                )
                .frame(width: 400, height: 400)
                .offset(x: -100, y: -100)
            
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.clear]),
                        center: .bottomTrailing,
                        startRadius: 0,
                        endRadius: 250
                    )
                )
                .frame(width: 350, height: 350)
                .offset(x: 100, y: 100)
        }
    }
    
    private var mainContent: some View {
        VStack(spacing: 5) {
            headerView
            colorPickerView
            
            // Vehicle display - compact spacing
            if viewModel.currentProblem != nil {
                // When showing problem, make vehicle tiny at top
                VStack(spacing: 5) {
                    HStack(spacing: 4) {
                        Text("👆")
                            .font(.system(size: 12))
                        Text("Tap part")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.orange.opacity(0.8))
                            .shadow(color: .orange.opacity(0.4), radius: 4, x: 0, y: 2)
                    )
                    
                    if selectedVehicle == .rocket {
                        RocketView(viewModel: viewModel, isLaunching: viewModel.isLaunching, interactive: false)
                            .frame(width: 80, height: 130)
                    } else {
                        CarView(viewModel: viewModel, isLaunching: viewModel.isLaunching, interactive: false)
                            .frame(width: 100, height: 100)
                    }
                }
                
                // Problem takes most of the space
                ProblemView(viewModel: viewModel)
                    .frame(maxHeight: .infinity)
            } else {
                // No problem - show vehicle normal size
                VStack(spacing: 8) {
                    let allUnlocked = selectedVehicle == .rocket ? viewModel.allPartsUnlocked() : viewModel.allCarPartsUnlocked()
                    
                    if !allUnlocked {
                        HStack(spacing: 6) {
                            Text("👆")
                                .font(.title2)
                            Text("Tap a \(selectedVehicle == .rocket ? "rocket" : "car") part to unlock it!")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.orange, Color.red.opacity(0.8)]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: .orange.opacity(0.5), radius: 8, x: 0, y: 4)
                        )
                    }
                    
                    Spacer()
                    
                    ZStack {
                        if selectedVehicle == .rocket {
                            RocketView(viewModel: viewModel, isLaunching: viewModel.isLaunching, interactive: true)
                                .frame(width: 180, height: 290)
                        } else {
                            CarView(viewModel: viewModel, isLaunching: viewModel.isLaunching, interactive: true)
                                .frame(width: 200, height: 200)
                        }
                        
                        // Countdown overlay
                        if showCountdown {
                            Text("\(countdown)")
                                .font(.system(size: 100, weight: .bold))
                                .foregroundColor(.yellow)
                                .shadow(color: .black, radius: 5)
                        }
                    }
                    
                    Spacer()
                    bottomContentView
                }
            }
        }
    }
    
    private var headerView: some View {
        HStack(spacing: 15) {
            Button(action: { showGarage = true }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue.opacity(0.8), Color.cyan.opacity(0.6)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                        .shadow(color: .blue.opacity(0.5), radius: 8, x: 0, y: 4)
                    
                    Image(systemName: "building.2.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                }
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text("🚀")
                    .font(.title2)
                Text("Rocket Builder")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Button(action: { viewModel.resetGame() }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.orange.opacity(0.8), Color.red.opacity(0.6)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                        .shadow(color: .orange.opacity(0.5), radius: 8, x: 0, y: 4)
                    
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.1))
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                )
        )
        .padding(.horizontal, 10)
    }
    
    private var colorPickerView: some View {
        Group {
            if !viewModel.allPartsUnlocked() {
                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        Text("🎨")
                            .font(.title3)
                        Text("Choose Color")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    HStack(spacing: 12) {
                        ForEach([Color.red, Color.blue, Color.green, Color.purple, Color.orange, Color.pink], id: \.self) { color in
                            colorButton(for: color)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.1))
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                        )
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                )
                .padding(.horizontal, 10)
            }
        }
    }
    
    private var colorButtons: some View {
        HStack(spacing: 10) {
            ForEach([Color.red, Color.blue, Color.green, Color.purple, Color.orange, Color.pink], id: \.self) { color in
                colorButton(for: color)
            }
        }
    }
    
    private func colorButton(for color: Color) -> some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [color, color.opacity(0.7)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 40, height: 40)
                .shadow(color: color.opacity(0.5), radius: 5, x: 0, y: 3)
            
            if viewModel.selectedColor == color {
                Circle()
                    .stroke(Color.white, lineWidth: 3)
                    .frame(width: 46, height: 46)
                
                Circle()
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.yellow, Color.orange]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 3
                    )
                    .frame(width: 52, height: 52)
            }
        }
        .scaleEffect(viewModel.selectedColor == color ? 1.1 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: viewModel.selectedColor)
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                viewModel.selectedColor = color
            }
        }
    }
    
    private var bottomContentView: some View {
        Group {
            let allUnlocked = selectedVehicle == .rocket ? viewModel.allPartsUnlocked() : viewModel.allCarPartsUnlocked()
            
            if !allUnlocked {
                // Show progress
                progressView
                    .padding(.bottom, 10)
            } else if !viewModel.isLaunching {
                launchButton
            }
        }
    }
    
    private var progressView: some View {
        let parts = selectedVehicle == .rocket ? RocketPart.allCases.count : CarPart.allCases.count
        let unlocked = selectedVehicle == .rocket ? viewModel.unlockedParts.count : viewModel.unlockedCarParts.count
        
        return HStack(spacing: 12) {
            Text(selectedVehicle == .rocket ? "🚀" : "🏎️")
                .font(.title3)
            
            HStack(spacing: 6) {
                ForEach(0..<parts, id: \.self) { index in
                    ZStack {
                        Circle()
                            .fill(
                                index < unlocked ?
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.green, Color.green.opacity(0.7)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ) :
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.2)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 28, height: 28)
                            .shadow(
                                color: index < unlocked ? .green.opacity(0.5) : .clear,
                                radius: 4,
                                x: 0,
                                y: 2
                            )
                        
                        Text(index < unlocked ? "✓" : "")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            
            Text("\(unlocked)/\(parts)")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                )
                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
        )
    }
    
    private var launchButton: some View {
        Button(action: {
            startCountdown()
        }) {
            HStack(spacing: 12) {
                Text(selectedVehicle == .rocket ? "🚀" : "🏁")
                    .font(.system(size: 36))
                Text(selectedVehicle == .rocket ? "Launch Rocket!" : "Race Car!")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.2, green: 0.8, blue: 0.3),
                                Color(red: 0.1, green: 0.6, blue: 0.9)
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: .green.opacity(0.6), radius: 15, x: 0, y: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
            )
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }
    
    private func startCountdown() {
        showCountdown = true
        countdown = 3
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            countdown -= 1
            if countdown == 0 {
                timer.invalidate()
                showCountdown = false
                viewModel.launchRocket()
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
