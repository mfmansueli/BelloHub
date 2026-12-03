//
//  FormLinkStepMark.swift
//  BelloHub
//

import SwiftUI

/// The small circle that leads a step of a link's history: done, waited for now, still ahead or stopped.
struct FormLinkStepMark: View {
    let mark: FormLinkStep.Mark
    @ScaledMetric(relativeTo: .callout) private var side: CGFloat = 26

    var body: some View {
        Image(icon: icon)
            .iconFont(13, weight: .semibold)
            .foregroundStyle(colors.foreground)
            .frame(width: side, height: side)
            .background(colors.background, in: Circle())
            .accessibilityHidden(true)
    }

    private var icon: Icon {
        switch mark {
        case .done: .check
        case .current, .later: .clock
        case .stopped: .close
        }
    }

    private var colors: (foreground: Color, background: Color) {
        switch mark {
        case .done: (Palette.sageText, Palette.sageWash)
        case .current: (Palette.amberText, Palette.amberBg)
        case .later, .stopped: (Palette.neutralText, Palette.neutralWash)
        }
    }
}

#if DEBUG
#Preview {
    HStack {
        ForEach([FormLinkStep.Mark.done, .current, .later, .stopped], id: \.self) { FormLinkStepMark(mark: $0) }
    }
    .padding()
    .background(Palette.bg)
}
#endif
