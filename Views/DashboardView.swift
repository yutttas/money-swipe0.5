//
//  DashboardView.swift
//  MoneySwipe
//
//  Dashboard screen with stats and charts
//

import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var records: [MoneyRecord]
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    // Stats cards
                    HStack(spacing: 15) {
                        StatCard(
                            title: "我慢した",
                            amount: viewModel.totalSaved,
                            color: .green,
                            icon: "checkmark.circle.fill"
                        )

                        StatCard(
                            title: "使った",
                            amount: viewModel.totalSpent,
                            color: .red,
                            icon: "creditcard.fill"
                        )
                    }
                    .padding(.horizontal)

                    // Savings rate
                    VStack(spacing: 10) {
                        Text("今月の節約率")
                            .font(.headline)
                            .foregroundColor(.secondary)

                        Text(String(format: "%.1f%%", viewModel.savingsRate))
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.blue)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color.blue.opacity(0.1))
                    )
                    .padding(.horizontal)

                    // Chart
                    if viewModel.totalSaved > 0 || viewModel.totalSpent > 0 {
                        VStack(alignment: .leading, spacing: 15) {
                            Text("今月の内訳")
                                .font(.headline)
                                .padding(.horizontal)

                            Chart {
                                BarMark(
                                    x: .value("Type", "我慢した"),
                                    y: .value("Amount", viewModel.totalSaved)
                                )
                                .foregroundStyle(.green)
                                .annotation(position: .top) {
                                    Text("¥\(Int(viewModel.totalSaved))")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                }

                                BarMark(
                                    x: .value("Type", "使った"),
                                    y: .value("Amount", viewModel.totalSpent)
                                )
                                .foregroundStyle(.red)
                                .annotation(position: .top) {
                                    Text("¥\(Int(viewModel.totalSpent))")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                            }
                            .frame(height: 250)
                            .padding(.horizontal)
                        }
                        .padding(.vertical)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.gray.opacity(0.05))
                        )
                        .padding(.horizontal)

                        // Pie chart
                        VStack(alignment: .leading, spacing: 15) {
                            Text("割合")
                                .font(.headline)
                                .padding(.horizontal)

                            Chart {
                                SectorMark(
                                    angle: .value("Amount", viewModel.totalSaved),
                                    innerRadius: .ratio(0.5),
                                    angularInset: 2
                                )
                                .foregroundStyle(.green)
                                .annotation(position: .overlay) {
                                    Text("我慢")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .fontWeight(.bold)
                                }

                                SectorMark(
                                    angle: .value("Amount", viewModel.totalSpent),
                                    innerRadius: .ratio(0.5),
                                    angularInset: 2
                                )
                                .foregroundStyle(.red)
                                .annotation(position: .overlay) {
                                    Text("浪費")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .fontWeight(.bold)
                                }
                            }
                            .frame(height: 250)
                            .padding(.horizontal)
                        }
                        .padding(.vertical)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.gray.opacity(0.05))
                        )
                        .padding(.horizontal)
                    } else {
                        VStack(spacing: 15) {
                            Image(systemName: "chart.bar.xaxis")
                                .font(.system(size: 60))
                                .foregroundColor(.gray.opacity(0.5))

                            Text("データがありません")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            Text("スワイプ画面で記録を追加しましょう")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    }

                    Spacer()
                }
                .padding(.top, 20)
            }
            .navigationTitle("ダッシュボード")
            .onAppear {
                viewModel.calculateStats(records: records)
            }
            .onChange(of: records) { oldValue, newValue in
                viewModel.calculateStats(records: newValue)
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let amount: Double
    let color: Color
    let icon: String

    var body: some View {
        VStack(spacing: 15) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text("¥\(Int(amount))")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(color.opacity(0.1))
        )
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: MoneyRecord.self, inMemory: true)
}
