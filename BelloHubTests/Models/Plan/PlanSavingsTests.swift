//
//  PlanSavingsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PlanSavings and PlanProducts")
struct PlanSavingsTests {
    private static func offer(
        _ period: PlanPeriod, _ price: String, currency: String, locale: String
    ) -> PlanOffer {
        let format = Decimal.FormatStyle.Currency(code: currency).locale(Locale(identifier: locale))
        let value = Decimal(string: price) ?? 0
        return PlanOffer(period: period, displayPrice: value.formatted(format), price: value, priceFormat: format)
    }

    @Test("Europe: 12 x 14.99 - 149.99 saves 29.89, written in euros, and a month of the year is 12.50")
    func euro() {
        let monthly = Self.offer(.monthly, "14.99", currency: "EUR", locale: "pt_PT")
        let yearly = Self.offer(.yearly, "149.99", currency: "EUR", locale: "pt_PT")

        #expect(PlanSavings.annualSavings(monthlyPrice: monthly.price, yearlyPrice: yearly.price)
            == Decimal(string: "29.89"))
        #expect(PlanSavings.annualSavingsText(monthly: monthly, yearly: yearly) == yearly.formatted(29.89))
        #expect(PlanSavings.annualSavingsText(monthly: monthly, yearly: yearly)?.contains("29,89") == true)
        #expect(PlanSavings.monthlyEquivalentText(yearly: yearly).contains("12,50"))
    }

    @Test("Brazil: 12 x 39.90 - 399.90 saves R$ 78,90")
    func brazil() throws {
        let monthly = Self.offer(.monthly, "39.90", currency: "BRL", locale: "pt_BR")
        let yearly = Self.offer(.yearly, "399.90", currency: "BRL", locale: "pt_BR")

        let text = try #require(PlanSavings.annualSavingsText(monthly: monthly, yearly: yearly))
        #expect(text.contains("R$"))
        #expect(text.contains("78,90"))
    }

    @Test("United States: 12 x 9.99 - 99.99 saves $19.89")
    func dollar() {
        let monthly = Self.offer(.monthly, "9.99", currency: "USD", locale: "en_US")
        let yearly = Self.offer(.yearly, "99.99", currency: "USD", locale: "en_US")

        #expect(PlanSavings.annualSavingsText(monthly: monthly, yearly: yearly) == "$19.89")
        #expect(PlanSavings.monthlyEquivalentText(yearly: yearly) == "$8.33")
    }

    @Test("The yen has no decimals: 12 x 1,500 - 14,800 saves ¥3,200, and a month of the year is ¥1,233")
    func yen() {
        let monthly = Self.offer(.monthly, "1500", currency: "JPY", locale: "en_US")
        let yearly = Self.offer(.yearly, "14800", currency: "JPY", locale: "en_US")

        #expect(PlanSavings.annualSavingsText(monthly: monthly, yearly: yearly) == "¥3,200")
        #expect(PlanSavings.monthlyEquivalentText(yearly: yearly) == "¥1,233")
    }

    @Test("No saving when the yearly plan is not cheaper, or only by a fraction of a percent",
          arguments: [("10", "120"), ("10", "130"), ("10", "119.9"), ("0", "100"), ("10", "0"), ("-5", "50")])
    func noSaving(monthly: String, yearly: String) {
        let saving = PlanSavings.annualSavings(
            monthlyPrice: Decimal(string: monthly) ?? 0, yearlyPrice: Decimal(string: yearly) ?? 0
        )

        #expect(saving == nil)
    }

    @Test("Without a saving there is no text to show")
    func noSavingText() {
        let monthly = Self.offer(.monthly, "10", currency: "EUR", locale: "en_US")
        let yearly = Self.offer(.yearly, "130", currency: "EUR", locale: "en_US")

        #expect(PlanSavings.annualSavingsText(monthly: monthly, yearly: yearly) == nil)
    }

    @Test("The product ids come from the Info.plist, fall back to D33's one by one, and map back to their period")
    func productIdentifiers() {
        #expect(PlanProducts.fallback.monthly == "com.bellohub.pro.monthly")
        #expect(PlanProducts.fallback.yearly == "com.bellohub.pro.yearly")
        #expect(PlanProducts.groupName == "Bello Hub Pro")

        let configured = PlanProducts(info: [PlanProducts.monthlyKey: "x.monthly", PlanProducts.yearlyKey: " "])
        #expect(configured.monthly == "x.monthly")
        #expect(configured.yearly == PlanProducts.fallback.yearly, "a blank value falls back")
        #expect(PlanProducts(info: [PlanProducts.monthlyKey: "$(BELLO_PLAN_MONTHLY_PRODUCT_ID)"]).monthly
            == PlanProducts.fallback.monthly, "an unexpanded build setting falls back")
        #expect(configured.period(forProductID: "x.monthly") == .monthly)
        #expect(configured.period(forProductID: "other") == nil)
        #expect(configured.productID(for: .yearly) == PlanProducts.fallback.yearly)
    }
}
