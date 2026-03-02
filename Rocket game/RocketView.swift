import SwiftUI

struct RocketView: View {
    @ObservedObject var viewModel: GameViewModel
    let isLaunching: Bool
    let interactive: Bool // Whether parts can be tapped
    @State private var fireIntensity: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 0) {
            // Nose Cone (top triangle)
            rocketPart(.noseCone, width: 100, height: 80)
            
            // Window (circular)
            rocketPart(.window, width: 50, height: 50)
                .padding(.vertical, 5)
            
            // Body (main rectangle)
            rocketPart(.body, width: 100, height: 140)
            
            // Fins (side triangles)
            ZStack {
                HStack(spacing: 0) {
                    rocketPart(.fins, width: 40, height: 60, isFin: true, isLeft: true)
                    Spacer().frame(width: 100)
                    rocketPart(.fins, width: 40, height: 60, isFin: true, isLeft: false)
                }
            }
            .frame(height: 60)
            
            // Fire (flames at bottom) - animated when launching
            if isLaunching {
                VStack(spacing: -15) {
                    Text("🔥")
                        .font(.system(size: 50 * fireIntensity))
                    Text("🔥")
                        .font(.system(size: 40 * fireIntensity))
                    Text("🔥")
                        .font(.system(size: 35 * fireIntensity))
                }
                .transition(.scale)
            } else {
                rocketPart(.fire, width: 80, height: 80, isFire: true)
            }
        }
        .offset(x: isLaunching ? 150 : 0, y: isLaunching ? -900 : 0)
        .rotationEffect(.degrees(isLaunching ? 20 : 0))
        .animation(.easeInOut(duration: 3.0), value: isLaunching)
        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
        .onChange(of: isLaunching) { launching in
            if launching {
                // Animate fire intensity
                withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                    fireIntensity = 1.3
                }
            } else {
                fireIntensity = 1.0
            }
        }
    }
    
    private func rocketPart(_ part: RocketPart, width: CGFloat, height: CGFloat, isFin: Bool = false, isLeft: Bool = false, isFire: Bool = false) -> some View {
        let isUnlocked = viewModel.isPartUnlocked(part)
        let partColor = isUnlocked ? viewModel.getPartColor(part) : .gray
        
        return Group {
            if isFire {
                fireView(isUnlocked: isUnlocked)
                    .frame(width: width, height: height)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if interactive && !isUnlocked {
                            viewModel.startProblem(for: part)
                        }
                    }
            } else {
                RocketPartView(
                    part: part,
                    isUnlocked: isUnlocked,
                    color: partColor,
                    shape: shapeForPart(part, isFin: isFin, isLeft: isLeft)
                )
                .frame(width: width, height: height)
                .contentShape(Rectangle())
                .onTapGesture {
                    if interactive && !isUnlocked {
                        viewModel.startProblem(for: part)
                    }
                }
            }
        }
    }
    
    private func fireView(isUnlocked: Bool) -> some View {
        ZStack {
            if !isUnlocked {
                // Show lock icon when not unlocked
                VStack(spacing: -10) {
                    Text("🔥")
                        .font(.system(size: 40))
                        .opacity(0.2)
                    Text("🔥")
                        .font(.system(size: 30))
                        .opacity(0.2)
                }
                
                Image(systemName: "lock.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 30, height: 30)
                    .foregroundColor(.gray)
            } else {
                VStack(spacing: -10) {
                    Text("🔥")
                        .font(.system(size: 40))
                    Text("🔥")
                        .font(.system(size: 30))
                }
            }
        }
    }
    
    private func shapeForPart(_ part: RocketPart, isFin: Bool, isLeft: Bool) -> RocketShape {
        switch part {
        case .noseCone:
            return .triangle
        case .window:
            return .circle
        case .body:
            return .rectangle
        case .fins:
            return isLeft ? .leftFin : .rightFin
        case .fire:
            return .flame
        }
    }
}

enum RocketShape {
    case triangle, circle, rectangle, leftFin, rightFin, flame
}

struct RocketPartView: View {
    let part: RocketPart
    let isUnlocked: Bool
    let color: Color
    let shape: RocketShape
    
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
                    .frame(width: 30, height: 30)
                    .foregroundColor(.gray)
            }
        }
    }
    
    @ViewBuilder
    private var shapeView: some View {
        switch shape {
        case .triangle:
            Triangle()
        case .circle:
            Circle()
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: 3)
                )
        case .rectangle:
            RoundedRectangle(cornerRadius: 10)
        case .leftFin:
            LeftFin()
        case .rightFin:
            RightFin()
        case .flame:
            VStack(spacing: -10) {
                Text("🔥")
                    .font(.system(size: 40))
                Text("🔥")
                    .font(.system(size: 30))
            }
        }
    }
}

// Custom shapes for rocket parts
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct LeftFin: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct RightFin: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
