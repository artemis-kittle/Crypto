//
//  CryptoCacheManagerTests.swift
//  Crypto
//
//  Created by Aryan Sinha on 12/11/25.
//
import XCTest
@testable import Crypto

final class CryptoCacheManagerTests: XCTestCase {
    func testStoreAndRetrieve() throws {
        let manager = CryptoCacheManager.shared //singleton instance of cache
        let url = URL(string: "https://example.com/test")!
        
        //dummy Crypto to store
        let dummy = CryptoCurrency(id: 1, //will check this ID later in assertion
                                   name: "DodgeCoin",
                                   symbol: "DOG",
                                   cmcRank: 1,
                                   quote: [:])
        
        //store the cache
        try manager.store(data: [dummy], for: url)
        //now check the cache
        let cached = try manager.getCachedData(for: url)
        XCTAssertNotNil(cached) //should not be empty as something was stored
        XCTAssertEqual(cached?.first?.id, 1) // ID should be 1
    }
}
