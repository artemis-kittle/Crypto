//
//  GlobalMetrics.swift
//  Crypto
//
//  Created by Aryan Sinha on 11/11/25.
//
import Foundation

//JSON root for v1/global-metrics
struct GlobalMetricsResponse: Codable {
    let data: GlobalMetrics
    let status: Status
}


struct GlobalMetrics: Codable {
    let btcDominance: Double?
    let quote: [String: GlobalMetricsQuote]
    
    //mapping JOSN keys to swift
    enum CodingKeys: String, CodingKey {
        case btcDominance = "btc_dominance"
        case quote
    }
}

//metric number for 1 fiat currency
struct GlobalMetricsQuote: Codable {
    let totalMarketCap: Double
    let totalVolume24h: Double
    
    enum CodingKeys: String, CodingKey {
        case totalMarketCap = "total_market_cap"
        case totalVolume24h = "total_volume_24h"
    }
}
