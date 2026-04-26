//
//  PersonaPickerView.swift
//  havi2.0
//
//  Pantalla de inicio — elige una persona de demo o crea tu propio perfil.
//

import SwiftUI

struct PersonaPickerView: View {
    @EnvironmentObject var state: AppState
    @State private var showCustomProfile = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.10, green: 0.06, blue: 0.30),
                                    Color(red: 0.30, green: 0.10, blue: 0.55)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    header

                    // Perfiles de demo
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(text: "Perfiles de demostración")
                        VStack(spacing: 14) {
                            ForEach(SampleData.personas) { p in
                                PersonaCard(customer: p) {
                                    withAnimation(.spring()) {
                                        state.selectPersona(p)
                                    }
                                }
                            }
                        }
                    }

                    // Separador
                    HStack {
                        Rectangle().fill(Color.white.opacity(0.15)).frame(height: 1)
                        Text("O")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.4))
                            .padding(.horizontal, 10)
                        Rectangle().fill(Color.white.opacity(0.15)).frame(height: 1)
                    }

                    // Perfil personalizado
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(text: "Prueba con tus propios datos")
                        CustomProfileCard {
                            showCustomProfile = true
                        }
                    }

                    footer
                }
                .padding(.horizontal, 20)
                .padding(.top, 50)
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showCustomProfile) {
            CustomProfileView()
                .environmentObject(state)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "sparkles")
                .font(.system(size: 38, weight: .bold))
                .foregroundStyle(.white)
                .padding(20)
                .background(Circle().fill(Color.white.opacity(0.15)))

            Text("Havi")
                .font(.system(size: 44, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text("Tu co-piloto financiero predictivo")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))

            Text("Elige un perfil para ver Havi en acción")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.6))
                .padding(.top, 4)
        }
    }

    // MARK: - Footer

    private var footer: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "lock.shield.fill")
                Text("Inferencia local · Core ML")
            }
            .font(.caption)
            .foregroundStyle(.white.opacity(0.6))

            HStack(spacing: 6) {
                Image(systemName: "cpu")
                Text("Segmentación KMeans + Predicción de Churn")
            }
            .font(.caption)
            .foregroundStyle(.white.opacity(0.45))
        }
        .padding(.top, 4)
    }
}

// MARK: - Section label

private struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.white.opacity(0.5))
            .textCase(.uppercase)
            .tracking(0.8)
            .padding(.leading, 4)
    }
}

// MARK: - Persona card

private struct PersonaCard: View {
    let customer: Customer
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: customer.avatar)
                    .font(.system(size: 32))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(Circle().fill(Color.white.opacity(0.18)))

                VStack(alignment: .leading, spacing: 4) {
                    Text(customer.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("\(Int(customer.edad)) años · \(customer.city) · \(customer.ingresoFormatted)/mes")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.7))
                    HStack(spacing: 8) {
                        TagPill(text: "Score \(Int(customer.scoreBuro))")
                        TagPill(text: "Util. \(Int(customer.utilizacionPct*100))%")
                        if customer.heyPro == 1 { TagPill(text: "Hey Pro") }
                    }
                    .padding(.top, 2)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Custom profile card

private struct CustomProfileCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Color(red: 0.65, green: 0.45, blue: 1.0))
                    .frame(width: 54, height: 54)
                    .background(Circle().fill(Color.white.opacity(0.10)))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Crear perfil personalizado")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Ingresa tus propios datos para probar ambos modelos")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.65))
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        TagPill(text: "KMeans")
                        TagPill(text: "Churn")
                        TagPill(text: "Personalizado")
                    }
                    .padding(.top, 2)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color(red: 0.65, green: 0.45, blue: 1.0).opacity(0.4), lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tag pill

private struct TagPill: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(Color.white.opacity(0.18)))
    }
}

#Preview {
    PersonaPickerView().environmentObject(AppState())
}
