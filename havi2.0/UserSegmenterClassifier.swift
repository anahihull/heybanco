//
//  UserSegmenterClassifier.swift
//  havi2.0
//
//  Wrapper genérico del modelo "UserSegmenter".
//
//  Usa MLModel + MLDictionaryFeatureProvider para no depender de los
//  nombres exactos de la clase auto-generada.  Los nombres reales de las
//  features se leen en tiempo de ejecución y se mapean automáticamente.
//
//  Clusters de salida (0-3):
//    0 → steadySaver   – The Steady Saver   → Inversión Hey 10% anual
//    1 → eliteWealth   – Elite Wealth        → Banca Privada & Concierge
//    2 → lowEngagement – Low Engagement      → Cashback 5% de activación
//    3 → creditStress  – Credit Stress       → Plan de pagos fijo
//

import Foundation
import CoreML

final class UserSegmenterClassifier {

    static let shared = UserSegmenterClassifier()
    private init() {}

    // Carga perezosa — busca el .mlmodelc compilado en el bundle
    private lazy var model: MLModel? = {
        let name = "UserSegmenter"
        let url  = Bundle.main.url(forResource: name, withExtension: "mlmodelc")
                ?? Bundle.main.url(forResource: name, withExtension: "mlmodel")

        guard let url else {
            print("⚠️  '\(name)' no encontrado en el bundle.")
            return nil
        }
        let cfg = MLModelConfiguration()
        cfg.computeUnits = .all
        do {
            let m = try MLModel(contentsOf: url, configuration: cfg)
            let inputs = m.modelDescription.inputDescriptionsByName.keys.sorted()
            print("✅  UserSegmenter cargado. Inputs: \(inputs)")
            return m
        } catch {
            print("⚠️  No se pudo cargar UserSegmenter: \(error)")
            return nil
        }
    }()

    // MARK: - Punto de entrada público

    func classify(_ customer: Customer) -> SegmentResult {
        if let result = predictWithModel(customer) { return result }
        return heuristic(customer)
    }

    // MARK: - Inferencia genérica

    private func predictWithModel(_ c: Customer) -> SegmentResult? {
        guard let model else { return nil }

        // Mapa exhaustivo de todas las variantes de nombre que
        // coremltools suele generar para modelos sklearn de segmentación.
        let allValues: [String: Double] = [
            // ── edad ─────────────────────────────────────────────────────
            "edad"                      : c.edad,
            "age"                       : c.edad,

            // ── ingreso ──────────────────────────────────────────────────
            "ingreso"                   : c.ingresoMensual,
            "ingreso_mensual"           : c.ingresoMensual,
            "ingreso_mensual_mxn"       : c.ingresoMensual,
            "monthly_income"            : c.ingresoMensual,

            // ── saldo ─────────────────────────────────────────────────────
            "saldo"                     : c.saldoActual,
            "saldo_actual"              : c.saldoActual,
            "balance"                   : c.saldoActual,
            "account_balance"           : c.saldoActual,

            // ── productos ─────────────────────────────────────────────────
            "num_prod"                  : c.numProductos,
            "num_productos"             : c.numProductos,
            "num_products"              : c.numProductos,
            "number_of_products"        : c.numProductos,

            // ── score buró ────────────────────────────────────────────────
            "score"                     : c.scoreBuro,
            "score_buro"                : c.scoreBuro,
            "buro_score"                : c.scoreBuro,
            "credit_score"              : c.scoreBuro,

            // ── utilización ───────────────────────────────────────────────
            "utilizacion"               : c.utilizacionPct,
            "utilizacion_pct"           : c.utilizacionPct,
            "credit_utilization"        : c.utilizacionPct,
            "utilization"               : c.utilizacionPct,

            // ── días sin login ────────────────────────────────────────────
            "dias_login"                : c.diasDesdeUltimoLogin,
            "dias_desde_login"          : c.diasDesdeUltimoLogin,
            "dias_ultimo_login"         : c.diasDesdeUltimoLogin,
            "days_since_login"          : c.diasDesdeUltimoLogin,
            "last_login_days"           : c.diasDesdeUltimoLogin,

            // ── atípico ───────────────────────────────────────────────────
            "atipico"                   : c.atipico,
            "is_atypical"               : c.atipico,

            // ── antigüedad ────────────────────────────────────────────────
            "antiguedad"                : c.antiguedad,
            "antiguedad_meses"          : c.antiguedad,
            "antiguedad_dias"           : c.antiguedad * 30,
            "tenure"                    : c.antiguedad,
            "tenure_days"               : c.antiguedad * 30,

            // ── hey_pro ───────────────────────────────────────────────────
            "hey_pro"                   : c.heyPro,
            "es_hey_pro"                : c.heyPro,
            "is_hey_pro"                : c.heyPro,
            "heyPro"                    : c.heyPro,

            // ── nómina ────────────────────────────────────────────────────
            "nomina"                    : c.nomina,
            "tiene_nomina"              : c.nomina,
            "es_nomina"                 : c.nomina,
            "is_nomina"                 : c.nomina,

            // ── remesas ───────────────────────────────────────────────────
            "remesas"                   : c.remesas,
            "usa_remesas"               : c.remesas,
            "tiene_remesas"             : c.remesas,
            "is_remesas"                : c.remesas,

            // ── shop ──────────────────────────────────────────────────────
            "shop"                      : c.shop,
            "hey_shop"                  : c.shop,
            "usa_shop"                  : c.shop,
            "is_shop"                   : c.shop,

            // ── seguro ────────────────────────────────────────────────────
            "seguro"                    : c.seguro,
            "tiene_seguro"              : c.seguro,
            "es_seguro"                 : c.seguro,
            "is_seguro"                 : c.seguro,
        ]

        // Solo pasamos las features que el modelo realmente declara como input
        let inputNames = model.modelDescription.inputDescriptionsByName.keys
        var dict: [String: MLFeatureValue] = [:]
        for name in inputNames {
            if let val = allValues[name] {
                dict[name] = MLFeatureValue(double: val)
            } else {
                print("⚠️  UserSegmenter: feature '\(name)' no mapeada — usando 0.")
                dict[name] = MLFeatureValue(double: 0)
            }
        }

        guard let provider = try? MLDictionaryFeatureProvider(dictionary: dict) else {
            return nil
        }

        do {
            let output      = try model.prediction(from: provider)
            let clusterIdx  = readClusterOutput(output)
            let segment     = segmentFromCluster(clusterIdx)
            let conf        = readConfidence(output, winner: clusterIdx)
            return SegmentResult(segment: segment,
                                 confidence: conf,
                                 source: .coreML,
                                 distances: [])
        } catch {
            print("Error predicción UserSegmenter: \(error)")
            return nil
        }
    }

    // MARK: - Lectura de salida (maneja Int64, String, Double, MLMultiArray)

    private func readClusterOutput(_ output: MLFeatureProvider) -> Int {
        // Candidatos comunes para la etiqueta de cluster en modelos sklearn exportados
        let candidates = ["cluster", "label", "classLabel", "segment",
                          "prediction", "output", "clase", "cluster_label"]
        for name in candidates {
            guard let val = output.featureValue(for: name) else { continue }
            switch val.type {
            case .int64:
                return Int(val.int64Value)
            case .string:
                return Int(val.stringValue) ?? 0
            case .double:
                return Int(val.doubleValue.rounded())
            case .multiArray:
                // Argmax: índice con valor más alto = cluster ganador
                if let arr = val.multiArrayValue {
                    var bestIdx = 0
                    var bestVal = arr[0].doubleValue
                    for i in 1..<arr.count {
                        let v = arr[i].doubleValue
                        if v > bestVal { bestVal = v; bestIdx = i }
                    }
                    return bestIdx
                }
            default: break
            }
        }
        return 0
    }

    private func readConfidence(_ output: MLFeatureProvider, winner: Int) -> Double {
        let candidates = ["classProbability", "probability", "probabilities",
                          "cluster_distances", "score"]
        for name in candidates {
            guard let val = output.featureValue(for: name) else { continue }
            if val.type == .multiArray, let arr = val.multiArrayValue {
                // Softmax sobre distancias → probabilidad del cluster ganador
                var values: [Double] = (0..<arr.count).map { arr[$0].doubleValue }
                let maxV = values.max() ?? 0
                let exps = values.map { exp($0 - maxV) }
                let sum  = exps.reduce(0, +)
                guard sum > 0, winner < exps.count else { break }
                return exps[winner] / sum
            }
            if val.type == .double { return val.doubleValue }
        }
        return 0.80   // confianza por defecto si no hay probabilidades
    }

    // MARK: - Mapa cluster → Segment

    private func segmentFromCluster(_ idx: Int) -> Segment {
        switch idx {
        case 0: return .steadySaver
        case 1: return .eliteWealth
        case 2: return .lowEngagement
        case 3: return .creditStress
        default:
            print("⚠️  UserSegmenter: cluster \(idx) inesperado — usando steadySaver.")
            return .steadySaver
        }
    }

    // MARK: - Heurística de respaldo (sin modelo)

    private func heuristic(_ c: Customer) -> SegmentResult {
        let segment: Segment = {
            if c.ingresoMensual > 80_000 && c.scoreBuro > 750 { return .eliteWealth }
            if c.diasDesdeUltimoLogin > 30 || c.atipico > 0.5  { return .lowEngagement }
            if c.utilizacionPct > 0.65 || c.scoreBuro < 580    { return .creditStress }
            return .steadySaver
        }()
        return SegmentResult(segment: segment,
                             confidence: 0.70,
                             source: .heuristic,
                             distances: [])
    }
}
