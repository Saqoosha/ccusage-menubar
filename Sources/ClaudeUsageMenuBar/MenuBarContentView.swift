import SwiftUI

struct MenuBarContentView: View {
    @EnvironmentObject var usageManager: UsageManager
    @StateObject private var currencyManager = CurrencyManager.shared
    @State private var isRefreshing = false
    @State private var selectedMonth = Date()
    @State private var isCurrentMonth = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Today's usage - modern card style
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.accentColor)
                    Text("Today")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Spacer(minLength: 20)
                    
                    Text(currencyManager.formatCurrency(usageManager.todayCost ?? 0))
                        .font(.system(size: 18, weight: .semibold, design: .monospaced))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Input")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(formatTokens(usageManager.todayInputTokens))
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.primary)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Output")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(formatTokens(usageManager.todayOutputTokens))
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding(.vertical, 2)
            
            Divider()
            
            // This month's usage - modern card style
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    // Previous month button
                    if usageManager.hasPreviousMonthData(from: selectedMonth) {
                        Button(action: {
                            goToPreviousMonth()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                        .help("Previous month")
                    }
                    
                    Image(systemName: "calendar")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.accentColor)
                    Text(getMonthLabel())
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.primary)
                    
                    // Next month button
                    if !isCurrentMonth {
                        Button(action: {
                            goToNextMonth()
                        }) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                        .help("Next month")
                    }
                    
                    Spacer(minLength: 10)
                    
                    // Monthly breakdown icon
                    Button(action: {
                        showMonthlyBreakdown()
                    }) {
                        Image(systemName: "chart.bar.doc.horizontal")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("View monthly breakdown")
                    
                    Text(currencyManager.formatCurrency(isCurrentMonth ? (usageManager.monthCost ?? 0) : (usageManager.selectedMonthCost ?? 0)))
                        .font(.system(size: 18, weight: .semibold, design: .monospaced))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Input")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(formatTokens(isCurrentMonth ? usageManager.monthInputTokens : (usageManager.selectedMonthInputTokens ?? 0)))
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.primary)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Output")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(formatTokens(isCurrentMonth ? usageManager.monthOutputTokens : (usageManager.selectedMonthOutputTokens ?? 0)))
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding(.vertical, 2)
            
            // Future: Chart section will go here
            // if showChart {
            //     Divider()
            //     ChartView()
            //         .frame(height: 120)
            // }
            
            Divider()
            
            // Settings section
            VStack(spacing: 8) {
                // Currency setting
                HStack {
                    Text("Currency")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Picker("", selection: $currencyManager.selectedCurrency) {
                        ForEach(currencyManager.popularCurrencies, id: \.code) { currency in
                            Text(currency.code).tag(currency.code)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(width: 65)
                    .font(.system(size: 11))
                    .onChange(of: currencyManager.selectedCurrency) { _ in
                        Task {
                            await currencyManager.currencyChanged()
                        }
                    }
                }
                
                // Cost Mode setting
                HStack {
                    Text("Cost Mode")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Picker("", selection: $usageManager.costMode) {
                        ForEach(CostMode.allCases, id: \.self) { mode in
                            Text(mode.displayName)
                                .tag(mode)
                                .help(mode.description)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(width: 85)
                    .font(.system(size: 11))
                    .onChange(of: usageManager.costMode) { newMode in
                        usageManager.setCostMode(newMode)
                    }
                }
            }
            .padding(.vertical, 4)
            
            Divider()
            
            // Footer with controls
            HStack {
                HStack(spacing: 4) {
                    Text("Updated \(formatLastUpdated())")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(.secondary)
                    
                    Button {
                        refresh()
                    } label: {
                        Image(systemName: isRefreshing ? "arrow.clockwise" : "arrow.clockwise")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                            .rotationEffect(.degrees(isRefreshing ? 360 : 0))
                            .animation(.linear(duration: 1).repeatCount(isRefreshing ? 100 : 1, autoreverses: false), value: isRefreshing)
                    }
                    .buttonStyle(.plain)
                    .focusable(false)
                    .disabled(isRefreshing)
                    .help("Refresh usage data")
                }
                
                Spacer()
                
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .font(.system(size: 11, weight: .medium))
                .buttonStyle(.plain)
                .focusable(false)
                .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .frame(width: 280)
    }
    
    private func formatTokens(_ count: Int) -> String {
        if count >= 1_000_000 {
            return String(format: "%.1fM", Double(count) / 1_000_000)
        } else if count >= 1_000 {
            return String(format: "%.1fK", Double(count) / 1_000)
        } else {
            return "\(count)"
        }
    }
    
    
    private func formatLastUpdated() -> String {
        guard let lastUpdate = usageManager.lastUpdated else {
            return "Never"
        }
        
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: lastUpdate)
    }
    
    private func refresh() {
        isRefreshing = true
        Task {
            await usageManager.refreshUsage()
            await MainActor.run {
                isRefreshing = false
            }
        }
    }
    
    private func showMonthlyBreakdown() {
        Task {
            await usageManager.showMonthlyBreakdown(for: selectedMonth)
        }
    }
    
    private func getMonthLabel() -> String {
        if isCurrentMonth {
            return "This Month"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM yyyy"
            return formatter.string(from: selectedMonth)
        }
    }
    
    private func goToPreviousMonth() {
        if let previousMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) {
            selectedMonth = previousMonth
            isCurrentMonth = false
            Task {
                await usageManager.loadSelectedMonthUsage(for: selectedMonth)
            }
        }
    }
    
    private func goToNextMonth() {
        if let nextMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) {
            let now = Date()
            if Calendar.current.isDate(nextMonth, equalTo: now, toGranularity: .month) {
                selectedMonth = now
                isCurrentMonth = true
            } else {
                selectedMonth = nextMonth
                isCurrentMonth = false
            }
            Task {
                if isCurrentMonth {
                    await usageManager.refreshUsage()
                } else {
                    await usageManager.loadSelectedMonthUsage(for: selectedMonth)
                }
            }
        }
    }
}