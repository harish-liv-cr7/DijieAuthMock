//
//  Country.swift
//  DijieAuthMock
//
//  Country data model for phone entry
//

import Foundation

struct Country: Identifiable, Codable {
    var id = UUID()
    let name: String
    let code: String
    let dialCode: String
    let flag: String
    
    static let unitedStates = Country(name: "United States", code: "US", dialCode: "+1", flag: "🇺🇸")
    static let canada = Country(name: "Canada", code: "CA", dialCode: "+1", flag: "🇨🇦")
    static let unitedKingdom = Country(name: "United Kingdom", code: "GB", dialCode: "+44", flag: "🇬🇧")
    static let australia = Country(name: "Australia", code: "AU", dialCode: "+61", flag: "🇦🇺")
    static let india = Country(name: "India", code: "IN", dialCode: "+91", flag: "🇮🇳")
    static let germany = Country(name: "Germany", code: "DE", dialCode: "+49", flag: "🇩🇪")
    static let france = Country(name: "France", code: "FR", dialCode: "+33", flag: "🇫🇷")
    static let japan = Country(name: "Japan", code: "JP", dialCode: "+81", flag: "🇯🇵")
    static let china = Country(name: "China", code: "CN", dialCode: "+86", flag: "🇨🇳")
    static let brazil = Country(name: "Brazil", code: "BR", dialCode: "+55", flag: "🇧🇷")
    
    static let all: [Country] = [
        unitedStates, canada, unitedKingdom, australia, india,
        germany, france, japan, china, brazil
    ]
}

