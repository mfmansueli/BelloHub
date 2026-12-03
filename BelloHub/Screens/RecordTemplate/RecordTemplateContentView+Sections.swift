//
//  RecordTemplateContentView+Sections.swift
//  BelloHub
//

import SwiftUI

// MARK: - Ficha do cliente

extension RecordTemplateContentView {
    /// "Seus campos": what she keeps about each person, once, on the record (D130).
    func clientFieldsSection(for profession: ProfessionID) -> some View {
        let fields = viewModel.clientFieldsInUse(for: profession)
        return Section {
            movableRows(fields)
            if viewModel.canAddField(for: profession, place: .client) { addFieldRow(place: .client) }
        } header: {
            sectionTitle("recordTemplate.section.yours")
        } footer: {
            let isFull = !viewModel.canAddField(for: profession, place: .client)
            Text(isFull ? "recordTemplate.limit" : "recordField.yours.builtIn")
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("recordTemplate.builtIn")
        }
    }

    /// Fields she can put in order, by dragging or from the menu, switch off or delete (8B, 8C, 8H).
    private func movableRows(_ fields: [RecordFieldSetting]) -> some View {
        ForEach(Array(fields.enumerated()), id: \.element.id) { index, field in
            fieldRow(field, isMovable: fields.count > 1)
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
            movableRows(fields)
            if viewModel.canAddField(for: profession) { addFieldRow(place: .visit) }
        } header: {
            sectionTitle("recordTemplate.section.inUse")
        } footer: {
            if !viewModel.canAddField(for: profession) {
                Text("recordTemplate.limit").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    /// "Desligados": fields the app does not ask now; switching one off keeps what was written (`note` says so).
    @ViewBuilder
    func switchedOffSection(_ fields: [RecordFieldSetting], note: LocalizedStringKey) -> some View {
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
                Text(note).font(Typography.footnote).foregroundStyle(Palette.ink2)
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
