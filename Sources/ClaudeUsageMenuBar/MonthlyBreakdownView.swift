import SwiftUI

struct MonthlyBreakdownView: View {
    let breakdown: MonthlyBreakdown
    let onDismiss: () -> Void
    @StateObject private var currencyManager = CurrencyManager.shared
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text(getMonthTitle())
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
                Button("Close") {
                    onDismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.escape)
            }
            .padding()
            
            // Summary
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Total Cost", systemImage: "dollarsign.circle.fill")
                        .foregroundColor(.accentColor)
                    Spacer()
                    Text(currencyManager.formatCurrency(breakdown.totalCost))
                        .font(.system(size: 18, weight: .semibold, design: .monospaced))
                }
                
                HStack {
                    Label("Input Tokens", systemImage: "arrow.down.circle")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(formatNumber(breakdown.totalInputTokens))
                        .font(.system(.body, design: .monospaced))
                }
                
                HStack {
                    Label("Output Tokens", systemImage: "arrow.up.circle")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(formatNumber(breakdown.totalOutputTokens))
                        .font(.system(.body, design: .monospaced))
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
            
            Divider()
            
            // Daily breakdown list
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Daily Breakdown")
                        .font(.headline)
                        .padding(.horizontal)
                        .padding(.top)
                    
                    ForEach(breakdown.dailyUsage, id: \.date) { day in
                        HStack {
                            Text(formatDayDate(day.date))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(currencyManager.formatCurrency(day.cost))
                                    .font(.system(.body, design: .monospaced))
                                    .fontWeight(.medium)
                                Text("\(day.entryCount) requests")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 4)
                        
                        if day.date != breakdown.dailyUsage.last?.date {
                            Divider()
                                .padding(.horizontal)
                        }
                    }
                }
                .padding(.bottom)
            }
            .frame(maxHeight: 400)
        }
        .frame(width: 450, height: 600)
    }
    
    private func getMonthTitle() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMMM yyyy"
        
        if let date = formatter.date(from: "\(breakdown.month)-01") {
            return monthFormatter.string(from: date)
        }
        return breakdown.month
    }
    
    private func formatDayDate(_ dateString: String) -> String {
        let day = String(dateString.suffix(2))
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        if let date = formatter.date(from: dateString) {
            let dayFormatter = DateFormatter()
            dayFormatter.dateFormat = "MMM d"
            return dayFormatter.string(from: date)
        }
        return "Day \(day)"
    }
    
    private func formatNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }
}