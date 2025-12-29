//
//  ReferendumDTO.swift
//  My Shangri-La Referendum
//
//  Data Transfer Object representing a referendum returned by the backend API.
//  Used for displaying referendum details, voting options, and analytics data.
//
import Foundation

struct ReferendumDTO: Identifiable, Codable {

    // Unique identifier for the referendum (from backend)
    let referendumId: Int

    // Title of the referendum question
    let title: String

    // Detailed description explaining the referendum
    let description: String

    // Current status of the referendum (e.g. "open" or "closed")
    let status: String

    // Indicates whether the current voter has already voted
    // Optional because the backend may omit this field in some contexts
    let hasVoted: Bool?

    // Available voting options for this referendum
    let options: [ReferendumOptionDTO]

    // Required by `Identifiable` protocol.
    // Maps SwiftUI's `id` to the backend `referendumId`.
    var id: Int { referendumId }

    // Explicit coding keys used for JSON encoding/decoding.
    // Included for clarity and future-proofing if property names change.
    enum CodingKeys: String, CodingKey {
        case referendumId
        case title
        case description
        case status
        case hasVoted
        case options
    }
}

