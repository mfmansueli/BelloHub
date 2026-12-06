//
//  DebugRouteView.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// `-uiRoute <name>`: the one screen a UI test asked for, instead of the tab bar. Each feature keeps its own routes;
/// this only picks the feature. DEBUG only; it never ships.
struct DebugRouteView: View {
    let route: String

    var body: some View {
        switch route {
        case "appointments": AppointmentDebugRoute()
        case "formImport": FormImportDebugRoute()
        default: HealthDebugRoute(route: route)
        }
    }
}
#endif
