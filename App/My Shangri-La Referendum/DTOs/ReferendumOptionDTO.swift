//
//  ReferendumOptionDTO.swift
//  My Shangri-La Referendum
//
//  Data Transfer Object representing a single voting option
//  within a referendum, including current vote totals.
//

import Foundation

struct ReferendumOptionDTO: Identifiable, Codable {

    // Unique identifier for the option (provided by backend)
    let optId: Int

    // Human-readable text describing the option
    let optionText: String

    // Total number of votes this option has received
    let voteCount: Int

    // Required by `Identifiable`.
    // Allows SwiftUI to uniquely identify each option using `optId`.
    var id: Int { optId }

    // Explicit coding keys for JSON encoding/decoding.
    // Kept explicit for clarity and future-proofing.
    enum CodingKeys: String, CodingKey {
        case optId
        case optionText
        case voteCount
    }
}

