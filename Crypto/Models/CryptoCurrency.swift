//
//  CryptoCurrency.swift
//  Crypto
//
//  Created by Aryan Sinha on 11/11/25.
//

import Foundation

// Root response from /v1/cryptocurrency/listings/latest
//ListingsResponse so that Swift value type matches the JSON API response
//Decodable beacuse only decoding from JSON is required
struct ListingsResponse: Decodable {
    let data: [CryptoCurrency]
    let status: Status
}

struct Status: Codable {} // only to conform to 'Decodable' protocol- to match the API schema

// Each crypto item
// Codable so that this struct be encoded/decoded from JSON
struct CryptoCurrency: Identifiable, Codable {
    let id: Int
    let name: String
    let symbol: String
    let cmcRank: Int?
    let quote: [String: Quote] // always "USD"
    
    enum CodingKeys: String, CodingKey {
        case id, name, symbol
        case cmcRank = "cmc_rank"
        case quote
    }
}

// Quote model in specific currency (USD)
struct Quote: Codable {
    let price: Double
    let percentChange1h: Double?
    let percentChange24h: Double?
    let marketCap: Double?
    
    enum CodingKeys: String, CodingKey {
        case price
        case percentChange1h = "percent_change_1h"
        case percentChange24h = "percent_change_24h"
        case marketCap = "market_cap"
    }
}
