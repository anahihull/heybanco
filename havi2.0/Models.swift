//
//  Models.swift
//  havi2.0
//
//  Modelos de datos para Havi — Co-piloto financiero
//

import Foundation
import SwiftUI

// MARK: - Customer Profile

struct Customer: Identifiable, Hashable {
    let id: UUID
    var name: String
    var avatar: String           // SF Symbol name
    var city: String

    // ── KMeans (8 features) ──────────────────────────────────────────────
    var edad: Double             // edad en años
    var ingresoMensual: Double   // ingreso mensual MXN
    var saldoActual: Double      // saldo actual MXN
    var numProductos: Double     // número de productos bancarios
    var scoreBuro: Double        // score de buró
    var utilizacionPct: Double   // utilización de crédito 0..1
    var diasDesdeUltimoLogin: Double
    var atipico: Double          // 0 o 1 — patrón atípico

    // ── Churn (campos adicionales) ───────────────────────────────────────
    var antiguedad: Double       // antigüedad en meses
    var heyPro: Double           // 0 o 1 — tiene Hey Pro
    var nomina: Double           // 0 o 1 — domicilia nómina
    var remesas: Double          // 0 o 1 — usa remesas
    var shop: Double             // 0 o 1 — usa Hey Shop
    var seguro: Double           // 0 o 1 — tiene seguro

    // ── Feature vectors ─────────────────────────────────────────────────

    /// 8 features en el orden exacto que espera el modelo KMeans.
    var kmeansFeatures: [Double] {
        [edad, ingresoMensual, saldoActual, numProductos,
         scoreBuro, utilizacionPct, diasDesdeUltimoLogin, atipico]
    }

    /// 10 features en el orden exacto que espera el modelo de churn.
    /// Orden: edad, ingreso, antiguedad, hey_pro, nomina, score, remesas, shop, seguro, num_prod
    var churnFeatures: [Double] {
        [edad, ingresoMensual, antiguedad, heyPro, nomina,
         scoreBuro, remesas, shop, seguro, numProductos]
    }

    // ── Helpers ──────────────────────────────────────────────────────────
    var ingresoFormatted: String { ingresoMensual.asMXN }
    var saldoFormatted: String   { saldoActual.asMXN }
}

// MARK: - Segmentation Model selector

enum SegmentationModel: String, CaseIterable {
    case kMeans        = "KMeans"
    case userSegmenter = "UserSegmenter"

    var displayName: String {
        switch self {
        case .kMeans:        return "KMeans"
        case .userSegmenter: return "UserSegmenter"
        }
    }

    var detail: String {
        switch self {
        case .kMeans:        return "Clustering · 4 perfiles"
        case .userSegmenter: return "Clasificador · 4 perfiles"
        }
    }
}

// MARK: - Segment (Cluster)

enum Segment: Int, CaseIterable, Identifiable {
    // ── KMeans clusters ───────────────────────────────────────────────────
    case creditOptimizer = 0     // KMeans Cluster 0
    case atRisk          = 1     // KMeans Cluster 1
    case youngSaver      = 2     // KMeans Cluster 2
    case creditReliant   = 3     // KMeans Cluster 3

    // ── UserSegmenter clusters ────────────────────────────────────────────
    case steadySaver     = 4     // UserSegmenter Segment 0 – The Steady Saver
    case eliteWealth     = 5     // UserSegmenter Segment 1 – Elite Wealth
    case lowEngagement   = 6     // UserSegmenter Segment 2 – Low Engagement
    case creditStress    = 7     // UserSegmenter Segment 3 – Credit Stress

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .creditOptimizer: return "Optimizador de Crédito"
        case .atRisk:          return "En Riesgo"
        case .youngSaver:      return "Ahorrador Joven"
        case .creditReliant:   return "Dependiente del Crédito"
        case .steadySaver:     return "Ahorrador Constante"
        case .eliteWealth:     return "Patrimonio Elite"
        case .lowEngagement:   return "Baja Actividad"
        case .creditStress:    return "Estrés Crediticio"
        }
    }

    var subtitle: String {
        switch self {
        case .creditOptimizer: return "Ingreso estable · Crédito excelente"
        case .atRisk:          return "Baja actividad · Necesita reactivación"
        case .youngSaver:      return "Construyendo patrimonio · Enfoque en crecimiento"
        case .creditReliant:   return "Alta utilización · Consciente de deuda"
        case .steadySaver:     return "Ahorro consistente · Finanzas ordenadas"
        case .eliteWealth:     return "Alto patrimonio · Cliente Premium"
        case .lowEngagement:   return "Poca actividad · Potencial sin explotar"
        case .creditStress:    return "Deuda alta · Requiere plan de pagos"
        }
    }

    var description: String {
        switch self {
        case .creditOptimizer:
            return "Manejas el crédito como un experto. Havi te mostrará productos de inversión, oportunidades de transferencia de saldo y aumentos de línea personalizados para ti."
        case .atRisk:
            return "Te hemos extrañado. Havi te ayudará a redescubrir Hey con contenido educativo personalizado y recompensas de reactivación."
        case .youngSaver:
            return "Estás construyendo las bases. Havi te guiará con ahorro inteligente, productos para construir crédito e inversiones para principiantes."
        case .creditReliant:
            return "Tu utilización de crédito es alta. Havi te ayudará a crear un plan de pagos, optimizar tus suscripciones y evitar cargos ocultos."
        case .steadySaver:
            return "Tienes hábitos financieros sólidos. Havi te recomendará 'Inversión Hey' con rendimiento del 10% anual para hacer crecer tu patrimonio sin riesgo."
        case .eliteWealth:
            return "Tu perfil es el más sólido de la plataforma. Havi te conectará con Banca Privada, servicios de concierge y productos exclusivos de Hey."
        case .lowEngagement:
            return "Hay mucho potencial en tu cuenta. Havi te ofrecerá una promo activa de 5% cashback para que redescubras los beneficios de Hey."
        case .creditStress:
            return "Detectamos estrés en tu crédito. Havi diseñará un plan de pagos fijo para reducir tu deuda de forma ordenada y sin sorpresas."
        }
    }

    var color: Color {
        switch self {
        case .creditOptimizer: return Color(red: 0.45, green: 0.30, blue: 0.85)
        case .atRisk:          return Color(red: 0.95, green: 0.55, blue: 0.20)
        case .youngSaver:      return Color(red: 0.20, green: 0.75, blue: 0.55)
        case .creditReliant:   return Color(red: 0.90, green: 0.30, blue: 0.45)
        case .steadySaver:     return Color(red: 0.20, green: 0.75, blue: 0.55)
        case .eliteWealth:     return Color(red: 0.45, green: 0.30, blue: 0.85)
        case .lowEngagement:   return Color(red: 0.20, green: 0.60, blue: 0.90)
        case .creditStress:    return Color(red: 0.90, green: 0.30, blue: 0.45)
        }
    }

    var icon: String {
        switch self {
        case .creditOptimizer: return "chart.line.uptrend.xyaxis.circle.fill"
        case .atRisk:          return "person.crop.circle.badge.exclamationmark"
        case .youngSaver:      return "leaf.circle.fill"
        case .creditReliant:   return "creditcard.trianglebadge.exclamationmark"
        case .steadySaver:     return "banknote.fill"
        case .eliteWealth:     return "crown.fill"
        case .lowEngagement:   return "moon.zzz.fill"
        case .creditStress:    return "exclamationmark.triangle.fill"
        }
    }

    var accionPrincipal: String {
        switch self {
        case .creditOptimizer: return "Inversión Inteligente"
        case .atRisk:          return "Recompensa de Reactivación"
        case .youngSaver:      return "Ahorro / Constructor de Crédito"
        case .creditReliant:   return "Optimizador de Deuda"
        case .steadySaver:     return "Inversión Hey · 10% anual"
        case .eliteWealth:     return "Banca Privada & Concierge"
        case .lowEngagement:   return "Cashback 5% para activarte"
        case .creditStress:    return "Plan de Pagos Fijo"
        }
    }

    /// Which segmentation model this segment belongs to
    var model: SegmentationModel {
        rawValue < 4 ? .kMeans : .userSegmenter
    }
}

// MARK: - Churn Result

struct ChurnResult {
    enum Source { case coreML, heuristic }

    let isAtRisk: Bool        // true = probablemente va a churnear
    let confidence: Double    // 0..1
    let source: Source

    var riskLabel: String {
        switch (isAtRisk, confidence) {
        case (true, let c) where c > 0.75:  return "Riesgo Alto"
        case (true, _):                      return "Riesgo Medio"
        case (false, let c) where c > 0.75: return "Riesgo Bajo"
        default:                             return "Riesgo Bajo"
        }
    }

    var riskColor: Color {
        switch (isAtRisk, confidence) {
        case (true, let c) where c > 0.75:  return Color(red: 0.90, green: 0.30, blue: 0.40)
        case (true, _):                      return Color(red: 0.95, green: 0.65, blue: 0.20)
        default:                             return Color(red: 0.20, green: 0.75, blue: 0.55)
        }
    }

    var riskIcon: String {
        switch (isAtRisk, confidence) {
        case (true, let c) where c > 0.75:  return "exclamationmark.triangle.fill"
        case (true, _):                      return "exclamationmark.circle.fill"
        default:                             return "checkmark.shield.fill"
        }
    }

    var sourceLabel: String {
        source == .coreML ? "Core ML · En dispositivo" : "Heurística"
    }
}

// MARK: - Transaction

struct Transaction: Identifiable, Hashable {
    enum Status: String { case procesada, no_procesada, pendiente }
    enum Kind: String {
        case cargo
        case cargoRecurrente
        case transfEntrada
        case transfSalida
        case retiro
    }

    let id: UUID = UUID()
    var merchant: String
    var category: String       // En español
    var amount: Double         // negativo = egreso, positivo = ingreso
    var date: Date
    var status: Status
    var kind: Kind

    var amountFormatted: String {
        let prefix = amount < 0 ? "-" : "+"
        return prefix + abs(amount).asMXN
    }

    var icon: String {
        switch category.lowercased() {
        case "restaurantes":     return "fork.knife"
        case "supermercado":     return "cart.fill"
        case "transporte":       return "car.fill"
        case "suscripción":      return "tv.fill"
        case "entretenimiento":  return "ticket.fill"
        case "salario", "depósito", "beca": return "arrow.down.circle.fill"
        case "transferencia":    return "arrow.left.arrow.right"
        case "compras":          return "bag.fill"
        case "servicios":        return "bolt.fill"
        default:                 return "dollarsign.circle"
        }
    }
}

// MARK: - Proactive Alert

struct ProactiveAlert: Identifiable {
    enum Severity { case info, success, warning, critical }

    let id: UUID = UUID()
    var title: String
    var message: String
    var ctaLabel: String
    var icon: String
    var severity: Severity
    var triggerEvent: String     // para "explicabilidad de IA"

    var color: Color {
        switch severity {
        case .info:     return Color.blue
        case .success:  return Color(red: 0.20, green: 0.75, blue: 0.55)
        case .warning:  return Color(red: 0.95, green: 0.65, blue: 0.20)
        case .critical: return Color(red: 0.90, green: 0.30, blue: 0.40)
        }
    }
}

// MARK: - Chat

struct ChatMessage: Identifiable, Hashable {
    enum Sender { case user, bot }
    let id: UUID = UUID()
    let sender: Sender
    let text: String
    let timestamp: Date = Date()
}

// MARK: - Financial Goal

struct FinancialGoal: Identifiable {
    enum Category: String, CaseIterable {
        case ahorro      = "Ahorro"
        case emergencia  = "Fondo de Emergencia"
        case deuda       = "Pago de Deuda"
        case inversion   = "Inversión"
        case compra      = "Compra Grande"

        var icon: String {
            switch self {
            case .ahorro:     return "banknote"
            case .emergencia: return "umbrella.fill"
            case .deuda:      return "arrow.down.circle.fill"
            case .inversion:  return "chart.line.uptrend.xyaxis"
            case .compra:     return "bag.fill"
            }
        }

        var color: Color {
            switch self {
            case .ahorro:     return Color(red: 0.20, green: 0.75, blue: 0.55)
            case .emergencia: return Color(red: 0.95, green: 0.65, blue: 0.20)
            case .deuda:      return Color(red: 0.90, green: 0.30, blue: 0.45)
            case .inversion:  return Color(red: 0.45, green: 0.30, blue: 0.85)
            case .compra:     return Color(red: 0.20, green: 0.60, blue: 0.90)
            }
        }
    }

    let id: UUID
    var name: String
    var category: Category
    var targetAmount: Double
    var savedAmount: Double
    var deadline: Date

    init(id: UUID = UUID(),
         name: String,
         category: Category,
         targetAmount: Double,
         savedAmount: Double = 0,
         deadline: Date) {
        self.id = id
        self.name = name
        self.category = category
        self.targetAmount = targetAmount
        self.savedAmount = savedAmount
        self.deadline = deadline
    }

    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(savedAmount / targetAmount, 1.0)
    }

    var progressFormatted: String { "\(Int(progress * 100))%" }
    var remainingAmount: Double    { max(targetAmount - savedAmount, 0) }
    var isCompleted: Bool          { savedAmount >= targetAmount }

    var daysRemaining: Int {
        max(Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0, 0)
    }
}

// MARK: - Helpers

extension Double {
    var asMXN: String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = "MXN"
        f.maximumFractionDigits = 0
        f.locale = Locale(identifier: "es_MX")
        return f.string(from: NSNumber(value: self)) ?? "$\(Int(self))"
    }
}
