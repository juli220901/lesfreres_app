//
//  RegistrationSuccessView.swift
//  Lesfreres
//

import SwiftUI

struct RegistrationSuccessView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: DesignTokens.paddingLarge) {
            Spacer()
            
            Image(systemName: "envelope.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)
            
            Text("Registrierung erfolgreich!")
                .font(.title.bold())
                .multilineTextAlignment(.center)
            
            VStack(spacing: DesignTokens.paddingSmall) {
                Text("Wir haben Ihnen einen Bestätigungslink per E-Mail gesendet.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                
                Text("Bitte überprüfen Sie Ihr Postfach und klicken Sie auf den Link, um Ihr Konto zu aktivieren.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                
                Text("Hinweis: Bitte sehen Sie auch in Ihrem Spam-Ordner nach.")
                    .font(.footnote.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.orange)
                    .padding(.top, DesignTokens.paddingSmall)
            }
            .padding(.horizontal)
            
            Spacer()
            
            Button {
                dismiss()
            } label: {
                Text("Zurück zum Login")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal)
            .padding(.bottom, DesignTokens.paddingLarge)
        }
    }
}

#Preview {
    RegistrationSuccessView()
}
