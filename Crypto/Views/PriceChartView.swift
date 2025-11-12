//
//  PriceChartView.swift
//  Crypto
//
//  Created by Aryan Sinha on 11/11/25.
//
import SwiftUI
import Charts

struct PricePoint: Identifiable {
    let id = UUID()
    let date: Date
    let price: Double
}

struct PriceChartView: View {
    let points: [PricePoint]
    
    // Theme colors
    private let brandBlue = Color(hex: "#004AAD")
    private let brandPurple = Color(hex: "#CB6CE6")
    
    var body: some View {
        Chart {
            // Area for subtle fill under line
            ForEach(points) { point in
                AreaMark(
                    x: .value("Date", point.date),
                    y: .value("Price", point.price)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            brandBlue.opacity(0.35),
                            brandPurple.opacity(0.15),
                            .clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            
            // Line
            ForEach(points) { point in
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Price", point.price)
                )
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 3, lineJoin: .round))
                .foregroundStyle(
                    LinearGradient(
                        colors: [brandBlue, brandPurple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 3)) { _ in
                AxisGridLine().foregroundStyle(.secondary.opacity(0.2))
                AxisTick().foregroundStyle(.secondary.opacity(0.6))
                AxisValueLabel(format: .dateTime.day().month(.abbreviated), centered: true)
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading) { _ in
                AxisGridLine().foregroundStyle(.secondary.opacity(0.2))
                AxisTick().foregroundStyle(.secondary.opacity(0.6))
                AxisValueLabel()
            }
        }
        .chartPlotStyle { plot in
            plot
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
        }
    }
}
