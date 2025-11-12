//
//  BuySheetView.swift
//  Crypto
//
//  Created by Aryan Sinha on 12/11/25.
//
import SwiftUI

struct BuySheetView: View {
    let cryptoName: String
    let cryptoSymbol: String
    let currencyCode: String
    let unitPrice: Double
    let brandBlue: Color
    let brandPurple: Color
    
    @Environment(\.dismiss) private var dismiss
    
    enum InputMode: String, CaseIterable, Identifiable {
        case fiat = "Fiat"
        case crypto = "Crypto"
        var id: String { rawValue }
    }
    
    @State private var inputMode: InputMode = .fiat
    @State private var fiatAmountText: String = ""
    @State private var cryptoAmountText: String = ""
    @State private var showSuccess = false
    
    private var brandGradient: LinearGradient {
        LinearGradient(
            colors: [brandBlue, brandPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var feeRate: Double { 0.005 } // 0.5% mocked fee
    
    private var fiatAmount: Double {
        if inputMode == .fiat {
            return Double(fiatAmountText) ?? 0
        } else {
            let cryptoAmount = Double(cryptoAmountText) ?? 0
            return cryptoAmount * unitPrice
        }
    }
    
    private var cryptoAmount: Double {
        if inputMode == .crypto {
            return Double(cryptoAmountText) ?? 0
        } else {
            let fiat = Double(fiatAmountText) ?? 0
            return unitPrice > 0 ? fiat / unitPrice : 0
        }
    }
    
    private var fee: Double {
        fiatAmount * feeRate
    }
    
    private var total: Double {
        fiatAmount + fee
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 8) {
                    Circle().fill(brandGradient).frame(width: 8, height: 8)
                    Text("Buy \(cryptoName) (\(cryptoSymbol))")
                        .font(.headline)
                        .foregroundStyle(brandGradient)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Current price: " + unitPrice.toCurrency(currencyCode: currencyCode))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Picker("Mode", selection: $inputMode) {
                    ForEach(InputMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .tint(brandBlue)
                
                if inputMode == .fiat {
                    VStack(alignment: .leading) {
                        Text("Amount in \(currencyCode)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("0", text: $fiatAmountText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                    }
                } else {
                    VStack(alignment: .leading) {
                        Text("Amount in \(cryptoSymbol)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("0", text: $cryptoAmountText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                    }
                }
                
                // Estimate
                VStack(alignment: .leading, spacing: 6) {
                    Text("Estimate")
                        .font(.headline)
                        .foregroundStyle(brandGradient)
                    HStack {
                        Text("You pay")
                        Spacer()
                        Text(fiatAmount.toCurrency(currencyCode: currencyCode))
                            .foregroundColor(.primary)
                    }
                    HStack {
                        Text("You receive")
                        Spacer()
                        Text(String(format: "%.8f %@", cryptoAmount, cryptoSymbol))
                            .foregroundColor(.primary)
                    }
                    HStack {
                        Text("Fee (0.5%)")
                        Spacer()
                        Text(fee.toCurrency(currencyCode: currencyCode))
                            .foregroundColor(.secondary)
                    }
                    Divider()
                    HStack {
                        Text("Total")
                            .font(.headline)
                        Spacer()
                        Text(total.toCurrency(currencyCode: currencyCode))
                            .font(.headline)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.secondarySystemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(brandGradient, lineWidth: 1)
                        )
                )
                
                Spacer()
                
                if showSuccess {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Order placed (mock).")
                            .foregroundColor(.secondary)
                    }
                }
                
                Button {
                    // Mocked confirmation
                    withAnimation {
                        showSuccess = true
                    }
                    // Auto-dismiss after a moment
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        dismiss()
                    }
                } label: {
                    Text("Confirm Purchase")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(brandGradient)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
            }
            .padding()
            .navigationTitle("Buy \(cryptoSymbol)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

