//
//  RecordTemplateContentView+Sections.swift
//  BelloHub
//

import SwiftUI

// MARK: - Ficha do cliente

extension RecordTemplateContentView {
    /// "Campos da ficha": what she keeps about each person, kept up to date on the client's record (D130).
    func clientFieldsSection(for profession: ProfessionID) -> some View {
        let fields = viewModel.clientFields(for: profession)
        return Section {
            ForEach(Array(fields.enumerated()), id: \.element.id) { index, field in
                fieldRow(field)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteAction(field) }
                    .reorderActions(
                        index: index, count: fields.count, move: { viewModel.moveFields(fields, from: $0, to: $1) },
                        rowActions: { deleteAction(field, place: .menu) }
                    )
            }
            .onMove { viewModel.moveFields(fields, from: $0, to: $1) }
            .onDelete { offsets in pendingDeletion = offsets.first.map { fields[$0] } }
            if viewModel.canAddField(for: profession, place: .client) { addFieldRow(place: .client) }
        } header: {
            sectionTitle("recordTemplate.section.clientFields")
        } footer: {
            if !viewModel.canAddField(for: profession, place: .client) {
                Text("recordTemplate.limit").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    /// "Antes do primeiro atendimento": what a new client is asked for before her first visit.
    func intakeSection(for profession: ProfessionID) -> some View {
        Section {
            ForEach(IntakeItem.allCases) { item in
                ToggleRow(
                    title: String(localized: item.title.localized(in: locale)),
                    subtitle: String(localized: item.hint.localized(in: locale)),
                    isOn: Binding(
                        get: { viewModel.isIntakeOn(item, for: profession) },
                        set: { viewModel.setIntake(item, on: $0) }
                    ),
                    identifier: "recordTemplate.intake.\(item.rawValue)"
                )
                .listRowBackground(Palette.surface)
                .listRowInsets(EdgeInsets())
            }
        } header: {
            sectionTitle("onb.record.intake")
        }
    }
}

// MARK: - Atendimento

extension RecordTemplateContentView {
    /// "Em uso": what every visit asks, in the form's order.
    func inUseSection(for profession: ProfessionID) -> some View {
        let fields = viewModel.fieldsInUse(for: profession)
        return Section {
            ForEach(Array(fields.enumerated()), id: \.element.id) { index, field in
                fieldRow(field)
                    .swipeActions(edge: .leading) { switchAction(field) }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteAction(field) }
                    .reorderActions(
                        index: index, count: fields.count, move: { viewModel.moveFields(fields, from: $0, to: $1) },
                        rowActions: {
                            switchAction(field)
                            deleteAction(field, place: .menu)
                        }
                    )
            }
            .onMove { viewModel.moveFields(fields, from: $0, to: $1) }
            if viewModel.canAddField(for: profession) { addFieldRow(place: .visit) }
        } header: {
            sectionTitle("recordTemplate.section.inUse")
        } footer: {
            if !viewModel.canAddField(for: profession) {
                Text("recordTemplate.limit").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    /// "Desligados": fields no visit asks now; switching one off keeps what records hold.
    @ViewBuilder
    func switchedOffSection(for profession: ProfessionID) -> some View {
        let fields = viewModel.switchedOffFields(for: profession)
        if !fields.isEmpty {
            Section {
                ForEach(fields) { field in
                    fieldRow(field)
                        .swipeActions(edge: .leading) { switchAction(field) }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteAction(field) }
                        .contextMenu {
                            switchAction(field)
                            deleteAction(field, place: .menu)
                        }
                }
            } header: {
                sectionTitle("recordTemplate.section.off")
            } footer: {
                Text("recordTemplate.offNote").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    /// "Desligar" or "Ligar": the quick way, without opening the field.
    func switchAction(_ field: RecordFieldSetting) -> some View {
        Button { viewModel.setField(field.key, on: !field.isOn) } label: {
            Label {
                Text(field.isOn ? "recordTemplate.switchOff" : "recordTemplate.switchOn")
            } icon: {
                Image(icon: field.isOn ? .moon : .bolt)
            }
        }
        .tint(SwipePalette.neutral)
        .accessibilityIdentifier("recordTemplate.switchAction.\(field.key)")
    }
}
