//
//  AppState.swift
//  havi2.0
//
//  Estado central compartido en todas las pestañas.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {

    // MARK: - Estado publicado

    @Published var customer: Customer?
    @Published var segmentResult: SegmentResult?        // KMeans result
    @Published var userSegmentResult: SegmentResult?    // UserSegmenter result
    @Published var segmentationModel: SegmentationModel = .kMeans
    @Published var churnResult: ChurnResult?
    @Published var alerts: [ProactiveAlert] = []
    @Published var transactions: [Transaction] = []
    @Published var chatMessages: [ChatMessage] = []
    @Published var isTyping: Bool = false
    @Published var goals: [FinancialGoal] = []

    /// The active segment based on whichever segmentation model is selected.
    var segment: Segment {
        switch segmentationModel {
        case .kMeans:        return segmentResult?.segment     ?? .youngSaver
        case .userSegmenter: return userSegmentResult?.segment ?? .steadySaver
        }
    }

    /// The SegmentResult for the active model.
    var activeSegmentResult: SegmentResult? {
        switch segmentationModel {
        case .kMeans:        return segmentResult
        case .userSegmenter: return userSegmentResult
        }
    }

    // MARK: - Selección de persona

    func selectPersona(_ customer: Customer) {
        self.customer      = customer
        self.transactions  = SampleData.transactions(for: customer)

        // Run both segmentation models
        let segResult           = SegmentClassifier.shared.classify(customer)
        self.segmentResult      = segResult

        let userSegRes          = UserSegmenterClassifier.shared.classify(customer)
        self.userSegmentResult  = userSegRes

        let churnRes            = ChurnClassifier.shared.classify(customer)
        self.churnResult        = churnRes

        self.alerts = AlertsEngine.alerts(for: customer,
                                          segment: segment,   // uses active model
                                          churn: churnRes,
                                          transactions: transactions,
                                          goals: goals)
        seedChat(for: customer, segment: segment, churn: churnRes)
    }

    /// Switch the active segmentation model and refresh alerts accordingly.
    func setSegmentationModel(_ model: SegmentationModel) {
        segmentationModel = model
        refreshAlerts()
    }

    func reset() {
        customer            = nil
        segmentResult       = nil
        userSegmentResult   = nil
        segmentationModel   = .kMeans
        churnResult         = nil
        alerts              = []
        transactions        = []
        chatMessages        = []
        goals               = []
        isTyping            = false
    }

    // MARK: - Metas

    func addGoal(_ goal: FinancialGoal) {
        goals.append(goal)
        refreshAlerts()
    }

    func updateGoal(_ goal: FinancialGoal) {
        guard let idx = goals.firstIndex(where: { $0.id == goal.id }) else { return }
        goals[idx] = goal
        refreshAlerts()
    }

    func deleteGoal(id: UUID) {
        goals.removeAll { $0.id == id }
        refreshAlerts()
    }

    func contribute(_ amount: Double, to goalId: UUID) {
        guard let idx = goals.firstIndex(where: { $0.id == goalId }) else { return }
        goals[idx].savedAmount = min(goals[idx].savedAmount + amount,
                                     goals[idx].targetAmount)
        refreshAlerts()
    }

    func refreshAlerts() {
        guard let customer else { return }
        alerts = AlertsEngine.alerts(for: customer,
                                     segment: segment,       // uses active model
                                     churn: churnResult,
                                     transactions: transactions,
                                     goals: goals)
    }

    // MARK: - Chat

    private func seedChat(for customer: Customer, segment: Segment, churn: ChurnResult) {
        let nombre = customer.name.components(separatedBy: " ").first ?? ""
        let greeting: String

        if churn.isAtRisk && churn.confidence > 0.75 {
            greeting = "¡Hola \(nombre)! Noto que llevas \(Int(customer.diasDesdeUltimoLogin)) días sin actividad. ¿Te ayudo a sacar más provecho de Hey?"
        } else {
            switch segment {
            // ── KMeans ──────────────────────────────────────────────────
            case .creditOptimizer:
                greeting = "¡Hola \(nombre)! Veo que calificas para la Hey Black Card. ¿Quieres que te explique los beneficios?"
            case .atRisk:
                greeting = "¡Bienvenido de vuelta, \(nombre)! Ha pasado un tiempo. ¿Te hago un recorrido rápido de las novedades en Hey?"
            case .youngSaver:
                greeting = "¡Ey \(nombre)! Tus suscripciones te están costando \(youngSaverSubsTotal())/mes. ¿Te ayudo a optimizarlas?"
            case .creditReliant:
                greeting = "¡Hola \(nombre)! Tu utilización de crédito está alta. ¿Quieres que diseñemos un plan de pagos?"
            // ── UserSegmenter ────────────────────────────────────────────
            case .steadySaver:
                greeting = "¡Hola \(nombre)! Tus ahorros son constantes. ¿Sabías que con Inversión Hey puedes ganar hasta 10% anual? ¿Te lo muestro?"
            case .eliteWealth:
                greeting = "¡Bienvenido, \(nombre)! Tu perfil califica para Banca Privada Hey. ¿Quieres hablar con tu asesor dedicado?"
            case .lowEngagement:
                greeting = "¡Ey \(nombre)! Tenemos una promo exclusiva para ti: 5% cashback en tus próximas compras. ¿La activo ahora?"
            case .creditStress:
                greeting = "¡Hola \(nombre)! Detecto que tu crédito está bajo presión. ¿Quieres que diseñemos juntos un plan de pagos fijo para aliviar eso?"
            }
        }
        chatMessages = [ChatMessage(sender: .bot, text: greeting)]
    }

    private func youngSaverSubsTotal() -> String {
        transactions.filter { $0.kind == .cargoRecurrente }
            .reduce(0) { $0 + abs($1.amount) }
            .asMXN
    }

    // MARK: - Chat con Claude

    func sendUserMessage(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        chatMessages.append(.init(sender: .user, text: trimmed))
        isTyping = true

        Task {
            do {
                guard let customer else { throw ClaudeError.emptyHistory }

                let system = ClaudeService.systemPrompt(
                    customer:     customer,
                    segment:      segment,
                    churn:        churnResult,
                    transactions: transactions,
                    alerts:       alerts,
                    goals:        goals
                )
                let reply = try await ClaudeService.chat(systemPrompt: system,
                                                         history: chatMessages)
                isTyping = false
                chatMessages.append(.init(sender: .bot, text: reply))

            } catch ClaudeError.noAPIKey {
                isTyping = false
                chatMessages.append(.init(sender: .bot, text: keywordBot(trimmed)))

            } catch {
                isTyping = false
                chatMessages.append(.init(sender: .bot,
                    text: "Ocurrió un error: \(error.localizedDescription)"))
            }
        }
    }

    // MARK: - Bot de palabras clave (respaldo sin API key)

    private func keywordBot(_ text: String) -> String {
        let q   = text.lowercased()
        let seg = segment

        if q.contains("saldo") || q.contains("balance") || q.contains("cuánto tengo") {
            return "Tu saldo actual es \(customer?.saldoFormatted ?? "$0"). \(seg == .youngSaver ? "¿Quiero redondear tus gastos a ahorro?" : "¿Quieres un desglose por producto?")"
        }
        if q.contains("promo") || q.contains("oferta") || q.contains("descuento") {
            switch seg {
            // KMeans
            case .creditOptimizer: return "Estás preaprobado para la Hey Black Card sin anualidad el primer año, más 3% cashback en viajes."
            case .atRisk:          return "Reactiva esta semana y obtén $200 de cashback en tu próxima compra en Hey Shop."
            case .youngSaver:      return "Promo de primer inversor: invierte $1,000 y te igualamos los primeros $100. ¿Lo activo?"
            case .creditReliant:   return "Oferta de transferencia de saldo: mueve tu deuda de otro banco a Hey al 0% por 6 meses."
            // UserSegmenter
            case .steadySaver:     return "Activa Inversión Hey hoy y empieza a ganar 10% anual sobre tu ahorro. ¿Lo abro?"
            case .eliteWealth:     return "Promo exclusiva Banca Privada: sin comisiones por 12 meses y acceso a sala VIP en aeropuertos."
            case .lowEngagement:   return "Promo especial: 5% cashback en todas tus compras esta semana para reactivar tu cuenta."
            case .creditStress:    return "Plan 0% interés por 6 meses si consolidas tu deuda con Hey. ¿Te genero los detalles?"
            }
        }
        if q.contains("invertir") || q.contains("inversion") || q.contains("ahorr") {
            return "Hey Smart Investment te permite empezar desde $100. Con tu perfil (\(seg.title)), sugiero una mezcla conservadora para arrancar. ¿Lo abro?"
        }
        if q.contains("suscri") || q.contains("netflix") || q.contains("spotify") {
            let subs  = transactions.filter { $0.kind == .cargoRecurrente }
            let total = subs.reduce(0) { $0 + abs($1.amount) }
            return "Tienes \(subs.count) suscripciones activas por \(total.asMXN)/mes. La más cara es \(subs.max(by: { abs($0.amount) < abs($1.amount) })?.merchant ?? "—"). ¿Cancelas alguna?"
        }
        if q.contains("meta") || q.contains("objetivo") || q.contains("goal") {
            if goals.isEmpty { return "Aún no tienes metas. Ve a la pestaña Metas para crear una." }
            let g = goals.first!
            return "Tu meta '\(g.name)' va al \(g.progressFormatted) — faltan \(g.remainingAmount.asMXN)."
        }
        if q.contains("churn") || q.contains("riesgo") || q.contains("cancelar cuenta") {
            if let c = churnResult {
                return c.isAtRisk
                    ? "Detectamos que podrías estar en riesgo de abandono (\(c.riskLabel)). ¿Quieres ver qué productos te pueden ayudar a quedarte?"
                    : "Tu nivel de riesgo de abandono es bajo. ¡Sigue así!"
            }
        }
        if q.contains("fallo") || q.contains("rechazado") || q.contains("pago fallido") {
            if let f = transactions.first(where: { $0.status == .no_procesada }) {
                return "Veo que tu pago en \(f.merchant) (\(f.amountFormatted)) no se procesó. La causa más común es el switch de pagos en línea. ¿Lo activo?"
            }
            return "Todas tus transacciones recientes se ven bien. ¿Quieres bloquear tu tarjeta por precaución?"
        }
        return "Puedo ayudarte con saldo, promociones, suscripciones, inversiones, metas y seguridad. ¿Qué necesitas? (Agrega tu API key de Anthropic en ClaudeService.swift para activar el chat con IA.)"
    }
}
