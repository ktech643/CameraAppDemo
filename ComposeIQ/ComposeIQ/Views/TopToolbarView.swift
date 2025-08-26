import SwiftUI

/// Top toolbar with flash and overlay toggle
struct TopToolbarView: View {
    @ObservedObject var viewModel: CameraViewModel
    
    var body: some View {
        HStack {
            // Flash toggle
            Button(action: {
                viewModel.toggleFlash()
            }) {
                Image(systemName: viewModel.cameraService.flashMode == .on ? "bolt.fill" : "bolt.slash.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            // Guide overlay toggle
            Button(action: {
                viewModel.showGuideOverlay.toggle()
            }) {
                Image(systemName: viewModel.showGuideOverlay ? "eye" : "eye.slash")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal)
        .padding(.top, 50)
    }
}