//
//  HomeView.swift
//  havi2.0
//
//  Panel principal: saludo, balance, segmento, riesgo de churn, metas y alertas.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                greetingHeader
                balanceCard
                segmentBanner
                if let churn = state.churnResult { churnBanner(churn) }
                if !state.goals.isEmpty { goalsStrip }
                alertsSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 30)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }

    // MARK: - Encabezado

    private var greetingHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(saludoHora())
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                Text(state.customer?.name.components(separatedBy: " ").first ?? "Amigo")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
            }
            Spacer()
            Button {
                state.reset()
            } label: {
                Image(systemName: "arrow.left.arrow.right.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.tint)
            }
        }
        .padding(.top, 4)
    }

    private func saludoHora() -> String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5..<12:  return "Buenos días,"
        case 12..<18: return "Buenas tardes,"
        default:      return "Buenas noches,"
        }
    }

    // MARK: - Tarjeta de balance

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Saldo total")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
            Text(state.customer?.saldoFormatted ?? "$0")
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
            HStack(spacing: 16) {
                MiniMetric(label: "Ingreso/mes",
                           value: state.customer?.ingresoFormatted ?? "—")
                MiniMetric(label: "Score",
                           value: "\(Int(state.customer?.scoreBuro ?? 0))")
                MiniMetric(label: "Util.",
                           value: "\(Int((state.customer?.utilizacionPct ?? 0)*100))%")
            }
            .padding(.top, 6)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Color(red: 0.30, green: 0.18, blue: 0.65),
                                    Color(red: 0.55, green: 0.25, blue: 0.85)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    // MARK: - Banner de segmento

    private var segmentBanner: some View {
        let seg    = state.segment
        let result = state.segmentResult
        return HStack(spacing: 12) {
            Image(systemName: seg.icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(Circle().fill(seg.color))

            VStack(alignment: .leading, spacing: 2) {
                Text("Segmento: \(seg.title)")
                    .font(.system(size: 15, weight: .semibold))
                Text(seg.subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let r = result {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(Int(r.confidence * 100))%")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(seg.color)
                    Text(r.sourceLabel)
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemGroupedBackground)))
    }

    // MARK: - Banner de churn

    private func churnBanner(_ churn: ChurnResult) -> some View {
        HStack(spacing: 12) {
            Image(systemName: churn.riskIcon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(Circle().fill(churn.riskColor))

            VStack(alignment: .leading, spacing: 2) {
                Text("Predicción de abandono")
                    .font(.system(size: 14, weight: .semibold))
                Text(churn.isAtRisk
                     ? "\(churn.riskLabel) · Tomar acción recomendada"
                     : "\(churn.riskLabel) · Perfil estable")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(churn.confidence * 100))%")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(churn.riskColor)
                Text(churn.sourceLabel)
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(churn.isAtRisk ? churn.riskColor.opacity(0.35) : Color.clear, lineWidth: 1.5)
                )
        )
    }

    // MARK: - Tira de metas

    private var goalsStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Mis metas")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                let done = state.goals.filter { $0.isCompleted }.count
                if done > 0 {
                    Text("\(done) completada\(done == 1 ? "" : "s")")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Capsule().fill(.green))
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(state.goals) { goal in
                        GoalMiniCard(goal: goal)
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 4)
            }
        }
    }

    // MARK: - Sección de alertas

    private var alertsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Alertas proactivas")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                Text("\(state.alerts.count)")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Capsule().fill(Color.accentColor))
            }
            .padding(.top, 4)

            if state.alerts.isEmpty {
                emptyState
            } else {
                ForEach(state.alerts) { alert in
                    AlertCard(alert: alert)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.seal.fill")
                .font(.largeTitle)
                .foregroundStyle(.green)
            Text("Todo en orden — Havi está monitoreando en segundo plano.")
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(30)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemGroupedBackground)))
    }
}

// MARK: - MiniMetric

private struct MiniMetric: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.7))
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
        }
    }
}

// MARK: - AlertCard

struct AlertCard: View {
    let alert: ProactiveAlert
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: alert.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(alert.color))

                VStack(alignment: .leading, spacing: 4) {
                    Text(alert.title)
                        .font(.system(size: 15, weight: .semibold))
                    Text(alert.message)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            HStack {
                Button { } label: {
                    Text(alert.ctaLabel)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(alert.color))
                }
                Spacer()
                Button {
                    withAnimation { expanded.toggle() }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "info.circle")
                        Text("¿Por qué?")
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                }
            }

            if expanded {
                Text("Disparador: " + alert.triggerEvent)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(.tertiarySystemGroupedBackground)))
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color(.secondarySystemGroupedBackground)))
    }
}

// MARK: - GoalMiniCard

struct GoalMiniCard: View {
    let goal: FinancialGoal

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: goal.category.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(goal.category.color))
                Text(goal.name)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(.tertiarySystemGroupedBackground)).frame(height: 6)
                    Capsule()
                        .fill(goal.isCompleted ? Color.green : goal.category.color)
                        .frame(width: geo.size.width * goal.progress, height: 6)
                }
            }
            .frame(height: 6)
            HStack {
                Text(goal.progressFormatted)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(goal.isCompleted ? .green : goal.category.color)
                Spacer()
                Text(goal.isCompleted ? "¡Lista!" : "\(goal.daysRemaining)d")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .frame(width: 160)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(.secondarySystemGroupedBackground)))
    }
}

#Preview {
    let s = AppState()
    s.selectPersona(SampleData.personas[2])
    s.addGoal(FinancialGoal(name: "Fondo de Emergencia", category: .emergencia,
                             targetAmount: 30_000, savedAmount: 12_000,
                             deadline: Calendar.current.date(byAdding: .month, value: 4, to: Date())!))
    return HomeView().environmentObject(s)
}
