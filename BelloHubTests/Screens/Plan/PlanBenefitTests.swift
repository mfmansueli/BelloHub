//
//  PlanBenefitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("PlanBenefit")
struct PlanBenefitTests {
    @Test("The forms door puts forms first; every other door starts with clients")
    func order() {
        #expect(PlanBenefit.ordered(for: .forms) == [.forms, .clients, .booking])
        #expect(PlanBenefit.ordered(for: .registrationLimit) == [.clients, .forms, .booking])
        #expect(PlanBenefit.ordered(for: .plan) == [.clients, .forms, .booking])
    }

    @Test("Every door shows the same three benefits, each once")
    func sameThree() {
        for door in [PlanDoor.plan, .registrationLimit, .forms] {
            #expect(Set(PlanBenefit.ordered(for: door)) == Set(PlanBenefit.allCases))
            #expect(PlanBenefit.ordered(for: door).count == 3)
        }
    }

    @Test("Each benefit has its area's color (D158)")
    func areas() {
        #expect(PlanBenefit.clients.area == .clients)
        #expect(PlanBenefit.forms.area == .forms)
        #expect(PlanBenefit.booking.area == .agenda)
    }

    @Test("Only the plan from More is the plan mode; the other doors are the sheet")
    func modes() {
        #expect(PlanDoor.plan.mode == .plan)
        #expect(PlanDoor.registrationLimit.mode == .paywall)
        #expect(PlanDoor.forms.mode == .paywall)
    }
}
