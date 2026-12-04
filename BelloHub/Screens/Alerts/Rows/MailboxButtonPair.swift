//
//  MailboxButtonPair.swift
//  BelloHub
//

import SwiftUI

/// Two quiet actions of an alert card side by side, one above the other when they do not fit (large text, long
/// words in de or pt-BR).
struct MailboxButtonPair<Leading: View, Trailing: View>: View {
    @ViewBuilder var leading: Leading
    @ViewBuilder var trailing: Trailing

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.sm) {
                leading
                trailing
            }
            VStack(spacing: Spacing.sm) {
                leading
                trailing
            }
        }
    }
}
