//
//  GoalsView.swift
//  havi2.0
//
//  Pestaña de metas — define objetivos, rastrea el progreso y celebra los logros.
//

import SwiftUI

struct GoalsView: View {
    @EnvironmentObject var state: AppState
    @State private var showingAddSheet = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                headerRow
                if state.goals.isEmpty {
                    emptyState
                } else {
                    ForEach(state.goals) { goal in
                        GoalCard(goal: goal)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 30)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .sheet(isPresented: $showingAddSheet) {
            AddGoalSheet()
                .environmentObject(state)
        }
    }

    // MARK: - Encabezado

    private var headerRow: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Mis Metas")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                if !state.goals.isEmpty {
                    let done = state.goals.filter { $0.isCompleted }.count
                    Text("\(done) de \(state.goals.count) completada\(done == 1 ? "" : "s")")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button { showingAddSheet = true } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(state.segment.color)
            }
        }
        .padding(.top, 4)
    }

    // MARK: - Estado vacío

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "target")
                .font(.system(size: 52))
                .foregroundStyle(state.segment.color.opacity(0.7))
            Text("Sin metas aún")
                .font(.system(size: 20, weight: .bold))
            Text("Define un objetivo — ahorro, pago de deuda, fondo de emergencia — y Havi rastreará tu progreso automáticamente.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            Button { showingAddSheet = true } label: {
                Label("Agregar mi primera meta", systemImage: "plus")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(state.segment.color))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(36)
        .background(RoundedRectangle(cornerRadius: 22).fill(Color(.secondarySystemGroupedBackground)))
    }
}

// MARK: - Tarjeta de meta

struct GoalCard: View {
    @EnvironmentObject var state: AppState
    let goal: FinancialGoal

    @State private var showContributeSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            // Encabezado
            HStack(spacing: 12) {
                Image(systemName: goal.category.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(goal.category.color))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(goal.name)
                            .font(.system(size: 15, weight: .semibold))
                        if goal.isCompleted {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(.green)
                                .font(.caption)
                        }
                    }
                    Text(goal.category.rawValue)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(goal.progressFormatted)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(goal.isCompleted ? .green : goal.category.color)
                    if !goal.isCompleted {
                        Text("\(goal.daysRemaining)d restantes")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // Barra de progreso
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(.tertiarySystemGroupedBackground))
                        .frame(height: 10)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(goal.isCompleted ? Color.green : goal.category.color)
                        .frame(width: geo.size.width * goal.progress, height: 10)
                        .animation(.spring(response: 0.5), value: goal.progress)
                }
            }
            .frame(height: 10)

            // Fila de montos
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ahorrado")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(goal.savedAmount.asMXN)
                        .font(.system(size: 14, weight: .semibold))
                }
                Spacer()
                VStack(alignment: .center, spacing: 2) {
                    Text("Faltante")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(goal.remainingAmount.asMXN)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(goal.isCompleted ? .green : .primary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Objetivo")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(goal.targetAmount.asMXN)
                        .font(.system(size: 14, weight: .semibold))
                }
            }

            // Acciones
            if !goal.isCompleted {
                HStack(spacing: 10) {
                    Button { showContributeSheet = true } label: {
                        Label("Agregar fondos", systemImage: "plus.circle")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(goal.category.color))
                    }
                    Spacer()
                    Button(role: .destructive) {
                        withAnimation { state.deleteGoal(id: goal.id) }
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color(.secondarySystemGroupedBackground)))
        .sheet(isPresented: $showContributeSheet) {
            ContributeSheet(goal: goal).environmentObject(state)
        }
    }
}

// MARK: - Hoja para agregar fondos

private struct ContributeSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    let goal: FinancialGoal

    @State private var amountText = ""
    @FocusState private var focused: Bool

    var amount: Double { Double(amountText) ?? 0 }
    var isValid: Bool  { amount > 0 && amount <= goal.remainingAmount }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Meta: \(goal.name)")
                            .font(.headline)
                        Text("Faltante: \(goal.remainingAmount.asMXN)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                Section("Monto (MXN)") {
                    TextField("ej. 1000", text: $amountText)
                        .keyboardType(.decimalPad)
                        .focused($focused)
                }
                Section {
                    HStack(spacing: 10) {
                        ForEach([500.0, 1000.0, 5000.0], id: \.self) { quick in
                            Button(quick.asMXN) {
                                amountText = String(Int(quick))
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color(.tertiarySystemGroupedBackground)))
                            .foregroundStyle(.primary)
                        }
                    }
                } header: {
                    Text("Agregar rápido")
                }
            }
            .navigationTitle("Agregar Fondos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        state.contribute(amount, to: goal.id)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
            .onAppear { focused = true }
        }
    }
}

// MARK: - Hoja para agregar meta

struct AddGoalSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss

    @State private var name        = ""
    @State private var category    = FinancialGoal.Category.ahorro
    @State private var targetText  = ""
    @State private var savedText   = ""
    @State private var deadline    = Calendar.current.date(byAdding: .month, value: 6, to: Date()) ?? Date()

    var target: Double { Double(targetText) ?? 0 }
    var saved:  Double { Double(savedText)  ?? 0 }
    var isValid: Bool  { !name.isEmpty && target > 0 }

    var body: some View {
        NavigationStack {
            Form {
                Section("Detalles de la meta") {
                    TextField("Nombre de la meta", text: $name)
                    Picker("Categoría", selection: $category) {
                        ForEach(FinancialGoal.Category.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                }
                Section("Montos (MXN)") {
                    TextField("Monto objetivo", text: $targetText)
                        .keyboardType(.decimalPad)
                    TextField("Ya ahorrado (opcional)", text: $savedText)
                        .keyboardType(.decimalPad)
                }
                Section("Fecha límite") {
                    DatePicker("Para el", selection: $deadline,
                               in: Date()..., displayedComponents: .date)
                }
                if target > 0 && !savedText.isEmpty {
                    Section {
                        let progress = min(saved / target, 1.0)
                        Text("Inicias al \(Int(progress * 100))% — faltan \((target - saved).asMXN)")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Nueva Meta")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Agregar") {
                        state.addGoal(FinancialGoal(
                            name: name,
                            category: category,
                            targetAmount: target,
                            savedAmount: min(saved, target),
                            deadline: deadline
                        ))
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

#Preview {
    let s = AppState()
    s.selectPersona(SampleData.personas[2])
    s.addGoal(FinancialGoal(name: "Fondo de Emergencia",
                             category: .emergencia,
                             targetAmount: 30_000,
                             savedAmount: 12_500,
                             deadline: Calendar.current.date(byAdding: .month, value: 4, to: Date())!))
    s.addGoal(FinancialGoal(name: "MacBook Pro",
                             category: .compra,
                             targetAmount: 45_000,
                             savedAmount: 8_000,
                             deadline: Calendar.current.date(byAdding: .month, value: 8, to: Date())!))
    return GoalsView().environmentObject(s)
}
