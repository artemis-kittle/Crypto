//
//  CryptoCacheManager.swift
//  Crypto
//
//  Created by Aryan Sinha on 12/11/25.
//
import Foundation

//Caching using UserDefaults + JSON stored as data fro 24 hours
class CryptoCacheManager {
    //enforcing singleton behaviour
    static let shared = CryptoCacheManager()
    private init() {}
    
    private let cacheKeyPrefix = "crypto_cache_" //stores crypto list data
    private let timestampKeyPrefix = "crypto_cache_timestamp_" //stores the timestamp when data was saved
    private let metricsKeyPrefix = "metrics_cache_"
    private let metricsTsKeyPrefix = "metrics_cache_timestamp_"
    private let expiration: TimeInterval = 60 * 60 * 24 // 60 seconds * 60 minutes * 24 hours = 1 day
    
    private let userDefaults = UserDefaults.standard
    
    func store(data: [CryptoCurrency], for url: URL) throws {
        let encoder = JSONEncoder() // to convert swift object to JSON
        let encoded = try encoder.encode(data)
        // building unique keys so that each endpoint gets its own cache
        let key = cacheKeyPrefix + url.absoluteString
        let tsKey = timestampKeyPrefix + url.absoluteString
        
        //save the data
        userDefaults.set(encoded, forKey: key)
        userDefaults.set(Date(), forKey: tsKey)
    }
    
    //Retrieveing the cached data
    func getCachedData(for url: URL) throws -> [CryptoCurrency]? {
        let key = cacheKeyPrefix + url.absoluteString
        let tsKey = timestampKeyPrefix + url.absoluteString
        
        //check if the data is expired or not first
        guard let ts = userDefaults.object(forKey: tsKey) as? Date else {
            return nil
        }
        
        if Date().timeIntervalSince(ts) > expiration {
            // expired data
            userDefaults.removeObject(forKey: key)
            userDefaults.removeObject(forKey: tsKey)
            return nil
        }
        
        guard let data = userDefaults.data(forKey: key) else {
            return nil
        }
        //if data is not expired, decode back and retrieve
        let decoder = JSONDecoder()
        let cryptos = try decoder.decode([CryptoCurrency].self, from: data)
        return cryptos
    }
    
    // Global metrics cache
    func store(globalMetrics: GlobalMetrics, for url: URL) throws {
        let encoder = JSONEncoder()
        let encoded = try encoder.encode(globalMetrics)
        let key = metricsKeyPrefix + url.absoluteString
        let tsKey = metricsTsKeyPrefix + url.absoluteString
        userDefaults.set(encoded, forKey: key)
        userDefaults.set(Date(), forKey: tsKey)
    }
    
    func getCachedGlobalMetrics(for url: URL) throws -> GlobalMetrics? {
        //building unique metric specific keys
        let key = metricsKeyPrefix + url.absoluteString
        let tsKey = metricsTsKeyPrefix + url.absoluteString
        
        guard let ts = userDefaults.object(forKey: tsKey) as? Date else { return nil }
        if Date().timeIntervalSince(ts) > expiration {
            userDefaults.removeObject(forKey: key)
            userDefaults.removeObject(forKey: tsKey)
            return nil
        }
        guard let data = userDefaults.data(forKey: key) else { return nil }
        let decoder = JSONDecoder()
        return try decoder.decode(GlobalMetrics.self, from: data)
    }
}

