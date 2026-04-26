//
//  ProfileView.swift
//  havi2.0
//
//  Perfil e Insights — segmento, churn, tendencia semanal, categorías, transacciones.
//

import SwiftUI
import Charts

struct ProfileView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                profileHeader
                modelToggle
                segmentCard
                if let churn = state.churnResult { churnCard(churn) }
                weeklyTrendChart
                spendingChart
                transactionsList
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 30)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }

    // MARK: - Encabezado de perfil

    private var profileHeader: some View {
        VStack(spacing: 8) {
            Image(systemName: state.customer?.avatar ?? "person.crop.circle")
                .font(.system(size: 70))
                .foregroundStyle(state.segment.color)
            Text(state.customer?.name ?? "—")
                .font(.system(size: 22, weight: .bold))
            Text("\(Int(state.customer?.edad ?? 0)) años · \(state.customer?.city ?? "—")")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }

    // MARK: - Selector de modelo de segmentación

    private var modelToggle: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "cpu.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Text("Modelo de Segmentación")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
                Spacer()
                // Live badge showing source (Core ML / heuristic)
                if let src = state.activeSegmentResult?.source {
                    Text(src == .coreML ? "Core ML" : "Heurística")
                        .font(.system(size: 10, weight: .semibold))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Capsule().fill(
                            src == .coreML
                                ? Color(red: 0.20, green: 0.75, blue: 0.55).opacity(0.15)
                                : Color.orange.opacity(0.15)
                        ))
                        .foregroundStyle(src == .coreML
                            ? Color(red: 0.20, green: 0.75, blue: 0.55)
                            : .orange)
                }
            }

            // Segmented picker
            HStack(spacing: 0) {
                ForEach(SegmentationModel.allCases, id: \.self) { model in
                    let isActive = state.segmentationModel == model
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            state.setSegmentationModel(model)
                        }
                    } label: {
                        VStack(spacing: 3) {
                            Text(model.displayName)
                                .font(.system(size: 13, weight: isActive ? .semibold : .regular))
                            Text(model.detail)
                                .font(.system(size: 10))
                                .foregroundStyle(isActive ? state.segment.color.opacity(0.8) : Color.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(isActive
                                    ? state.segment.color.opacity(0.12)
                                    : Color.clear)
                        )
                        .foregroundStyle(isActive ? state.segment.color : .secondary)
                    }
                    .buttonStyle(.plain)

                    if model != SegmentationModel.allCases.last {
                        Divider().frame(height: 30)
                    }
                }
            }
            .padding(4)
            .background(RoundedRectangle(cornerRadius: 14)
                .fill(Color(.tertiarySystemGroupedBackground)))

            // Confidence row
            if let result = state.activeSegmentResult {
                HStack(spacing: 6) {
                    Image(systemName: state.segment.icon)
                        .font(.system(size: 11))
                        .foregroundStyle(state.segment.color)
                    Text("Resultado: \(state.segment.title)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(state.segment.color)
                    Spacer()
                    Text("Confianza \(Int(result.confidence * 100))%")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18)
            .fill(Color(.secondarySystemGroupedBackground)))
    }

    // MARK: - Tarjeta de segmento

    private var segmentCard: some View {
        let seg = state.segment
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: seg.icon)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(seg.color))
                VStack(alignment: .leading, spacing: 2) {
                    Text(seg.title)
                        .font(.headline)
                    Text(seg.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            Text(seg.description)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            HStack {
                Image(systemName: "wand.and.stars")
                Text("Acción principal: ")
                    .foregroundStyle(.secondary)
                Text(seg.accionPrincipal)
                    .fontWeight(.semibold)
                    .foregroundStyle(seg.color)
            }
            .font(.system(size: 13))
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemGroupedBackground)))
    }

    // MARK: - Tarjeta de churn

    private func churnCard(_ churn: ChurnResult) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            // Encabezado
            HStack(spacing: 12) {
                Image(systemName: churn.riskIcon)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(churn.riskColor))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Riesgo de abandono")
                        .font(.headline)
                    Text(churn.sourceLabel)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(churn.riskLabel)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(churn.riskColor)
                    Text("\(Int(churn.confidence * 100))% confianza")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            // Factores de riesgo del cliente
            Text("Factores evaluados por el modelo")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)

            let factors = churnFactors()
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(factors, id: \.label) { factor in
                    ChurnFactorPill(label: factor.label,
                                    value: factor.value,
                                    isRisk: factor.isRisk)
                }
            }

            if churn.isAtRisk {
                Divider()
                HStack(spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(.yellow)
                    Text("Activa nómina, Hey Pro o un seguro para reducir este riesgo.")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(churn.isAtRisk ? churn.riskColor.opacity(0.4) : Color.clear,
                                lineWidth: 1.5)
                )
        )
    }

    private struct ChurnFactor { let label: String; let value: String; let isRisk: Bool }

    private func churnFactors() -> [ChurnFactor] {
        guard let c = state.customer else { return [] }
        return [
            ChurnFactor(label: "Días sin login",
                        value: "\(Int(c.diasDesdeUltimoLogin))d",
                        isRisk: c.diasDesdeUltimoLogin > 30),
            ChurnFactor(label: "Antigüedad",
                        value: "\(Int(c.antiguedad)) meses",
                        isRisk: c.antiguedad < 6),
            ChurnFactor(label: "Hey Pro",
                        value: c.heyPro == 1 ? "Sí" : "No",
                        isRisk: c.heyPro == 0),
            ChurnFactor(label: "Nómina",
                        value: c.nomina == 1 ? "Sí" : "No",
                        isRisk: c.nomina == 0),
            ChurnFactor(label: "Seguro",
                        value: c.seguro == 1 ? "Sí" : "No",
                        isRisk: c.seguro == 0),
            ChurnFactor(label: "Productos",
                        value: "\(Int(c.numProductos))",
                        isRisk: c.numProductos <= 1),
            ChurnFactor(label: "Score Buró",
                        value: "\(Int(c.scoreBuro))",
                        isRisk: c.scoreBuro < 550),
            ChurnFactor(label: "Remesas",
                        value: c.remesas == 1 ? "Sí" : "No",
                        isRisk: false),
        ]
    }

    // MARK: - Gráfico de tendencia semanal

    private var weeklyTrendChart: some View {
        let data = weeklyTrendData()

        return VStack(alignment: .leading, spacing: 10) {
            Text("Tendencia de gasto semanal")
                .font(.headline)

            if data.isEmpty {
                Text("Aún no hay suficientes datos.")
                    .foregroundStyle(.secondary)
                    .font(.callout)
                    .padding(20)
                    .frame(maxWidth: .infinity)
            } else {
                let topCategories = topSpendingCategories(from: data, limit: 4)

                Chart {
                    ForEach(topCategories, id: \.self) { cat in
                        ForEach(data.filter { $0.category == cat }) { point in
                            LineMark(
                                x: .value("Semana", point.weekLabel),
                                y: .value("Gasto", point.amount)
                            )
                            .foregroundStyle(by: .value("Categoría", cat))
                            .symbol(Circle().strokeBorder(lineWidth: 2))
                            .symbolSize(30)
                            AreaMark(
                                x: .value("Semana", point.weekLabel),
                                y: .value("Gasto", point.amount)
                            )
                            .foregroundStyle(by: .value("Categoría", cat))
                            .opacity(0.08)
                        }
                    }
                }
                .chartForegroundStyleScale(range: categoryColors(topCategories))
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel().font(.system(size: 10))
                        AxisGridLine()
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { val in
                        AxisValueLabel {
                            if let v = val.as(Double.self) {
                                Text(compactMXN(v)).font(.system(size: 10))
                            }
                        }
                        AxisGridLine()
                    }
                }
                .frame(height: 180)
                .padding(.top, 4)

                // Leyenda
                HStack(spacing: 12) {
                    ForEach(Array(topCategories.enumerated()), id: \.offset) { idx, cat in
                        HStack(spacing: 5) {
                            Circle()
                                .fill(legendColor(index: idx))
                                .frame(width: 8, height: 8)
                            Text(cat)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.top, 2)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemGroupedBackground)))
    }

    private func weeklyTrendData() -> [WeeklySpend] {
        let outflows = state.transactions.filter { $0.amount < 0 }
        let cal      = Calendar.current
        let now      = Date()
        var result: [WeeklySpend] = []
        let categories = Set(outflows.map { $0.category })

        for weekOffset in 0..<8 {
            let weekStart = cal.date(byAdding: .day, value: -(weekOffset * 7 + 6), to: now)!
            let weekEnd   = cal.date(byAdding: .day, value: -(weekOffset * 7),     to: now)!
            let label     = "S\(8 - weekOffset)"

            for cat in categories {
                let total = outflows
                    .filter { $0.category == cat && $0.date >= weekStart && $0.date <= weekEnd }
                    .reduce(0) { $0 + abs($1.amount) }
                if total > 0 {
                    result.append(WeeklySpend(weekLabel: label,
                                              weekIndex: 8 - weekOffset,
                                              category: cat,
                                              amount: total))
                }
            }
        }
        return result.sorted { $0.weekIndex < $1.weekIndex }
    }

    private func topSpendingCategories(from data: [WeeklySpend], limit: Int) -> [String] {
        Dictionary(grouping: data, by: { $0.category })
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .map { $0.key }
    }

    private func categoryColors(_ cats: [String]) -> [Color] {
        let palette: [Color] = [
            state.segment.color,
            Color(red: 0.95, green: 0.55, blue: 0.20),
            Color(red: 0.20, green: 0.75, blue: 0.55),
            Color(red: 0.20, green: 0.60, blue: 0.90)
        ]
        return cats.enumerated().map { (i, _) in palette[min(i, palette.count - 1)] }
    }

    private func legendColor(index: Int) -> Color {
        let palette: [Color] = [
            state.segment.color,
            Color(red: 0.95, green: 0.55, blue: 0.20),
            Color(red: 0.20, green: 0.75, blue: 0.55),
            Color(red: 0.20, green: 0.60, blue: 0.90)
        ]
        return palette[min(index, palette.count - 1)]
    }

    private func compactMXN(_ value: Double) -> String {
        value >= 1_000 ? "$\(Int(value / 1_000))k" : "$\(Int(value))"
    }

    // MARK: - Gráfico por categoría

    private var spendingChart: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Gasto por categoría")
                .font(.headline)
            let data = spendingData()
            if data.isEmpty {
                Text("Sin egresos registrados.")
                    .foregroundStyle(.secondary)
                    .font(.callout)
                    .padding(20)
                    .frame(maxWidth: .infinity)
            } else {
                Chart(data) { item in
                    BarMark(
                        x: .value("Monto", item.amount),
                        y: .value("Categoría", item.category)
                    )
                    .foregroundStyle(state.segment.color.gradient)
                    .annotation(position: .trailing) {
                        Text(item.amount.asMXN)
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(height: CGFloat(data.count) * 36 + 30)
                .chartXAxis(.hidden)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemGroupedBackground)))
    }

    private func spendingData() -> [SpendingPoint] {
        let outflows = state.transactions.filter { $0.amount < 0 }
        let grouped  = Dictionary(grouping: outflows, by: { $0.category })
        return grouped.map { (cat, txs) in
            SpendingPoint(category: cat, amount: txs.reduce(0) { $0 + abs($1.amount) })
        }
        .sorted { $0.amount > $1.amount }
    }

    // MARK: - Lista de transacciones

    private var transactionsList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Transacciones recientes")
                .font(.headline)
                .padding(.bottom, 4)

            ForEach(state.transactions.prefix(8)) { tx in
                HStack(spacing: 12) {
                    Image(systemName: tx.icon)
                        .font(.system(size: 16))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(tx.amount >= 0 ? Color.green : state.segment.color))

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(tx.merchant)
                                .font(.system(size: 14, weight: .semibold))
                            if tx.status == .no_procesada {
                                Text("FALLIDA")
                                    .font(.system(size: 9, weight: .bold))
                                    .padding(.horizontal, 5).padding(.vertical, 2)
                                    .background(Capsule().fill(Color.red))
                                    .foregroundStyle(.white)
                            }
                        }
                        Text(tx.category + " · " + tx.date.formatted(.dateTime.day().month()))
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(tx.amountFormatted)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(tx.amount >= 0 ? .green : .primary)
                }
                .padding(.vertical, 6)
                Divider()
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemGroupedBackground)))
    }
}

// MARK: - Churn factor pill

private struct ChurnFactorPill: View {
    let label: String
    let value: String
    let isRisk: Bool

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: isRisk ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                .font(.system(size: 12))
                .foregroundStyle(isRisk ? Color(red: 0.95, green: 0.55, blue: 0.20) : .green)
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.system(size: 12, weight: .semibold))
            }
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isRisk
                      ? Color(red: 0.95, green: 0.55, blue: 0.20).opacity(0.10)
                      : Color.green.opacity(0.08))
        )
    }
}

// MARK: - Structs de datos

private struct SpendingPoint: Identifiable {
    var id: String { category }
    let category: String
    let amount: Double
}

private struct WeeklySpend: Identifiable {
    var id: String { "\(weekLabel)-\(category)" }
    let weekLabel: String
    let weekIndex: Int
    let category: String
    let amount: Double
}

#Preview {
    let s = AppState()
    s.selectPersona(SampleData.personas[2])
    return ProfileView().environmentObject(s)
}
