//
//  WelcomeLoopBookingPage.swift
//  BelloHub
//

import SwiftUI

/// Her booking page on the client's phone (WB-09): the service, the day and six times; the client taps 10:00, which
/// turns chosen. Each block has a fixed height so the 10:00 sits where `WelcomeLoopGeometry.slot` says.
struct WelcomeLoopBookingPage: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            WelcomeLoopPageHeader(sample: sample, steps: 4, done: 2, scale: scale)
            line(sample.chooseTime, font: WelcomeLoopTypography.serif(scale(19)), height: 21)
                .padding(.bottom, scale(4))
            line(sample.serviceLine, font: WelcomeLoopTypography.sans(scale(10.5)), color: Palette.ink2, height: 14)
                .padding(.bottom, scale(10))
            line(sample.dayLong, font: WelcomeLoopTypography.sans(scale(11), weight: .semibold), height: 15)
                .padding(.bottom, scale(6))
            let columns = Array(repeating: GridItem(.flexible(), spacing: scale(6)), count: 3)
            LazyVGrid(columns: columns, spacing: scale(6)) {
                ForEach(sample.slots.indices, id: \.self) { index in
                    slot(sample.slots[index], isBooked: index == WelcomeLoopSample.bookedSlot)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func line(_ text: String, font: Font, color: Color = Palette.ink, height: CGFloat) -> some View {
        Text(text)
            .font(font)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(maxWidth: .infinity, minHeight: scale(height), maxHeight: scale(height), alignment: .leading)
    }

    private func slot(_ text: String, isBooked: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: scale(9), style: .continuous)
        let chosen = isBooked ? WelcomeLoopTracks.frame(.slotChosen, at: time).opacity : 0
        // The chosen chip takes the time's place rather than covering it, so the time is drawn once.
        return ZStack {
            if chosen < 1 {
                Text(text)
                    .font(WelcomeLoopTypography.sans(scale(11.5), weight: .semibold).monospacedDigit())
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, scale(8))
                    .opacity(1 - chosen)
            }
            if chosen > 0 { WelcomeLoopChosenChip(text: text, fontSize: 11.5, scale: scale).opacity(chosen) }
        }
        .frame(maxWidth: .infinity, minHeight: scale(30), maxHeight: scale(30))
        .background(Palette.surface, in: shape)
        .overlay(shape.strokeBorder(Palette.fieldBorder, lineWidth: 1))
    }
}
