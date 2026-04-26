//
//  ChurnClassifier.swift
//  havi2.0
//
//  Wrapper genérico del modelo "Churn Prediction Model from HH".
//
//  Usa MLModel + MLDictionaryFeatureProvider para no depender de los
//  nombres exactos de la clase auto-generada (varían según cómo
//  coremltools serializa el pipeline de sklearn).
//
//  El clasificador lee los nombres reales de las features del modelo en
//  tiempo de ejecución y los mapea automáticamente a los campos de Customer.
//
//  Orden original de features (10):
//  edad · ingreso · antiguedad · hey_pro · nomina
//  score · remesas · shop · seguro · num_prod
//

import Foundation
import CoreML

final class ChurnClassifier {

    static let shared = ChurnClassifier()
    private init() {}

    // Carga perezosa — busca el .mlmodelc compilado en el bundle
    private lazy var model: MLModel? = {
        let name = "Churn Prediction Model from HH"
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
            print("✅  Churn model cargado. Inputs: \(inputs)")
            return m
        } catch {
            print("⚠️  No se pudo cargar el modelo de churn: \(error)")
            return nil
        }
    }()

    // MARK: - Punto de entrada público

    func classify(_ customer: Customer) -> ChurnResult {
        if let result = predictWithModel(customer) { return result }
        return heuristic(customer)
    }

    // MARK: - Inferencia genérica

    private func predictWithModel(_ c: Customer) -> ChurnResult? {
        guard let model else { return nil }

        // Mapa exhaustivo: cubre todas las variantes de nombre que
        // coremltools suele generar para un pipeline sklearn con estas features.
        // antiguedad_dias → convertimos meses × 30
        let allValues: [String: Double] = [
            // ── edad ─────────────────────────────────────────────────────
            "edad"                  : c.edad,
            "age"                   : c.edad,

            // ── ingreso ──────────────────────────────────────────────────
            "ingreso"               : c.ingresoMensual,
            "ingreso_mensual"       : c.ingresoMensual,
            "ingreso_mensual_mxn"   : c.ingresoMensual,
            "monthly_income"        : c.ingresoMensual,

            // ── antigüedad (modelo entrenado en días) ─────────────────────
            "antiguedad"            : c.antiguedad,
            "antiguedad_meses"      : c.antiguedad,
            "antiguedad_dias"       : c.antiguedad * 30,
            "tenure"                : c.antiguedad,
            "tenure_days"           : c.antiguedad * 30,

            // ── hey_pro ───────────────────────────────────────────────────
            "hey_pro"               : c.heyPro,
            "es_hey_pro"            : c.heyPro,
            "is_hey_pro"            : c.heyPro,
            "heyPro"                : c.heyPro,

            // ── nómina ────────────────────────────────────────────────────
            "nomina"                : c.nomina,
            "tiene_nomina"          : c.nomina,
            "es_nomina"             : c.nomina,
            "is_nomina"             : c.nomina,

            // ── score buró ────────────────────────────────────────────────
            "score"                 : c.scoreBuro,
            "score_buro"            : c.scoreBuro,
            "buro_score"            : c.scoreBuro,
            "credit_score"          : c.scoreBuro,

            // ── remesas ───────────────────────────────────────────────────
            "remesas"               : c.remesas,
            "usa_remesas"           : c.remesas,
            "tiene_remesas"         : c.remesas,
            "is_remesas"            : c.remesas,

            // ── shop ──────────────────────────────────────────────────────
            "shop"                  : c.shop,
            "hey_shop"              : c.shop,
            "usa_shop"              : c.shop,
            "is_shop"               : c.shop,

            // ── seguro ────────────────────────────────────────────────────
            "seguro"                : c.seguro,
            "tiene_seguro"          : c.seguro,
            "es_seguro"             : c.seguro,
            "is_seguro"             : c.seguro,

            // ── número de productos ───────────────────────────────────────
            "num_prod"              : c.numProductos,
            "num_productos"         : c.numProductos,
            "num_products"          : c.numProductos,
            "number_of_products"    : c.numProductos,
        ]

        // Solo pasamos las features que el modelo realmente declara como input
        let inputNames = model.modelDescription.inputDescriptionsByName.keys
        var dict: [String: MLFeatureValue] = [:]
        for name in inputNames {
            if let val = allValues[name] {
                dict[name] = MLFeatureValue(double: val)
            } else {
                // Feature desconocida → avisamos en consola, usamos 0 como default
                print("⚠️  Feature '\(name)' no mapeada en ChurnClassifier — usando 0.")
                dict[name] = MLFeatureValue(double: 0)
            }
        }

        guard let provider = try? MLDictionaryFeatureProvider(dictionary: dict) else {
            return nil
        }

        do {
            let output   = try model.prediction(from: provider)
            let isChurn  = readBoolOutput(output, featureName: "is_churn")
            let conf     = readProbability(output, isChurn: isChurn)
            return ChurnResult(isAtRisk: isChurn, confidence: conf, source: .coreML)
        } catch {
            print("Error predicción churn: \(error)")
            return nil
        }
    }

    // MARK: - Lectura de salida (maneja MLMultiArray, Int64, Double, String)

    private func readBoolOutput(_ output: MLFeatureProvider,
                                featureName: String) -> Bool {
        guard let val = output.featureValue(for: featureName) else { return false }
        switch val.type {
        case .multiArray:
            return val.multiArrayValue?[0].intValue == 1
        case .int64:
            return val.int64Value == 1
        case .double:
            return val.doubleValue >= 0.5
        case .string:
            return val.stringValue == "1" || val.stringValue.lowercased() == "true"
        default:
            return false
        }
    }

    private func readProbability(_ output: MLFeatureProvider,
                                  isChurn: Bool) -> Double {
        let candidates = ["is_churn_proba", "probability", "prob_1", "score", "classProbability"]
        for name in candidates {
            if let val = output.featureValue(for: name), val.type == .double {
                return isChurn ? val.doubleValue : 1 - val.doubleValue
            }
        }
        return isChurn ? 0.82 : 0.78
    }

    // MARK: - Heurística de respaldo (sin modelo)

    private func heuristic(_ c: Customer) -> ChurnResult {
        var risk = 0.0
        if c.diasDesdeUltimoLogin > 30  { risk += 0.30 }
        if c.diasDesdeUltimoLogin > 60  { risk += 0.20 }
        if c.numProductos <= 1          { risk += 0.20 }
        if c.scoreBuro < 550            { risk += 0.15 }
        if c.heyPro == 0                { risk += 0.10 }
        if c.antiguedad < 6             { risk += 0.10 }
        if c.atipico > 0.5              { risk += 0.10 }
        if c.nomina == 1                { risk -= 0.10 }
        if c.heyPro == 1                { risk -= 0.15 }
        if c.shop == 1                  { risk -= 0.05 }
        if c.seguro == 1                { risk -= 0.05 }
        if c.remesas == 1               { risk -= 0.05 }
        let clamped = max(0, min(risk, 1.0))
        return ChurnResult(isAtRisk: clamped >= 0.45,
                           confidence: clamped,
                           source: .heuristic)
    }
}
