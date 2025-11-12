//
//  CoinMarketCapAPI.swift
//  Crypto
//
//  Created by Aryan Sinha on 11/11/25.
//
import Foundation

//Centralised Service responsible for fetching crypto data from CoinMarketCap API
final class CoinMarketCapAPI {
    
    //implementing singleton
    static let shared = CoinMarketCapAPI()
    private init() {}
    
    // API: Unique API Key - should be stored in env variable but is here for simplicity
    private let apiKey = "28c8a31bcdda4eeba5434ab424c4de7c"
    
    // Base API URLs :
    private let listingsBaseURL = URL(string: "https://pro-api.coinmarketcap.com/v1/cryptocurrency/listings/latest")!
    private let globalMetricsURL = URL(string: "https://pro-api.coinmarketcap.com/v1/global-metrics/quotes/latest")!
    
    // aysnc fetch top 5 cryptos
    func fetchTopCryptos(limit: Int = 5, convert: String = "USD") async throws -> [CryptoCurrency] {
        var components = URLComponents(url: listingsBaseURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "start", value: "1"),
            URLQueryItem(name: "limit", value: "\(limit)"),
            URLQueryItem(name: "convert", value: convert)
        ]
        
        //safely unwrap
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "X-CMC_PRO_API_KEY")//request with required header for authentication
        request.setValue("application/json", forHTTPHeaderField: "Accept") //expecting JSON
        // Let URLCache try to serve first
        request.cachePolicy = .returnCacheDataElseLoad
        
        // try cache layer first (our own 1-day policy) keyed by convert to minimise network call
        if let cached = try CryptoCacheManager.shared.getCachedData(for: url) {
            return cached
        }
        
        //using asyn/await
        let (data, response) = try await URLSession.shared.data(for: request)
        
        //error handling- checking for 200OK
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        //now decode
        let decoder = JSONDecoder()
        let listings = try decoder.decode(ListingsResponse.self, from: data)
        let cryptos = listings.data
        
        // store to cache with timestamp
        try CryptoCacheManager.shared.store(data: cryptos, for: url)
        
        return cryptos
    }
    
    // Fetch global metrics from another endpoint for Home Screeen
    func fetchGlobalMetrics(convert: String = "USD") async throws -> GlobalMetrics {
        var components = URLComponents(url: globalMetricsURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "convert", value: convert)
        ]
        guard let url = components.url else { throw URLError(.badURL) }
        
        // Try valid cache first
        if let cached = try CryptoCacheManager.shared.getCachedGlobalMetrics(for: url) {
            return cached
        }
        
        //build request
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "X-CMC_PRO_API_KEY")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.cachePolicy = .returnCacheDataElseLoad
        
        //request
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        //decode
        let decoder = JSONDecoder()
        let metrics = try decoder.decode(GlobalMetricsResponse.self, from: data).data
        
        //save to cache
        try CryptoCacheManager.shared.store(globalMetrics: metrics, for: url)
        return metrics
    }
}

