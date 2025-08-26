import SwiftUI

struct CameraView: View {
    @StateObject private var viewModel = CameraViewModel()
    @State private var showAspectRatioPicker = false
    @State private var showFocalLengthPicker = false
    
    var body: some View {
        ZStack {
            // Camera preview
            CameraPreviewView(cameraService: viewModel.cameraService)
                .aspectRatio(viewModel.selectedAspectRatio.ratio, contentMode: .fit)
                .clipShape(Rectangle())
                .overlay(
                    // Composition guides overlay
                    CompositionGuidesView(
                        guides: viewModel.selectedGuides,
                        aspectRatio: viewModel.selectedAspectRatio,
                        focalLength: viewModel.selectedFocalLength,
                        showOverlay: viewModel.showGuideOverlay
                    )
                    .allowsHitTesting(false)
                )
            
            // Letterbox effect for aspect ratio
            GeometryReader { geometry in
                AspectRatioMaskView(
                    aspectRatio: viewModel.selectedAspectRatio,
                    geometry: geometry
                )
                .allowsHitTesting(false)
            }
            
            // UI Controls
            VStack {
                // Top toolbar
                TopToolbarView(viewModel: viewModel)
                
                Spacer()
                
                // Current drill info
                if let drill = viewModel.currentDrill {
                    DrillInfoView(drill: drill) {
                        viewModel.clearDrill()
                    }
                    .padding(.horizontal)
                }
                
                // Bottom toolbar
                BottomToolbarView(
                    viewModel: viewModel,
                    showAspectRatioPicker: $showAspectRatioPicker,
                    showFocalLengthPicker: $showFocalLengthPicker
                )
            }
            
            // Side toolbar
            HStack {
                Spacer()
                SideToolbarView(viewModel: viewModel)
            }
        }
        .background(Color.black)
        .sheet(isPresented: $viewModel.showDrillPicker) {
            DrillPickerView(viewModel: viewModel)
        }
        .sheet(isPresented: $showAspectRatioPicker) {
            AspectRatioPickerView(
                selectedRatio: $viewModel.selectedAspectRatio,
                isPresented: $showAspectRatioPicker
            )
        }
        .sheet(isPresented: $showFocalLengthPicker) {
            FocalLengthPickerView(
                selectedFocalLength: $viewModel.selectedFocalLength,
                isPresented: $showFocalLengthPicker
            )
        }
        .fullScreenCover(isPresented: $viewModel.showingCapturedImage) {
            if let image = viewModel.capturedImage {
                CapturedImageView(
                    image: image,
                    viewModel: viewModel
                )
            }
        }
        .overlay(
            // Save message overlay
            Group {
                if let message = viewModel.saveMessage {
                    Text(message)
                        .padding()
                        .background(Color.black.opacity(0.8))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .transition(.opacity)
                }
            }
        )
        .onAppear {
            viewModel.cameraService.startSession()
        }
        .onDisappear {
            viewModel.cameraService.stopSession()
        }
    }
}