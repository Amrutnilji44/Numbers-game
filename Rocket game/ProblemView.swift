import SwiftUI

struct ProblemView: View {
    @ObservedObject var viewModel: GameViewModel
    @State private var selectedAnswer: Int?
    @State private var showFeedback = false
    @State private var isCorrect = false
    @State private var attempts = 0
    @State private var shakeAnimation = false
    @State private var celebrationScale: CGFloat = 1.0
    @State private var userInput: String = ""
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 15) {
                    // Show hint after 2 wrong attempts
                    if attempts >= 2 && !isCorrect {
                        VStack(spacing: 8) {
                            Text("💡 Hint!")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.yellow)
                            
                            if let problem = viewModel.currentProblem {
                                if problem.type == .addition {
                                    Text("Try counting: \(problem.num1) + \(problem.num2)")
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                } else if problem.type == .subtraction {
                                    Text("Start with \(problem.num1), take away \(problem.num2)")
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.orange.opacity(0.8))
                        )
                        .transition(.scale)
                    }
                    
                    // Input field or answer buttons (question is inside inputField now)
                    if attempts == 0 {
                        // First attempt - show input field with question
                        inputField
                    } else {
                        // After first wrong attempt - show question and options
                        VStack(spacing: 12) {
                            // Question
                            Text(viewModel.currentProblem?.question ?? "")
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(.white)
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.black.opacity(0.6))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.yellow, lineWidth: 2)
                                        )
                                )
                            
                            answerButtons
                        }
                    }
                    
                    if showFeedback {
                        feedbackView
                    }
                    
                    // Add spacer to ensure content is scrollable
                    Spacer()
                        .frame(height: 50)
                }
                .padding()
                .frame(minHeight: geometry.size.height)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.1))
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                )
        )
        .onAppear {
            // Auto-focus on input when problem appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isInputFocused = true
            }
        }
    }
    
    private var inputField: some View {
        VStack(spacing: 12) {
            // Question and input on same line
            HStack(spacing: 12) {
                // Question
                Text(viewModel.currentProblem?.question ?? "")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)
                
                Text("=")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)
                
                // Input field right next to question
                TextField("?", text: $userInput)
                    .keyboardType(.numberPad)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .frame(width: 90, height: 60)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.4))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.yellow, lineWidth: 2)
                            )
                    )
                    .focused($isInputFocused)
                    .scaleEffect(shakeAnimation ? 0.9 : 1.0)
                    .offset(x: shakeAnimation ? -10 : 0)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                    )
            )
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(action: {
                        submitAnswer()
                    }) {
                        HStack(spacing: 8) {
                            Text("Check")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                            Text("✓")
                                .font(.system(size: 20, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.green, .blue]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: .green.opacity(0.5), radius: 5, x: 0, y: 2)
                        )
                    }
                    .disabled(userInput.isEmpty)
                    .opacity(userInput.isEmpty ? 0.5 : 1.0)
                }
            }
        }
    }
    
    private var answerButtons: some View {
        VStack(spacing: 12) {
            Text("Pick the correct answer:")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
            
            HStack(spacing: 18) {
                ForEach(generateOptions(), id: \.self) { option in
                    Button(action: {
                        checkAnswer(option)
                    }) {
                        Text("\(option)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 85, height: 85)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [.blue, .purple]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.white, lineWidth: 2)
                                    )
                            )
                            .shadow(color: .blue.opacity(0.5), radius: 8, x: 0, y: 4)
                            .scaleEffect(shakeAnimation && !isCorrect ? 0.9 : 1.0)
                            .offset(x: shakeAnimation && !isCorrect ? -10 : 0)
                    }
                }
            }
        }
    }
    
    private var feedbackView: some View {
        VStack(spacing: 8) {
            if isCorrect {
                VStack(spacing: 10) {
                    Text("🎉")
                        .font(.system(size: 40))
                        .scaleEffect(celebrationScale)
                    Text("Amazing!")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.green)
                    Text("You're a math star! ⭐")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundColor(.white)
                }
            } else {
                Text(encouragementMessage)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)
                    .multilineTextAlignment(.center)
                Text("Try again! You can do it! 💪")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.9))
        )
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
    
    private var encouragementMessage: String {
        let messages = [
            "Oops! Not quite! 🤔",
            "Almost there! 🌟",
            "Keep trying! 🚀",
            "You're so close! 💫"
        ]
        return messages[min(attempts - 1, messages.count - 1)]
    }
    
    private func generateOptions() -> [Int] {
        guard let answer = viewModel.currentProblem?.answer else { return [] }
        var options = [answer]
        
        // Generate more realistic wrong answers for two-digit problems
        while options.count < 3 {
            let offset = Int.random(in: 1...10) * (Bool.random() ? 1 : -1)
            let option = max(0, answer + offset)
            if !options.contains(option) && option < 100 {
                options.append(option)
            }
        }
        
        return options.shuffled()
    }
    
    private func submitAnswer() {
        guard let answer = Int(userInput) else { return }
        checkAnswer(answer)
        userInput = ""
    }
    
    private func checkAnswer(_ answer: Int) {
        isCorrect = viewModel.checkAnswer(answer)
        showFeedback = true
        
        if !isCorrect {
            attempts += 1
            // Play error sound
            SoundManager.shared.playError()
            
            // Haptic feedback for wrong answer
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
            
            // Shake animation for wrong answer
            withAnimation(.default.repeatCount(3, autoreverses: true).speed(6)) {
                shakeAnimation = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                shakeAnimation = false
            }
            
            // Hide feedback after 2 seconds for wrong answers
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                showFeedback = false
                // After first wrong attempt, show options
                if attempts == 1 {
                    isInputFocused = false
                }
            }
        } else {
            // Success! Play success sound
            SoundManager.shared.playSuccess()
            
            // Haptic feedback
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            // Celebration animation
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                celebrationScale = 1.5
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    celebrationScale = 1.0
                }
            }
            
            // Play unlock sound after a brief delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                SoundManager.shared.playUnlock()
            }
            
            // Reset attempts and hide feedback after celebration
            attempts = 0
            userInput = ""
            isInputFocused = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                showFeedback = false
            }
        }
    }
}
