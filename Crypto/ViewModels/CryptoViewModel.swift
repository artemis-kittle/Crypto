//
//  CryptoViewModel.swift
//  Crypto
//
//  Created by Aryan Sinha on 11/11/25.
//
import Foundation
import Combine
import Network // for checking offline

@MainActor //main thread
final class CryptoViewModel: ObservableObject {
    
    //for converting currencies
    enum Currency: String, CaseIterable, Identifiable {
        case USD
        case AUD
        var id: String { rawValue }
        
        // Hardcoded 1 USD = 1.53 AUD ( as of 11/11/2025) - conversion rate was not available on the CoinMarketCAP API
        var usdToSelfRate: Double {
            switch self {
            case .USD: return 1.0
            case .AUD: return 1.53
            }
        }
    }
    // Published- to auto-update- responsive UI
    
    @Published var cryptos: [CryptoCurrency] = []
    @Published var isLoading: Bool = false //spinner
    @Published var errorMessage: String?
    @Published var selectedCurrency: Currency = .USD
    @Published var isOffline: Bool = false
    @Published var globalMetrics: GlobalMetrics?
    
    private var autoRefreshTask: Task<Void, Never>? //to refresh data periodically
    private let monitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "NetworkMonitor") //not required in main thread
    
    init() {
        startNetworkMonitoring()
    }
    
    //cleanup to minise network calls
    deinit {
        autoRefreshTask?.cancel()
        monitor.cancel()
    }
    
    //fetch
    func fetchTop5() {
        Task {
            await loadAll()
        }
    }
    
    //refresh data every 90 seconds
    func startAutoRefresh(interval: TimeInterval = 90) {
        autoRefreshTask?.cancel()
        autoRefreshTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
                await self.loadAll(silent: true)
            }
        }
    }
    
    func stopAutoRefresh() {
        autoRefreshTask?.cancel()
        autoRefreshTask = nil
    }
    
    //currency Change
    func changeCurrency(to currency: Currency) {
        selectedCurrency = currency
        // Re-fetch in the selected fiat from API for accuracy
        fetchTop5()
    }
    
    //using closure to check network path cahanges
    private func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.isOffline = !(path.status == .satisfied) //.satisfied is online
            }
        }
        monitor.start(queue: monitorQueue)
    }
    
    //core function of the app
    private func loadAll(silent: Bool = false) async {
        if !silent { isLoading = true; errorMessage = nil }
        do {
            async let list = CoinMarketCapAPI.shared.fetchTopCryptos(limit: 5, convert: selectedCurrency.rawValue)
            async let metrics = CoinMarketCapAPI.shared.fetchGlobalMetrics(convert: selectedCurrency.rawValue)
            let (result, gm) = try await (list, metrics)
            // Sort by rank just to be sure
            self.cryptos = result.sorted { ($0.cmcRank ?? 9999) < ($1.cmcRank ?? 9999) } //sorting the top in asenceding order
            self.globalMetrics = gm
        } catch {
            // If offline, attempt to use caches (API layer already tries cache, but URL building differs by convert)
            self.errorMessage = "Failed to load data. Showing cached data if available."
        }
        if !silent { isLoading = false }
    }
    
    // Fake a small price history for the detail screen for 10 days according to the real price
    func generatePriceHistory(for crypto: CryptoCurrency) -> [PricePoint] {
        // Take current price as base and generate 10 points for 10 days
        guard let quote = crypto.quote[selectedCurrency.rawValue] ?? crypto.quote["USD"] else { return [] }
        let base = quote.price
        var points: [PricePoint] = []
        for day in (0..<10).reversed() {
            let variance = Double.random(in: -0.03...0.03) // +-3% random variance
            let price = base * (1.0 + variance)
            let date = Calendar.current.date(byAdding: .day, value: -day, to: Date()) ?? Date()
            points.append(PricePoint(date: date, price: price))
        }
        return points
    }
    
    // Helper to format a price in the selected currency, with optional local conversion fallback
    func formattedPrice(from usdPrice: Double?) -> String {
        guard let usdPrice else { return "-" }
        let code = selectedCurrency.rawValue
        if code == "USD" {
            return usdPrice.toCurrency(currencyCode: code)
        } else {
            // highly unlikely that API will return in AUD 
            let converted = usdPrice * selectedCurrency.usdToSelfRate
            return converted.toCurrency(currencyCode: code)
        }
    }
}

