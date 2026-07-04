import SwiftUI

struct VoiceWaveformView: View {
    var isRecording: Bool

    private let barHeights: [CGFloat] = [
        20, 34, 28, 48, 64, 38, 26, 22, 18, 25, 31, 42,
        58, 82, 112, 70, 45, 38, 32, 29, 40, 76, 96, 62,
        34, 24, 22, 36, 58, 70, 44
    ]

    var body: some View {
        TimelineView(.animation) { timeline in
            let phase = timeline.date.timeIntervalSinceReferenceDate

            HStack(alignment: .center, spacing: 4) {
                ForEach(barHeights.indices, id: \.self) { index in
                    let animatedHeight = height(for: index, phase: phase)

                    Capsule()
                        .fill(Color.echoPurple.gradient)
                        .frame(width: 4, height: animatedHeight)
                        .opacity(isRecording ? 1 : 0.78)
                }
            }
            .frame(maxWidth: .infinity)
            .animation(.easeInOut(duration: 0.2), value: isRecording)
        }
    }

    private func height(for index: Int, phase: TimeInterval) -> CGFloat {
        let base = barHeights[index]
        guard isRecording else { return base }

        let wave = sin(phase * 4 + Double(index) * 0.62)
        return max(12, base + CGFloat(wave) * 18)
    }
}

struct VoiceWaveformView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 24) {
            VoiceWaveformView(isRecording: false)
                .frame(height: 130)
            VoiceWaveformView(isRecording: true)
                .frame(height: 130)
        }
        .padding()
    }
}
