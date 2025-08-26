import SwiftUI

/// Side toolbar with guide toggles and drill selector
struct SideToolbarView: View {
    @ObservedObject var viewModel: CameraViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // Guide toggles
            ForEach(CompositionGuide.allCases) { guide in
                Button(action: {
                    viewModel.toggleGuide(guide)
                }) {
                    Image(systemName: guide.iconName)
                        .font(.system(size: 22))
                        .foregroundColor(viewModel.selectedGuides.contains(guide) ? .teal : .white)
                        .frame(width: 44, height: 44)
                        .background(
                            Color.black.opacity(viewModel.selectedGuides.contains(guide) ? 0.8 : 0.5)
                        )
                        .clipShape(Circle())
                }
            }
            
            Divider()
                .background(Color.white.opacity(0.3))
                .frame(width: 30)
            
            // Drill button
            Button(action: {
                viewModel.showDrillPicker = true
            }) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 22))
                    .foregroundColor(viewModel.currentDrill != nil ? .teal : .white)
                    .frame(width: 44, height: 44)
                    .background(
                        Color.black.opacity(viewModel.currentDrill != nil ? 0.8 : 0.5)
                    )
                    .clipShape(Circle())
            }
        }
        .padding(.trailing, 16)
    }
}