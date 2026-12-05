//
//  FormsProSheet.swift
//  BelloHub
//

import SwiftUI

/// What Create, Use, Edit and Send open without a plan (D121): the one Pro screen from the forms door, which says her
/// forms are part of Pro and puts forms first among the benefits (D178). No pressure, no countdown; the close button
/// takes her back. A plan bought here closes it, and she is where she was.
struct FormsProSheet: View {
    var body: some View {
        PaywallSheet(door: .forms)
    }
}
