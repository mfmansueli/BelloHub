//
//  ServicesLinksSection.swift
//  BelloHub
//

import SwiftUI

/// The last section of the Services list (6.1): the screens about what she offers besides services.
struct ServicesLinksSection: View {
    let viewModel: ServicesViewModel

    /// Her categories (order and names), once she has a service; then add-ons and products. Each is a row of the
    /// list with its own link: two links inside one row would both fire on a tap.
    var body: some View {
        Section {
            if !viewModel.services.isEmpty {
                NavigationLink { ServiceCategoriesView(viewModel: viewModel) } label: {
                    linkRow(
                        icon: .tag, title: Text("services.link.categories"),
                        subtitle: Text("services.link.categories.order")
                    )
                }
                .listRowBackground(Palette.surface)
                .accessibilityIdentifier("services.categoriesLink")
            }
            NavigationLink { AddOnsView() } label: {
                linkRow(
                    icon: .sparkle, title: Text("services.link.addOns"), subtitle: Text("services.link.addOns.subtitle")
                )
            }
            .listRowBackground(Palette.surface)
            .accessibilityIdentifier("services.addOnsLink")
            NavigationLink(value: MoreRoute.products) {
                linkRow(
                    icon: .box, title: Text("services.link.products"), subtitle: Text("services.link.products.subtitle")
                )
            }
            .listRowBackground(Palette.surface)
            .accessibilityIdentifier("services.productsLink")
        }
    }

    /// The label of one of the link rows. The list draws the chevron of a link itself.
    private func linkRow(icon: Icon, title: Text, subtitle: Text) -> some View {
        HStack(spacing: Spacing.row) {
            IconTile(icon: icon, area: .rest)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                title.font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                subtitle.font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Spacing.xs)
        .frame(minHeight: 64)
        .accessibilityElement(children: .combine)
    }
}
