import SwiftUI

/// Creates letterbox effect for different aspect ratios
struct AspectRatioMaskView: View {
    let aspectRatio: AspectRatio
    let geometry: GeometryProxy
    
    var body: some View {
        let screenRatio = geometry.size.width / geometry.size.height
        let targetRatio = aspectRatio.ratio
        
        if abs(screenRatio - targetRatio) > 0.01 {
            // Need masking
            if screenRatio > targetRatio {
                // Screen is wider - add horizontal bars
                let visibleHeight = geometry.size.width / targetRatio
                let barHeight = (geometry.size.height - visibleHeight) / 2
                
                VStack(spacing: 0) {
                    Rectangle()
                        .fill(Color.black.opacity(0.8))
                        .frame(height: barHeight)
                    
                    Spacer()
                    
                    Rectangle()
                        .fill(Color.black.opacity(0.8))
                        .frame(height: barHeight)
                }
            } else {
                // Screen is taller - add vertical bars
                let visibleWidth = geometry.size.height * targetRatio
                let barWidth = (geometry.size.width - visibleWidth) / 2
                
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(Color.black.opacity(0.8))
                        .frame(width: barWidth)
                    
                    Spacer()
                    
                    Rectangle()
                        .fill(Color.black.opacity(0.8))
                        .frame(width: barWidth)
                }
            }
        }
    }
}