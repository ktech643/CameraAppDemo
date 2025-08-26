import SwiftUI

/// Sheet view for selecting practice drills
struct DrillPickerView: View {
    @ObservedObject var viewModel: CameraViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(PracticeDrill.drills) { drill in
                        DrillCard(drill: drill) {
                            viewModel.selectDrill(drill)
                        }
                    }
                }
                .padding()
            }
            .background(Color.black)
            .navigationTitle("Practice Drills")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.teal)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

/// Individual drill card
struct DrillCard: View {
    let drill: PracticeDrill
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(drill.title)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    if let guide = drill.recommendedGuide {
                        Image(systemName: guide.iconName)
                            .foregroundColor(.teal)
                    }
                }
                
                Text(drill.instruction)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.teal.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}