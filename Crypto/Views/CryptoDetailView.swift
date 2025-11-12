//
//  CryptoDetailView.swift
//  Crypto
//
//  Created by Aryan Sinha on 11/11/25.
//
import SwiftUI

struct CryptoDetailView: View {
    let crypto: CryptoCurrency
    let priceHistory: [PricePoint]
    let currencyCode: String
    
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
    
    @State private var showingBuySheet = false
    
    private var currentQuote: Quote? {
        crypto.quote[currencyCode] ?? crypto.quote["USD"]
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                // Title
                VStack(alignment: .leading, spacing: 4) {
                    Text(crypto.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(
                            LinearGradient(colors: [brandBlue, brandPurple], startPoint: .leading, endPoint: .trailing)
                        )
                    Text(crypto.symbol)
                        .foregroundColor(.secondary)
                }
                
                // Current price
                if let q = currentQuote {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(brandGradient)
                                .frame(width: 8, height: 8)
                            Text("Current Price")
                                .font(.headline)
                                .foregroundStyle(
                                    LinearGradient(colors: [brandBlue, brandPurple], startPoint: .leading, endPoint: .trailing)
                                )
                        }
                        Text(q.price.toCurrency(currencyCode: currencyCode))
                            .font(.system(size: 34, weight: .bold))
                        if let change = q.percentChange24h {
                            Text("24h: " + String(format: "%.2f%%", change))
                                .foregroundColor(change >= 0 ? brandBlue : .red)
                        }
                    }
                }
                
                // Chart
                if !priceHistory.isEmpty {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(brandGradient)
                            .frame(width: 8, height: 8)
                        Text("Price History (mocked)")
                            .font(.headline)
                            .foregroundStyle(
                                LinearGradient(colors: [brandBlue, brandPurple], startPoint: .leading, endPoint: .trailing)
                            )
                    }
                    PriceChartView(points: priceHistory)
                        .frame(height: 220)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.secondarySystemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(LinearGradient(colors: [brandBlue.opacity(0.35), brandPurple.opacity(0.35)], startPoint: .leading, endPoint: .trailing), lineWidth: 1)
                                )
                        )
                }
                
                // Buy/Sell UI only
                Text("Trade")
                    .font(.headline)
                    .foregroundStyle(
                        LinearGradient(colors: [brandBlue, brandPurple], startPoint: .leading, endPoint: .trailing)
                    )
                    .padding(.top, 8)
                
                HStack(spacing: 12) {
                    Button {
                        showingBuySheet = true
                    } label: {
                        Text("Buy")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(brandGradient)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .shadow(color: brandBlue.opacity(0.25), radius: 4, x: 0, y: 2)
                    }
                    
                    Button {
                        // UI only
                    } label: {
                        Text("Sell")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(brandGradient, lineWidth: 2)
                            )
                            .foregroundColor(brandBlue)
                    }
                }
                .sheet(isPresented: $showingBuySheet) {
                    BuySheetView(
                        cryptoName: crypto.name,
                        cryptoSymbol: crypto.symbol,
                        currencyCode: currencyCode,
                        unitPrice: currentQuote?.price ?? 0,
                        brandBlue: brandBlue,
                        brandPurple: brandPurple
                    )
                    .presentationDetents([.medium, .large])
                }
                
                // Extra details from ASPI
                if let q = currentQuote {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(brandGradient)
                                .frame(width: 8, height: 8)
                            Text("Details")
                                .font(.headline)
                                .foregroundStyle(
                                    LinearGradient(colors: [brandBlue, brandPurple], startPoint: .leading, endPoint: .trailing)
                                )
                        }
                        .padding(.bottom, 4)
                        
                        if let cap = q.marketCap {
                            DetailRow(title: "Market Cap", value: cap.toAbbreviated())
                        }
                        if let rank = crypto.cmcRank {
                            DetailRow(title: "CMC Rank", value: "#\(rank)")
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemBackground))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(LinearGradient(colors: [brandBlue.opacity(0.35), brandPurple.opacity(0.35)], startPoint: .leading, endPoint: .trailing), lineWidth: 1)
                            )
                    )
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle(crypto.symbol)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}
