import SwiftUI

struct PurchaseSuccessfulView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: DesignTokens.paddingLarge) {
            Image(systemName: "checkmark.circle.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundStyle(.green)
                .padding(.top, 40)
            
            Text("Herzlichen Glückwunsch!")
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text("Ihre Zahlung war erfolgreich!\nIhre Bestellung wird nun bearbeitet.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            Button(action: {
                // Go back to the root or dismiss
                // Assuming this view might be pushed or presented
                dismiss()
            }) {
                Text("Weiter einkaufen")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusButton))
            }
            .padding(.horizontal, DesignTokens.paddingLarge)
            .padding(.bottom, DesignTokens.paddingLarge)
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    PurchaseSuccessfulView()
}
