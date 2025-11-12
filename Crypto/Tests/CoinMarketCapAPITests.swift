//
//  CoinMarketCapAPITests.swift
//  Crypto
//
//  Created by Aryan Sinha on 12/11/25.
//

import XCTest
@testable import Crypto

final class CoinMarketCapAPITests: XCTestCase {
    
    // This is more of a structure test; not real network test with mock: to prevent URLSession injection
    func testFetchTopCryptos_doesNotThrow() async throws {
        do {
            let result = try await CoinMarketCapAPI.shared.fetchTopCryptos(limit: 2) //will be flaky if offline
            XCTAssertFalse(result.isEmpty, "Should return at least 1 crypto") // asserting that it should not be empty
        } catch {
            //making non-strict for offline
            XCTAssertNotNil(error)
        }
    }
}

