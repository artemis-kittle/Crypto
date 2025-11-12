//
//  Colour+Hex.swift
//  Crypto
//
//  Created by Aryan Sinha on 12/11/25.
//

//this file is only for creating a colour from hex string, because Canva only provided the colour in hex for the logo

import SwiftUI
//adding new initialsier without subclassing - extension
extension Color {
    init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines) //clean the data
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")// remove # - because later on we can add more hex colours, so its better to remove here rather in method call

        var rgb: UInt64 = 0 //unsigned 64 bit integer
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let r = Double((rgb >> 16) & 0xFF) / 255.0 // extract red using bitwise shift from the lowest 8 bits
        let g = Double((rgb >> 8) & 0xFF) / 255.0// extract green using bitwise shift
        let b = Double(rgb & 0xFF) / 255.0//extract blue - last 8 bits

        self.init(red: r, green: g, blue: b)
    }
}

