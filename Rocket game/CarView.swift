import SwiftUI

struct CarView: View {
    @ObservedObject var viewModel: GameViewModel
    let isLaunching: Bool
    let interactive: Bool
    @State private var exhaustIntensity: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 0) {
            // Roof (top)
            carPart(.roof, width: 80, height: 40)
            
            // Windshield
            carPart(.windshield, width: 70, height: 30)
            
            // Body (main)
            carPart(.body, width: 140, height: 80)
            
            // Wheels (bottom)
            HStack(spacing: 60) {
                carPart(.wheels, width: 40, height: 40, isWheel: true)
                carPart(.wheels, width: 40, height: 40, isWheel: true)
            }
            .offset(y: -20)
            
            // Exhaust (smoke when racing)
            if isLaunching {
                HStack(spacing: -10) {
                    Text("💨")
                        .font(.system(size: 30 * exhaustIntensity))
                    Text("💨")
                        .font(.system(size: 25 * exhaustIntensity))
                    Text("💨")
                        .font(.system(size: 20 * exhaustIntensity))
                }
                .offset(x: -80, y: -40)
                .transition(.scale)
            } else {
                carPart(.exhaust, width: 30, height: 20, isExhaust: true)
                    .offset(x: -55, y: -60)
            }
        }
        .offset(x: isLaunching ? 600 : 0, y: 0)
        .animation(.easeInOut(duration: 3.0), value: isLaunching)
        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
        .onChange(of: isLaunching) { launching in
            if launching {
                withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                    exhaustIntensity = 1.3
                }
            } else {
                exhaustIntensity = 1.0
            }
        }
    }
    
    private func carPart(_ part: CarPart, width: CGFloat, height: CGFloat, isWheel: Bool = false, isExhaust: Bool = false) -> some View {
        let isUnlocked = viewModel.isCarPartUnlocked(part)
        let partColor = isUnlocked ? viewModel.getCarPartColor(part) : .gray
        
        return Group {
            if isExhaust {
                exhaustView(isUnlocked: isUnlocked)
                    .frame(width: width, height: height)
            } else {
                CarPartView(
                    part: part,
                    isUnlocked: isUnlocked,
                    color: partColor,
                    shape: shapeForPart(part, isWheel: isWheel)
                )
                .frame(width: width, height: height)
                .contentShape(Rectangle())
                .onTapGesture {
                    if interactive && !isUnlocked {
                        viewModel.startCarProblem(for: part)
                    }
                }
            }
        }
    }
    
    private func exhaustView(isUnlocked: Bool) -> some View {
        ZStack {
            if !isUnlocked {
                Text("💨")
                    .font(.system(size: 20))
                    .opacity(0.2)
                
                Image(systemName: "lock.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 15, height: 15)
                    .foregroundColor(.gray)
            } else {
                Text("💨")
                    .font(.system(size: 20))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if interactive && !isUnlocked {
                viewModel.startCarProblem(for: .exhaust)
            }
        }
    }
    
    private func shapeForPart(_ part: CarPart, isWheel: Bool) -> CarShape {
        switch part {
        case .roof:
            return .roof
        case .windshield:
            return .windshield
        case .body:
            return .rectangle
        case .wheels:
            return .circle
        case .exhaust:
            return .exhaust
        }
    }
}

enum CarShape {
    case roof, windshield, rectangle, circle, exhaust
}

struct CarPartView: View {
    let part: CarPart
    let isUnlocked: Bool
    let color: Color
    let shape: CarShape
    
    var body: some View {
        if isUnlocked {
            shapeView
                .foregroundColor(color)
        } else {
            ZStack {
                shapeView
                    .foregroundColor(.gray)
                    .opacity(0.2)
                Image(systemName: "lock.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 20, height: 20)
                    .foregroundColor(.gray)
            }
        }
    }
    
    @ViewBuilder
    private var shapeView: some View {
        switch shape {
        case .roof:
            CarRoof()
        case .windshield:
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.cyan.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white, lineWidth: 2)
                )
        case .rectangle:
            RoundedRectangle(cornerRadius: 10)
        case .circle:
            Circle()
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: 2)
                )
        case .exhaust:
            Text("💨")
                .font(.system(size: 20))
        }
    }
}

// Custom shape for car roof
struct CarRoof: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 10, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + 10))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + 10),
            control: CGPoint(x: rect.midX, y: rect.minY - 5)
        )
        path.addLine(to: CGPoint(x: rect.maxX - 10, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
