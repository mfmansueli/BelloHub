//
//  ServiceCodingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Service options coding")
struct ServiceCodingTests {
    @Test("A service saved before options decodes unchanged, as a plain service")
    func oldServiceDecodes() throws {
        let service = Service(name: "Facial", category: "Face", durationMinutes: 60, priceAmount: 120)
        var json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(service)) as? [String: Any])
        #expect(json["options"] == nil && json["kind"] == nil && json["package"] == nil && json["optionChoice"] == nil)
        json.removeValue(forKey: "timing")
        let decoded = try JSONDecoder().decode(Service.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(decoded == service)
        #expect(decoded.kind == nil && decoded.options == nil)
        #expect(ServiceOptionRules.choice(of: decoded) == .one)
    }

    @Test("Options, the choice, the kind and the package round-trip; an unknown kind reads as a service")
    func newFieldsRoundTrip() throws {
        let drainage = UUID()
        let package = Service(
            name: "10 drainages", durationMinutes: 60, priceAmount: 1_200, kind: .package,
            package: PackageTerms(serviceID: drainage, sessions: 10, intervalWeeks: 1)
        )
        let massage = Service(
            name: "Massage", durationMinutes: 60,
            options: [ServiceOption(name: "90 min", minutes: 90, priceAmount: 150)],
            optionChoice: .oneOrMore
        )
        for service in [package, massage] {
            #expect(try JSONDecoder().decode(Service.self, from: JSONEncoder().encode(service)) == service)
        }
        #expect(try JSONDecoder().decode([ServiceKind].self, from: Data(#"["bundle"]"#.utf8)) == [.service])
        #expect(try JSONDecoder().decode([OptionChoice].self, from: Data(#"["all"]"#.utf8)) == [.one])
    }

    @Test("A visit saved before options decodes with none, and a new one keeps its options")
    func appointmentDecodes() throws {
        var visit = Appointment(clientID: UUID(), serviceName: "Facial", startsAt: TestClock.now,
                                endsAt: TestClock.now.addingTimeInterval(3_600), createdAt: TestClock.now)
        let old = try JSONEncoder().encode(visit)
        #expect(String(bytes: old, encoding: .utf8)?.contains("serviceOptions") == false)
        #expect(try JSONDecoder().decode(Appointment.self, from: old).serviceOptions == nil)
        visit.serviceOptions = [
            AppointmentServiceOption(optionID: UUID(), name: "Underarm", minutes: 10, priceAmount: 30)
        ]
        #expect(try JSONDecoder().decode(Appointment.self, from: JSONEncoder().encode(visit)) == visit)
    }

    @Test("A profile saved before the category order decodes with none")
    func profileDecodes() throws {
        var profile = ProfessionalProfile(displayName: "Lívia", regionCode: "BR", timeZoneID: "America/Sao_Paulo",
                                          currencyCode: "BRL", appLocaleID: "pt-BR", createdAt: TestClock.now)
        let old = try JSONEncoder().encode(profile)
        #expect(String(bytes: old, encoding: .utf8)?.contains("categoryOrder") == false)
        #expect(try JSONDecoder().decode(ProfessionalProfile.self, from: old).categoryOrder == nil)
        profile.categoryOrder = ["Face", "Body"]
        #expect(try JSONDecoder().decode(ProfessionalProfile.self, from: JSONEncoder().encode(profile)) == profile)
    }
}
