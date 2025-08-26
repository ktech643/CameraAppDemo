import SwiftUI

/// Overlay view that draws composition guides
struct CompositionGuidesView: View {
    let guides: Set<CompositionGuide>
    let aspectRatio: AspectRatio
    let focalLength: FocalLength
    let showOverlay: Bool
    
    var body: some View {
        GeometryReader { geometry in
            if showOverlay {
                ForEach(Array(guides), id: \.self) { guide in
                    guideOverlay(for: guide, in: geometry)
                }
            }
        }
    }
    
    @ViewBuilder
    private func guideOverlay(for guide: CompositionGuide, in geometry: GeometryProxy) -> some View {
        switch guide {
        case .ruleOfThirds:
            RuleOfThirdsOverlay(size: geometry.size)
        case .centerCross:
            CenterCrossOverlay(size: geometry.size)
        case .goldenRatio:
            GoldenRatioOverlay(size: geometry.size)
        case .diagonals:
            DiagonalsOverlay(size: geometry.size)
        }
    }
}

/// Rule of Thirds grid overlay
struct RuleOfThirdsOverlay: View {
    let size: CGSize
    
    var body: some View {
        Path { path in
            let thirdWidth = size.width / 3
            let thirdHeight = size.height / 3
            
            // Vertical lines
            path.move(to: CGPoint(x: thirdWidth, y: 0))
            path.addLine(to: CGPoint(x: thirdWidth, y: size.height))
            
            path.move(to: CGPoint(x: thirdWidth * 2, y: 0))
            path.addLine(to: CGPoint(x: thirdWidth * 2, y: size.height))
            
            // Horizontal lines
            path.move(to: CGPoint(x: 0, y: thirdHeight))
            path.addLine(to: CGPoint(x: size.width, y: thirdHeight))
            
            path.move(to: CGPoint(x: 0, y: thirdHeight * 2))
            path.addLine(to: CGPoint(x: size.width, y: thirdHeight * 2))
        }
        .stroke(Color.white.opacity(0.5), lineWidth: 1)
    }
}

/// Center cross overlay
struct CenterCrossOverlay: View {
    let size: CGSize
    
    var body: some View {
        Path { path in
            let centerX = size.width / 2
            let centerY = size.height / 2
            let crossSize: CGFloat = 30
            
            // Horizontal line
            path.move(to: CGPoint(x: centerX - crossSize, y: centerY))
            path.addLine(to: CGPoint(x: centerX + crossSize, y: centerY))
            
            // Vertical line
            path.move(to: CGPoint(x: centerX, y: centerY - crossSize))
            path.addLine(to: CGPoint(x: centerX, y: centerY + crossSize))
        }
        .stroke(Color.white.opacity(0.7), lineWidth: 2)
    }
}

/// Golden Ratio spiral overlay
struct GoldenRatioOverlay: View {
    let size: CGSize
    
    var body: some View {
        Path { path in
            // Simplified golden ratio grid (phi grid)
            let phi: CGFloat = 1.618
            let verticalDivision = size.width / (1 + phi)
            let horizontalDivision = size.height / (1 + phi)
            
            // Vertical lines
            path.move(to: CGPoint(x: verticalDivision, y: 0))
            path.addLine(to: CGPoint(x: verticalDivision, y: size.height))
            
            path.move(to: CGPoint(x: size.width - verticalDivision, y: 0))
            path.addLine(to: CGPoint(x: size.width - verticalDivision, y: size.height))
            
            // Horizontal lines
            path.move(to: CGPoint(x: 0, y: horizontalDivision))
            path.addLine(to: CGPoint(x: size.width, y: horizontalDivision))
            
            path.move(to: CGPoint(x: 0, y: size.height - horizontalDivision))
            path.addLine(to: CGPoint(x: size.width, y: size.height - horizontalDivision))
            
            // Simplified spiral (quarter circles)
            let spiralCenter = CGPoint(x: size.width - verticalDivision, y: horizontalDivision)
            path.addArc(center: spiralCenter, 
                       radius: verticalDivision,
                       startAngle: .degrees(180),
                       endAngle: .degrees(270),
                       clockwise: false)
        }
        .stroke(Color.white.opacity(0.5), lineWidth: 1)
    }
}

/// Diagonal lines overlay
struct DiagonalsOverlay: View {
    let size: CGSize
    
    var body: some View {
        Path { path in
            // Main diagonals
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: size.width, y: size.height))
            
            path.move(to: CGPoint(x: size.width, y: 0))
            path.addLine(to: CGPoint(x: 0, y: size.height))
        }
        .stroke(Color.white.opacity(0.4), lineWidth: 1)
    }
}