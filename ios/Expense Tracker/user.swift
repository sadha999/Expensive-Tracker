//
//  user.swift
//  Expense Tracker
//
//  Created by sadha shiva S on 7/30/26.
//

import Foundation

struct User: Codable, Identifiable {

    let id: UUID

    var username: String
    var email: String
    var password: String

    init(
        id: UUID = UUID(),
        username: String,
        email: String = "",
        password: String
    ) {
        self.id = id
        self.username = username
        self.email = email
        self.password = password
    }

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case email
        case password
    }

    init(from decoder: Decoder) throws {

        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(UUID.self, forKey: .id)
        username = try container.decode(String.self, forKey: .username)

        // Supports old accounts that don't have an email.
        email = try container.decodeIfPresent(
            String.self,
            forKey: .email
        ) ?? ""

        password = try container.decode(String.self, forKey: .password)
    }
}
