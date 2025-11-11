//
//  ModernDashboardView.swift
//  MoneySwipe
//
//  Modern dashboard with pastel pink theme
//

import SwiftUI
import SwiftData
import Charts

struct ModernDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var records: [MoneyRecord]
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        ZStack {
            ColorTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("ダッシュボード")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(ColorTheme.textPrimary)

                            Text("今月の集計")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(ColorTheme.textSecondary)
                        }

                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)

                    // Stats cards
                    HStack(spacing: 12) {
                        ModernStatCard(
                            title: "我慢した",
                            amount: viewModel.totalSaved,
                            color: ColorTheme.savedGreen,
                            icon: "checkmark.circle.fill"
                        )

                        ModernStatCard(
                            title: "使った",
                            amount: viewModel.totalSpent,
                            color: ColorTheme.spentRed,
                            icon: "xmark.circle.fill"
                        )
                    }
                    .padding(.horizontal, 24)

                    // Savings rate card
                    VStack(spacing: 16) {
                        Text("節約率")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(ColorTheme.textSecondary)
                            .tracking(1)

                        Text(String(format: "%.1f%%", viewModel.savingsRate))
                            .font(.system(size: 64, weight: .heavy))
                            .foregroundColor(ColorTheme.accentPink)

                        // Progress bar
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(ColorTheme.pastelPinkLight)
                                    .frame(height: 12)

                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
                                        LinearGradient(
                                            colors: [ColorTheme.accentPink, ColorTheme.accentPinkDark],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geometry.size.width * CGFloat(min(viewModel.savingsRate / 100, 1.0)), height: 12)
                            }
                        }
                        .frame(height: 12)
                        .padding(.horizontal, 20)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white)
                            .shadow(color: ColorTheme.pastelPink.opacity(0.3), radius: 20, x: 0, y: 10)
                    )
                    .padding(.horizontal, 24)

                    // Charts section
                    if viewModel.totalSaved > 0 || viewModel.totalSpent > 0 {
                        // Bar chart
                        VStack(alignment: .leading, spacing: 20) {
                            Text("今月の内訳")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(ColorTheme.textPrimary)

                            Chart {
                                BarMark(
                                    x: .value("Type", "我慢"),
                                    y: .value("Amount", viewModel.totalSaved)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [ColorTheme.savedGreen, ColorTheme.savedGreen.opacity(0.7)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .cornerRadius(8)
                                .annotation(position: .top) {
                                    Text("¥\(Int(viewModel.totalSaved))")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(ColorTheme.savedGreen)
                                }

                                BarMark(
                                    x: .value("Type", "浪費"),
                                    y: .value("Amount", viewModel.totalSpent)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [ColorTheme.spentRed, ColorTheme.spentRed.opacity(0.7)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .cornerRadius(8)
                                .annotation(position: .top) {
                                    Text("¥\(Int(viewModel.totalSpent))")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(ColorTheme.spentRed)
                                }
                            }
                            .frame(height: 240)
                            .chartYAxis {
                                AxisMarks(position: .leading) { value in
                                    AxisValueLabel()
                                        .foregroundStyle(ColorTheme.textSecondary)
                                }
                            }
                            .chartXAxis {
                                AxisMarks { value in
                                    AxisValueLabel()
                                        .foregroundStyle(ColorTheme.textPrimary)
                                        .font(.system(size: 14, weight: .semibold))
                                }
                            }
                        }
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.white)
                                .shadow(color: ColorTheme.pastelPink.opacity(0.2), radius: 15, x: 0, y: 8)
                        )
                        .padding(.horizontal, 24)

                        // Donut chart
                        VStack(alignment: .leading, spacing: 20) {
                            Text("割合")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(ColorTheme.textPrimary)

                            HStack(spacing: 30) {
                                Chart {
                                    SectorMark(
                                        angle: .value("Amount", viewModel.totalSaved),
                                        innerRadius: .ratio(0.618),
                                        angularInset: 2
                                    )
                                    .foregroundStyle(ColorTheme.savedGreen)
                                    .cornerRadius(4)

                                    SectorMark(
                                        angle: .value("Amount", viewModel.totalSpent),
                                        innerRadius: .ratio(0.618),
                                        angularInset: 2
                                    )
                                    .foregroundStyle(ColorTheme.spentRed)
                                    .cornerRadius(4)
                                }
                                .frame(width: 160, height: 160)

                                VStack(alignment: .leading, spacing: 16) {
                                    HStack(spacing: 12) {
                                        Circle()
                                            .fill(ColorTheme.savedGreen)
                                            .frame(width: 12, height: 12)

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("我慢した")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(ColorTheme.textPrimary)

                                            Text("¥\(Int(viewModel.totalSaved))")
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundColor(ColorTheme.savedGreen)
                                        }
                                    }

                                    HStack(spacing: 12) {
                                        Circle()
                                            .fill(ColorTheme.spentRed)
                                            .frame(width: 12, height: 12)

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("使った")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(ColorTheme.textPrimary)

                                            Text("¥\(Int(viewModel.totalSpent))")
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundColor(ColorTheme.spentRed)
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.white)
                                .shadow(color: ColorTheme.pastelPink.opacity(0.2), radius: 15, x: 0, y: 8)
                        )
                        .padding(.horizontal, 24)
                    } else {
                        // Empty state
                        VStack(spacing: 20) {
                            Image(systemName: "chart.bar.xaxis")
                                .font(.system(size: 70))
                                .foregroundColor(ColorTheme.pastelPink)

                            Text("まだデータがありません")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(ColorTheme.textPrimary)

                            Text("スワイプ画面で記録を追加しましょう")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(ColorTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 80)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.white)
                                .shadow(color: ColorTheme.pastelPink.opacity(0.2), radius: 15, x: 0, y: 8)
                        )
                        .padding(.horizontal, 24)
                    }

                    Spacer()
                        .frame(height: 30)
                }
                .padding(.bottom, 20)
            }
        }
        .onAppear {
            viewModel.calculateStats(records: records)
        }
        .onChange(of: records) { oldValue, newValue in
            viewModel.calculateStats(records: newValue)
        }
    }
}

struct ModernStatCard: View {
    let title: String
    let amount: Double
    let color: Color
    let icon: String

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(ColorTheme.textSecondary)

                Text("¥\(Int(amount))")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(ColorTheme.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(color.opacity(0.2), lineWidth: 2)
                )
                .shadow(color: color.opacity(0.15), radius: 12, x: 0, y: 6)
        )
    }
}

#Preview {
    ModernDashboardView()
        .modelContainer(for: MoneyRecord.self, inMemory: true)
}
