import SwiftUI

/// Sheet view for selecting aspect ratio
struct AspectRatioPickerView: View {
    @Binding var selectedRatio: AspectRatio
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Select Aspect Ratio")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.top)
                
                ForEach(AspectRatio.allCases) { ratio in
                    Button(action: {
                        selectedRatio = ratio
                        isPresented = false
                    }) {
                        HStack {
                            Image(systemName: ratio.iconName)
                                .font(.system(size: 30))
                                .frame(width: 50)
                            
                            Text(ratio.rawValue)
                                .font(.title2)
                            
                            Spacer()
                            
                            if selectedRatio == ratio {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.teal)
                            }
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedRatio == ratio ? Color.teal.opacity(0.2) : Color.white.opacity(0.1))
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
}