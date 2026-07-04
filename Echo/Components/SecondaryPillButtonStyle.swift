import SwiftUI

struct SecondaryPillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .labelStyle(.titleAndIcon)
            .foregroundStyle(Color.echoText)
            .frame(minWidth: 76)
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(Color.white)
            .clipShape(Capsule())
            .overlay {
                Capsule()
                    .stroke(Color.black.opacity(0.08))
            }
            .opacity(configuration.isPressed ? 0.72 : 1)
    }
}
