import SwiftUI

struct PlaceholderTabView: View {
    var title: String
    var systemImage: String
    var message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(Color.echoPurple)

            Text(title)
                .font(.title2.bold())
                .foregroundStyle(Color.echoText)

            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.secondary)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.echoBackground)
        .navigationTitle(title)
    }
}

struct PlaceholderTabView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            PlaceholderTabView(
                title: "学习",
                systemImage: "book",
                message: "收藏词汇后会在这里形成你的个人词汇本。"
            )
        }
    }
}
