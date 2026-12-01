//
//  FormsService+FormLinks.swift
//  BelloHub
//

import Foundation

/// D132: the links lock and publish her forms' versions through FormsService, and the mailbox files each answer
/// against the version its link named. The protocol keeps FormLinkService and MailboxService testable with a fake.
extension FormsService: FormVersionProviding {}
