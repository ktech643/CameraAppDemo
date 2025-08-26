import SwiftUI

/// Bottom toolbar with shutter button and aspect ratio selector
struct BottomToolbarView: View {
    @ObservedObject var viewModel: CameraViewModel
    @Binding var showAspectRatioPicker: Bool
    @Binding var showFocalLengthPicker: Bool
    
    var body: some View {
        HStack(spacing: 40) {
            // Aspect ratio button
            Button(action: {
                showAspectRatioPicker = true
            }) {
                VStack(spacing: 4) {
                    Image(systemName: viewModel.selectedAspectRatio.iconName)
                        .font(.system(size: 24))
                    Text(viewModel.selectedAspectRatio.rawValue)
                        .font(.caption2)
                }
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
            }
            
            // Shutter button
            Button(action: {
                viewModel.capturePhoto()
            }) {
                ZStack {
                    Circle()
                        .stroke(Color.white, lineWidth: 3)
                        .frame(width: 70, height: 70)
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 60, height: 60)
                }
            }
            
            // Focal length button
            Button(action: {
                showFocalLengthPicker = true
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "camera.aperture")
                        .font(.system(size: 24))
                    Text(viewModel.selectedFocalLength.displayName)
                        .font(.caption2)
                }
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
            }
        }
        .padding(.bottom, 30)
    }
}