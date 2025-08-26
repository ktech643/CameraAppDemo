import SwiftUI

/// Sheet view for selecting focal length
struct FocalLengthPickerView: View {
    @Binding var selectedFocalLength: FocalLength
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Select Focal Length")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.top)
                
                Text("Simulates different field of view by cropping")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
                
                ForEach(FocalLength.allCases) { focalLength in
                    Button(action: {
                        selectedFocalLength = focalLength
                        isPresented = false
                    }) {
                        HStack {
                            Image(systemName: "camera.aperture")
                                .font(.system(size: 30))
                                .frame(width: 50)
                            
                            VStack(alignment: .leading) {
                                Text(focalLength.displayName)
                                    .font(.title2)
                                
                                Text(fieldOfViewDescription(for: focalLength))
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            
                            Spacer()
                            
                            if selectedFocalLength == focalLength {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.teal)
                            }
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedFocalLength == focalLength ? Color.teal.opacity(0.2) : Color.white.opacity(0.1))
                        )
                    }
                }
                
                Spacer()
            }
            .padding()
            .background(Color.black)
            .navigationBarHidden(true)
        }
        .preferredColorScheme(.dark)
    }
    
    private func fieldOfViewDescription(for focalLength: FocalLength) -> String {
        switch focalLength {
        case .twentyFour:
            return "Wide angle - Great for landscapes"
        case .thirtyFive:
            return "Standard wide - Versatile focal length"
        case .fifty:
            return "Normal - Natural perspective"
        case .eightyFive:
            return "Short telephoto - Perfect for portraits"
        }
    }
}