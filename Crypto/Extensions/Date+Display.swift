//
//  Date+Display.swift
//  Crypto
//
//  Created by Aryan Sinha on 11/11/25.
//
// this file is for returning human readable date, converting numbers to currency and then reducing it to shorthands
import Foundation
//adding new methods without subclassing - extension
extension Date {
    func toReadableString() -> String {
        let formatter = DateFormatter() //convert date to human readable
        formatter.dateFormat = "EEEE, d MMM yyyy" //day name, day of motnth, month, year format
        return formatter.string(from: self)
    }
}

//
extension Double {
    //convert numbers to currency $
    func toCurrency(currencyCode: String = "USD") -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = currencyCode
        f.maximumFractionDigits = self < 1 ? 6 : 2 // adjust decimal
        return f.string(from: NSNumber(value: self)) ?? "\(self)"
    }
    //shorten large numbers
    func toAbbreviated() -> String {
        // 1,234,567 -> 1.23M
        let num = self
        let thousand = num / 1_000
        let million = num / 1_000_000
        let billion = num / 1_000_000_000
        
        let formatter = NumberFormatter()
        formatter.maximumFractionDigits = 2 // limit decimal places
        
        if billion >= 1.0 { // hoping no trillions are encountered so staring will billion
            return (formatter.string(from: NSNumber(value: billion)) ?? "") + "B"
        } else if million >= 1.0 {
            return (formatter.string(from: NSNumber(value: million)) ?? "") + "M"
        } else if thousand >= 1.0 {
            return (formatter.string(from: NSNumber(value: thousand)) ?? "") + "K"
        } else {
            return formatter.string(from: NSNumber(value: num)) ?? "\(num)" // numbers in hundreds
        }
    }
}
