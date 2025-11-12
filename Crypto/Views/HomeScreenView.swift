//
//  HomeScreenView.swift
//  Crypto
//
//  Created by Aryan Sinha on 11/11/25.
//
import SwiftUI

struct HomeScreenView: View {
    @StateObject private var viewModel = CryptoViewModel()
    
    // Theme colors
    private let brandBlue = Color(hex: "#004AAD")
    private let brandPurple = Color(hex: "#CB6CE6")
    private var brandGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [brandBlue, brandPurple]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                VStack(alignment: .leading, spacing: 16) {
                    header
                    
                    if viewModel.isOffline {
                        Text("Offline: showing cached data if available")
                            .font(.footnote)
                            .foregroundColor(.white)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(
                                Capsule().fill(brandGradient)
                            )
                    }
                    
                    metricsView
                    
                    if viewModel.isLoading {
                        ProgressView("Loading prices…")
                            .tint(brandBlue)
                            .frame(maxWidth: .infinity, alignment: .center)
                    } else if let error = viewModel.errorMessage {
                        VStack(spacing: 8) {
                            Text(error)
                                .foregroundColor(.red)
                            Button("Retry") {
                                viewModel.fetchTop5()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(brandBlue)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                    } else {
                        cryptoList
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .task {
                viewModel.fetchTop5()
                viewModel.startAutoRefresh(interval: 90)
            }
            .onDisappear {
                viewModel.stopAutoRefresh()
            }
            .navigationBarHidden(true)
            .refreshable {
                viewModel.fetchTop5()
            }
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                // Title with subtle gradient overlay for brand feel
                Text("Crypto")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [brandBlue, brandPurple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Spacer()
                
                Picker("Currency", selection: $viewModel.selectedCurrency) {
                    ForEach(CryptoViewModel.Currency.allCases) { currency in
                        Text(currency.rawValue).tag(currency)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 140)
                .tint(brandBlue)
                .onChange(of: viewModel.selectedCurrency) { _, newValue in
                    viewModel.changeCurrency(to: newValue)
                }
            }
            Text(Date().toReadableString())
                .foregroundColor(.secondary)
                .font(.subheadline)
            Text("Top 5 by market cap")
                .font(.headline)
                .foregroundStyle(
                    LinearGradient(
                        colors: [brandBlue.opacity(0.9), brandPurple.opacity(0.9)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .padding(.top, 4)
        }
    }
    
    private var metricsView: some View {
        Group {
            if let gm = viewModel.globalMetrics {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(brandGradient)
                            .frame(width: 8, height: 8)
                        Text("Global Market")
                            .font(.headline)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [brandBlue, brandPurple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                    
                    HStack {
                        VStack(alignment: .leading) {
                            Text("BTC Dominance")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(String(format: "%.2f%%", gm.btcDominance ?? 0))
                                .font(.subheadline)
                                .foregroundColor(brandBlue)
                        }
                        Spacer()
                        VStack(alignment: .leading) {
                            Text("Market Cap")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            let cap = gm.quote[viewModel.selectedCurrency.rawValue]?.totalMarketCap ?? gm.quote["USD"]?.totalMarketCap
                            Text((cap ?? 0).toCurrency(currencyCode: viewModel.selectedCurrency.rawValue))
                                .font(.subheadline)
                                .foregroundColor(brandBlue)
                        }
                        Spacer()
                        VStack(alignment: .leading) {
                            Text("24h Volume")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            let vol = gm.quote[viewModel.selectedCurrency.rawValue]?.totalVolume24h ?? gm.quote["USD"]?.totalVolume24h
                            Text((vol ?? 0).toCurrency(currencyCode: viewModel.selectedCurrency.rawValue))
                                .font(.subheadline)
                                .foregroundColor(brandBlue)
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(brandGradient, lineWidth: 1)
                        )
                )
            }
        }
    }
    
    private var cryptoList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.cryptos) { crypto in
                    NavigationLink {
                        CryptoDetailView(
                            crypto: crypto,
                            priceHistory: viewModel.generatePriceHistory(for: crypto),
                            currencyCode: viewModel.selectedCurrency.rawValue // passing selected currency
                        )
                    } label: {
                        CryptoRowView(
                            crypto: crypto,
                            currencyCode: viewModel.selectedCurrency.rawValue,
                            brandBlue: brandBlue,
                            brandPurple: brandPurple
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct CryptoRowView: View {
    let crypto: CryptoCurrency
    let currencyCode: String
    let brandBlue: Color
    let brandPurple: Color
    
    private var brandGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [brandBlue, brandPurple]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var body: some View {
        HStack {
            // Circle with symbol initials in theme colour
            ZStack {
                Circle()
                    .fill(brandGradient)
                    .frame(width: 44, height: 44)
                    .shadow(color: brandBlue.opacity(0.25), radius: 4, x: 0, y: 2)
                Text(crypto.symbol)
                    .font(.caption2)
                    .foregroundColor(.white)
                    .bold()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(crypto.name)
                    .font(.headline)
                Text(crypto.symbol)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Use selected currency if available, otherwise fallback to USD
            let quote = crypto.quote[currencyCode] ?? crypto.quote["USD"]
            if let q = quote {
                VStack(alignment: .trailing, spacing: 4) {
                    Text(q.price.toCurrency(currencyCode: currencyCode))
                        .font(.headline)
                        .foregroundColor(.primary)
                    if let change = q.percentChange24h {
                        HStack(spacing: 4) {
                            Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                                .font(.caption2)
                            Text(String(format: "%.2f%%", change))
                        }
                        .font(.caption2)
                        .foregroundColor(change >= 0 ? brandBlue : .red)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [brandBlue.opacity(0.35), brandPurple.opacity(0.35)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
}

#Preview {
    HomeScreenView()
}
