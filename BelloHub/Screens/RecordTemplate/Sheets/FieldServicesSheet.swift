//
//  FieldServicesSheet.swift
//  BelloHub
//

import SwiftUI

/// "Aparece em" (board 8Q): which services ask a visit field, one switch each, with every service on top. Her services
/// are grouped by category (D182), and a category with two or more services has "All of <category>" first, so a field
/// for every Face service is one tap.
struct FieldServicesSheet: View {
    let services: [Service]
    let onSave: ([UUID]) -> Void
    @State private var choice: FieldServicesChoice
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(services: [Service], selected: [UUID], onSave: @escaping ([UUID]) -> Void) {
        self.services = services
        self.onSave = onSave
        _choice = State(initialValue: FieldServicesChoice(services: services.map(\.id), selected: selected))
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    row(
                        LocalizedStringResource("recordTemplate.services.all").resolved(in: locale),
                        identifier: "recordTemplate.services.all",
                        isOn: Binding(get: { choice.isEvery }, set: { choice.setEvery($0) })
                    )
                } footer: {
                    Text(choice.isValid ? "recordField.services.footer" : "recordField.services.none")
                        .font(Typography.footnote)
                        .foregroundStyle(choice.isValid ? Palette.ink2 : Palette.coralText)
                        .accessibilityIdentifier("recordTemplate.services.footer")
                }
                ForEach(blocks) { block in blockSection(block) }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Palette.bg)
            .navigationTitle(Text("recordTemplate.services.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() }
                        .accessibilityIdentifier("recordTemplate.services.cancel")
                        .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    SheetConfirmButton(
                        title: Text("common.done"), busyTitle: Text("common.done"), isEnabled: choice.isValid,
                        identifier: "recordTemplate.services.save", action: save
                    )
                }
            }
        }
    }

    private var blocks: [ServiceCategoryBlock] {
        ServiceCategoryBlocks.blocks(of: services.filter { !$0.isPackage }, order: nil)
    }

    private func blockSection(_ block: ServiceCategoryBlock) -> some View {
        let ids = block.services.map(\.id)
        return Section {
            if let name = block.categoryName, block.services.count > 1, blocks.count > 1 {
                row(
                    LocalizedStringResource("recordTemplate.services.allOf", defaultValue: "All of \(name)")
                        .resolved(in: locale),
                    identifier: "recordTemplate.services.allOf.\(block.id)",
                    isOn: Binding(
                        get: { ids.allSatisfy(choice.isOn) },
                        set: { isOn in ids.forEach { choice.set($0, on: isOn) } }
                    )
                )
            }
            ForEach(block.services) { service in
                row(
                    service.name, subtitle: service.isActive ? nil : "services.badge.inactive",
                    identifier: "recordTemplate.services.\(service.id.uuidString)",
                    isOn: Binding(get: { choice.isOn(service.id) }, set: { choice.set(service.id, on: $0) })
                )
            }
        } header: {
            if blocks.count > 1, let name = block.categoryName {
                SectionHeader(title: Text(verbatim: name), placement: .inline)
            }
        }
    }

    /// `subtitle`: a switched-off service the field is set for (FT-03) says so, so she knows why it is here.
    private func row(
        _ title: String, subtitle: LocalizedStringResource? = nil, identifier: String, isOn: Binding<Bool>
    ) -> some View {
        ToggleRow(title: title, subtitle: subtitle?.resolved(in: locale), isOn: isOn, identifier: identifier)
            .listRowBackground(Palette.surface)
            .listRowInsets(EdgeInsets())
    }

    private func save() {
        onSave(choice.stored)
        dismiss()
    }
}
