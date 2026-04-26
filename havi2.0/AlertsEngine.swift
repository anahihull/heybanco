//
//  AlertsEngine.swift
//  havi2.0
//
//  Motor de reglas local: convierte transacciones + segmento + perfil + churn
//  en una lista de alertas proactivas y personalizadas.
//

import Foundation

enum AlertsEngine {

    static func alerts(for customer: Customer,
                       segment: Segment,
                       churn: ChurnResult? = nil,
                       transactions: [Transaction],
                       goals: [FinancialGoal] = []) -> [ProactiveAlert] {

        var out: [ProactiveAlert] = []

        // 1) Riesgo de churn (alta prioridad) ──────────────────────────────
        if let churn, churn.isAtRisk {
            let msg: String
            switch (churn.confidence > 0.75, segment) {
            case (true, .atRisk):
                msg = "Tu nivel de actividad ha caído y el modelo detecta un riesgo alto de que abandones Hey. ¿Exploramos los beneficios que podrías estar perdiendo?"
            case (true, _):
                msg = "Nuestro modelo de predicción detecta un riesgo elevado de abandono en tu perfil. Hay acciones concretas que pueden mejorar tu experiencia."
            default:
                msg = "Detectamos un riesgo moderado de abandono. Revisa tus productos y actividad para mantener tu perfil activo."
            }
            out.append(.init(
                title: "Alerta de riesgo de abandono — \(churn.riskLabel)",
                message: msg,
                ctaLabel: "Ver recomendaciones",
                icon: "person.crop.circle.badge.exclamationmark",
                severity: churn.confidence > 0.75 ? .critical : .warning,
                triggerEvent: "churn_model → is_churn=1 (confianza \(Int(churn.confidence * 100))%)"))
        }

        // 2) Transacción fallida ────────────────────────────────────────────
        if let failed = transactions.first(where: { $0.status == .no_procesada }) {
            out.append(.init(
                title: "Pago fallido en \(failed.merchant)",
                message: "Tu pago de \(failed.amountFormatted) no se procesó. Verifica la configuración de tu tarjeta.",
                ctaLabel: "Verificar tarjeta",
                icon: "exclamationmark.shield.fill",
                severity: .critical,
                triggerEvent: "estatus == 'no_procesada'"))
        }

        // 3) Pico de suscripciones ──────────────────────────────────────────
        let subs = transactions.filter { $0.kind == .cargoRecurrente }
        let subsTotal = subs.reduce(0) { $0 + abs($1.amount) }
        if subs.count >= 3 {
            let nombres = subs.prefix(3).map { $0.merchant }.joined(separator: ", ")
            out.append(.init(
                title: "Pico de suscripciones detectado",
                message: "Gastas \(subsTotal.asMXN)/mes en \(subs.count) suscripciones (\(nombres)…). ¿Las optimizamos?",
                ctaLabel: "Optimizar suscripciones",
                icon: "rectangle.stack.badge.minus",
                severity: .warning,
                triggerEvent: "count(cargo_recurrente) ≥ 3"))
        }

        // 4) Alta utilización de crédito ────────────────────────────────────
        if customer.utilizacionPct > 0.8 {
            out.append(.init(
                title: "Límite de crédito casi alcanzado",
                message: "Estás al \(Int(customer.utilizacionPct*100))% de utilización. Hagamos un plan de pagos para proteger tu score.",
                ctaLabel: "Planear pagos",
                icon: "creditcard.trianglebadge.exclamationmark",
                severity: .critical,
                triggerEvent: "utilizacion_pct > 0.8"))
        }

        // 5) Depósito + Ahorrador Joven → nudge de inversión ───────────────
        if segment == .youngSaver,
           let deposito = transactions.first(where: { $0.kind == .transfEntrada && $0.amount > 5_000 }) {
            out.append(.init(
                title: "¡Buen depósito — hazlo crecer!",
                message: "Tu \(deposito.amountFormatted) acaba de llegar. Mueve el 10% a Hey Smart Investment y empieza a ganar hoy.",
                ctaLabel: "Empezar a invertir",
                icon: "chart.line.uptrend.xyaxis",
                severity: .success,
                triggerEvent: "transf_entrada > $5k AND segmento == AhorradorJoven"))
        }

        // 6) Reenganche (En Riesgo) ─────────────────────────────────────────
        if segment == .atRisk || customer.diasDesdeUltimoLogin > 30 {
            out.append(.init(
                title: "¡Bienvenido de vuelta a Hey!",
                message: "Han pasado \(Int(customer.diasDesdeUltimoLogin)) días. Reactiva esta semana y recibe $200 de cashback en tu próxima compra.",
                ctaLabel: "Reclamar recompensa",
                icon: "gift.fill",
                severity: .info,
                triggerEvent: "dias_desde_ultimo_login > 30"))
        }

        // 7) Alerta de presupuesto (restaurantes) ──────────────────────────
        let restaurantes = transactions.filter { $0.category == "Restaurantes" }
            .reduce(0) { $0 + abs($1.amount) }
        if customer.ingresoMensual > 0,
           restaurantes / customer.ingresoMensual > 0.15 {
            let pct = Int((restaurantes / customer.ingresoMensual) * 100)
            out.append(.init(
                title: "Alerta de presupuesto en restaurantes",
                message: "Llevas \(restaurantes.asMXN) en restaurantes este mes — \(pct)% de tu ingreso.",
                ctaLabel: "Establecer límite",
                icon: "fork.knife.circle.fill",
                severity: .warning,
                triggerEvent: "restaurantes/ingreso_mensual > 15%"))
        }

        // 8) Optimizador de Crédito → promo exclusiva ──────────────────────
        if segment == .creditOptimizer {
            out.append(.init(
                title: "Preaprobado: Hey Black Card",
                message: "Con tu score (\(Int(customer.scoreBuro))) y \(Int(customer.numProductos)) productos, calificas para la Black Card. Sin anualidad el primer año.",
                ctaLabel: "Ver oferta",
                icon: "star.circle.fill",
                severity: .success,
                triggerEvent: "score > 750 AND productos ≥ 4"))
        }

        // 9) Detección de anomalías ────────────────────────────────────────
        if customer.atipico > 0.5 {
            out.append(.init(
                title: "Actividad inusual detectada",
                message: "Notamos un patrón que no coincide con tu comportamiento habitual. Verifica tu actividad reciente.",
                ctaLabel: "Revisar actividad",
                icon: "shield.lefthalf.filled",
                severity: .critical,
                triggerEvent: "patron_uso_atipico == true"))
        }

        // 10) Meta casi completada ─────────────────────────────────────────
        if let nearGoal = goals.first(where: { !$0.isCompleted && $0.progress >= 0.85 }) {
            out.append(.init(
                title: "¡Casi llegas! — \(nearGoal.name)",
                message: "Vas al \(nearGoal.progressFormatted) de tu meta. Solo faltan \(nearGoal.remainingAmount.asMXN). ¡Un último esfuerzo!",
                ctaLabel: "Agregar fondos",
                icon: "target",
                severity: .success,
                triggerEvent: "goal.progress >= 85%"))
        }

        // 11) Fecha límite de meta próxima (≤14 días) ──────────────────────
        if let urgentGoal = goals.first(where: { !$0.isCompleted && $0.daysRemaining <= 14 && $0.daysRemaining > 0 }) {
            out.append(.init(
                title: "\(urgentGoal.daysRemaining) días para: \(urgentGoal.name)",
                message: "La fecha límite se acerca. Aún necesitas \(urgentGoal.remainingAmount.asMXN) para alcanzar tu objetivo.",
                ctaLabel: "Revisar meta",
                icon: "clock.badge.exclamationmark.fill",
                severity: .warning,
                triggerEvent: "goal.daysRemaining <= 14"))
        }

        return out
    }
}
