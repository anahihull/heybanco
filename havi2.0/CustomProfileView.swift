//
//  CustomProfileView.swift
//  havi2.0
//
//  Formulario de 4 pasos para crear un perfil personalizado
//  que alimenta tanto el modelo KMeans como el modelo de churn.
//

import SwiftUI

struct CustomProfileView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss

    // Paso actual del formulario
    @State private var step = 1
    private let totalSteps  = 4

    // ── Paso 1: Información básica ───────────────────────────────────────
    @State private var nombre     = ""
    @State private var ciudad     = ""
    @State private var edadText   = ""
    @State private var ingresoText = ""

    // ── Paso 2: Finanzas ─────────────────────────────────────────────────
    @State private var saldoText       = ""
    @State private var numProdText     = "2"
    @State private var scoreText       = ""
    @State private var utilizacionText = ""
    @State private var antiguedadText  = ""

    // ── Paso 3: Productos Hey ────────────────────────────────────────────
    @State private var heyPro  = false
    @State private var nomina  = false
    @State private var remesas = false
    @State private var shop    = false
    @State private var seguro  = false

    // ── Paso 4: Comportamiento ───────────────────────────────────────────
    @State private var diasLoginText = "0"
    @State private var atipico       = false

    // Avatar seleccionado
    @State private var selectedAvatar = "person.crop.circle.fill"
    private let avatarOptions = [
        "person.crop.circle.fill",
        "person.crop.circle.fill.badge.checkmark",
        "person.crop.circle.badge.exclamationmark",
        "person.fill",
        "graduationcap.fill",
        "briefcase.fill"
    ]

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.10, green: 0.06, blue: 0.30),
                                        Color(red: 0.30, green: 0.10, blue: 0.55)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    progressBar
                    stepContent
                    navigationButtons
                }
            }
            .navigationTitle("Perfil personalizado")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
        }
    }

    // MARK: - Progress bar

    private var progressBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                ForEach(1...totalSteps, id: \.self) { i in
                    Capsule()
                        .fill(i <= step ? Color.white : Color.white.opacity(0.25))
                        .frame(height: 4)
                        .animation(.spring(), value: step)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            Text("Paso \(step) de \(totalSteps): \(stepTitle)")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))
                .padding(.bottom, 8)
        }
    }

    private var stepTitle: String {
        switch step {
        case 1: return "Información básica"
        case 2: return "Finanzas y productos"
        case 3: return "Servicios Hey"
        case 4: return "Comportamiento"
        default: return ""
        }
    }

    // MARK: - Step content

    @ViewBuilder
    private var stepContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                switch step {
                case 1: step1View
                case 2: step2View
                case 3: step3View
                case 4: step4View
                default: EmptyView()
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
    }

    // ── Paso 1 ────────────────────────────────────────────────────────────

    private var step1View: some View {
        VStack(spacing: 16) {
            // Avatar picker
            VStack(spacing: 10) {
                Text("Elige un avatar")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                HStack(spacing: 14) {
                    ForEach(avatarOptions, id: \.self) { av in
                        Button {
                            withAnimation(.spring(response: 0.3)) { selectedAvatar = av }
                        } label: {
                            Image(systemName: av)
                                .font(.system(size: 30))
                                .foregroundStyle(.white)
                                .frame(width: 52, height: 52)
                                .background(Circle().fill(
                                    selectedAvatar == av
                                        ? Color.white.opacity(0.35)
                                        : Color.white.opacity(0.10)
                                ))
                                .overlay(
                                    Circle()
                                        .stroke(selectedAvatar == av ? Color.white : Color.clear, lineWidth: 2)
                                )
                        }
                    }
                }
            }
            .padding(.bottom, 4)

            GlassField(label: "Nombre completo", text: $nombre,
                       placeholder: "ej. María López", keyboard: .default)
            GlassField(label: "Ciudad", text: $ciudad,
                       placeholder: "ej. Ciudad de México", keyboard: .default)
            GlassField(label: "Edad", text: $edadText,
                       placeholder: "ej. 28", keyboard: .numberPad)
            GlassField(label: "Ingreso mensual (MXN)", text: $ingresoText,
                       placeholder: "ej. 25000", keyboard: .decimalPad)
        }
    }

    // ── Paso 2 ────────────────────────────────────────────────────────────

    private var step2View: some View {
        VStack(spacing: 16) {
            GlassField(label: "Saldo actual (MXN)", text: $saldoText,
                       placeholder: "ej. 12000", keyboard: .decimalPad)
            GlassField(label: "Número de productos bancarios", text: $numProdText,
                       placeholder: "ej. 3", keyboard: .numberPad)
            GlassField(label: "Score Buró de Crédito", text: $scoreText,
                       placeholder: "ej. 680", keyboard: .numberPad)
            GlassField(label: "Utilización de crédito (%)", text: $utilizacionText,
                       placeholder: "ej. 35  →  significa 35%", keyboard: .decimalPad)
            GlassField(label: "Antigüedad en Hey (meses)", text: $antiguedadText,
                       placeholder: "ej. 18", keyboard: .numberPad)

            InfoNote(text: "Score Buró: 300–850. Utilización recomendada: menos del 30%.")
        }
    }

    // ── Paso 3 ────────────────────────────────────────────────────────────

    private var step3View: some View {
        VStack(spacing: 14) {
            Text("Indica los productos que tiene este perfil")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)

            GlassToggle(label: "Hey Pro", subtitle: "Suscripción premium activa", value: $heyPro)
            GlassToggle(label: "Nómina domiciliada", subtitle: "Recibe su sueldo en Hey", value: $nomina)
            GlassToggle(label: "Remesas", subtitle: "Envía o recibe dinero del extranjero", value: $remesas)
            GlassToggle(label: "Hey Shop", subtitle: "Compras en la plataforma Hey", value: $shop)
            GlassToggle(label: "Seguro", subtitle: "Tiene al menos un seguro activo", value: $seguro)

            InfoNote(text: "Cada producto reduce el riesgo de abandono predicho por el modelo.")
        }
    }

    // ── Paso 4 ────────────────────────────────────────────────────────────

    private var step4View: some View {
        VStack(spacing: 16) {
            GlassField(label: "Días desde último inicio de sesión", text: $diasLoginText,
                       placeholder: "ej. 5", keyboard: .numberPad)

            GlassToggle(label: "Patrón de uso atípico",
                        subtitle: "Actividad inusual detectada",
                        value: $atipico)

            InfoNote(text: "Más de 30 días sin login es uno de los principales indicadores de churn en el modelo.")

            // Resumen antes de crear
            if step == 4 { summaryCard }
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Resumen del perfil")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)

            let rows: [(String, String)] = [
                ("Nombre",     nombre.isEmpty ? "—" : nombre),
                ("Ciudad",     ciudad.isEmpty ? "—" : ciudad),
                ("Edad",       edadText.isEmpty ? "—" : "\(edadText) años"),
                ("Ingreso",    ingresoText.isEmpty ? "—" : "\(ingresoText) MXN/mes"),
                ("Saldo",      saldoText.isEmpty ? "—" : "\(saldoText) MXN"),
                ("Score",      scoreText.isEmpty ? "—" : scoreText),
                ("Utilización",utilizacionText.isEmpty ? "—" : "\(utilizacionText)%"),
                ("Antigüedad", antiguedadText.isEmpty ? "—" : "\(antiguedadText) meses"),
                ("Productos",  numProdText),
                ("Hey Pro",    heyPro ? "Sí" : "No"),
                ("Nómina",     nomina ? "Sí" : "No"),
            ]

            ForEach(rows, id: \.0) { row in
                HStack {
                    Text(row.0).foregroundStyle(.white.opacity(0.65))
                    Spacer()
                    Text(row.1).foregroundStyle(.white).fontWeight(.medium)
                }
                .font(.system(size: 13))
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.10)))
    }

    // MARK: - Navigation buttons

    private var navigationButtons: some View {
        HStack(spacing: 14) {
            if step > 1 {
                Button {
                    withAnimation(.spring()) { step -= 1 }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                        Text("Atrás")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Capsule().fill(Color.white.opacity(0.15)))
                }
            }

            if step < totalSteps {
                Button {
                    withAnimation(.spring()) { step += 1 }
                } label: {
                    HStack(spacing: 6) {
                        Text("Continuar")
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Capsule().fill(Color.white.opacity(0.30)))
                }
                .disabled(!canProceed)
                .opacity(canProceed ? 1 : 0.4)
            } else {
                Button { createProfile() } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Crear perfil")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        Capsule().fill(
                            LinearGradient(colors: [Color(red: 0.40, green: 0.25, blue: 0.90),
                                                    Color(red: 0.65, green: 0.30, blue: 0.90)],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                    )
                }
                .disabled(!canProceed)
                .opacity(canProceed ? 1 : 0.4)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial)
    }

    // MARK: - Validation

    private var canProceed: Bool {
        switch step {
        case 1: return !nombre.isEmpty && !ciudad.isEmpty
                    && !(Double(edadText) ?? 0 == 0)
                    && !(Double(ingresoText) ?? 0 == 0)
        case 2: return !(Double(saldoText) ?? -1 < 0)
                    && !(Int(numProdText) ?? 0 == 0)
                    && !(Double(scoreText) ?? 0 == 0)
                    && !(Double(utilizacionText) ?? -1 < 0)
                    && !(Double(antiguedadText) ?? -1 < 0)
        case 3: return true
        case 4: return !(Double(diasLoginText) ?? -1 < 0)
        default: return false
        }
    }

    // MARK: - Build & select customer

    private func createProfile() {
        let customer = Customer(
            id:                   UUID(),
            name:                 nombre,
            avatar:               selectedAvatar,
            city:                 ciudad,
            edad:                 Double(edadText)       ?? 25,
            ingresoMensual:       Double(ingresoText)    ?? 0,
            saldoActual:          Double(saldoText)      ?? 0,
            numProductos:         Double(numProdText)    ?? 2,
            scoreBuro:            Double(scoreText)      ?? 600,
            utilizacionPct:       (Double(utilizacionText) ?? 0) / 100,
            diasDesdeUltimoLogin: Double(diasLoginText)  ?? 0,
            atipico:              atipico ? 1 : 0,
            antiguedad:           Double(antiguedadText) ?? 12,
            heyPro:               heyPro  ? 1 : 0,
            nomina:               nomina  ? 1 : 0,
            remesas:              remesas ? 1 : 0,
            shop:                 shop    ? 1 : 0,
            seguro:               seguro  ? 1 : 0
        )
        withAnimation(.spring()) {
            state.selectPersona(customer)
        }
        dismiss()
    }
}

// MARK: - Reusable glass components

private struct GlassField: View {
    let label: String
    @Binding var text: String
    let placeholder: String
    let keyboard: UIKeyboardType

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.65))
                .textCase(.uppercase)
                .tracking(0.5)

            TextField(placeholder, text: $text)
                .keyboardType(keyboard)
                .font(.system(size: 15))
                .foregroundStyle(.white)
                .tint(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.20), lineWidth: 1)
                        )
                )
        }
    }
}

private struct GlassToggle: View {
    let label: String
    let subtitle: String
    @Binding var value: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Toggle("", isOn: $value)
                .labelsHidden()
                .tint(Color(red: 0.55, green: 0.35, blue: 0.95))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(value ? Color.white.opacity(0.35) : Color.white.opacity(0.12),
                                lineWidth: 1)
                )
        )
    }
}

private struct InfoNote: View {
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "info.circle")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.5))
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.5))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview {
    CustomProfileView().environmentObject(AppState())
}
