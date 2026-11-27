//
//  UnreadDot.swift
//  BelloHub
//

import SwiftUI

/// The 8 pt orange dot that says "new" (docs/09-MOTION.md section 3.8, `m-dot`): a ring expands out of it and fades,
/// at most twice after it appears (`UnreadPulse`), then the dot rests. Decorative: the row or label next to it says
/// what is new, so VoiceOver skips it and the information never rides on the dot alone.
struct UnreadDot: View {
    var size: CGFloat = 8
    @Environment(\.motionPolicy) private var policy
    @State private var beat = 0

    var body: some View {
        Circle()
            .fill(Palette.rose)
            .frame(width: size, height: size)
            .background {
                Circle()
                    .stroke(Palette.rose, lineWidth: 1)
                    .scaleEffect(beat.isMultiple(of: 2) ? 1 : 3)
                    .opacity(beat.isMultiple(of: 2) ? 0.6 : 0)
            }
            .accessibilityHidden(true)
            .task { await pulse() }
    }

    /// Plays the budgeted beats, one ring per beat, then stops for good: the task ends with the last one.
    private func pulse() async {
        let beats = UnreadPulse.pulses(policy: policy)
        for _ in 0..<beats {
            withAnimation(.easeOut(duration: Motion.Duration.dotPulse)) { beat += 1 }
            try? await Task.sleep(for: .seconds(Motion.Duration.dotPulse))
            guard !Task.isCancelled else { return }
            // Back to the small ring without animating, so the next beat expands again.
            var reset = Transaction()
            reset.disablesAnimations = true
            withTransaction(reset) { beat += 1 }
        }
    }
}

#Preview {
    HStack(spacing: Spacing.sm) {
        UnreadDot()
        Text(verbatim: "Next up").font(Typography.caption)
    }
    .padding()
}
