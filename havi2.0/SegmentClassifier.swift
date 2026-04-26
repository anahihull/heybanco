//
//  SegmentClassifier.swift
//  havi2.0
//
//  Wraps the KMeans Customer Segmentation Core ML model.
//  All inference is on-device — no transactional data leaves the phone.
//

import Foundation
import CoreML

final class SegmentClassifier {

    static let shared = SegmentClassifier()

    private let model: KMeans_Customer_Segmentation?

    private init() {
        // Auto-generated class name comes from the .mlmodel filename:
        //   "KMeans Customer Segmentation.mlmodel"  ->  KMeans_Customer_Segmentation
        let cfg = MLModelConfiguration()
        cfg.computeUnits = .all          // CPU + GPU + Neural Engine
        self.model = try? KMeans_Customer_Segmentation(configuration: cfg)
        if model == nil {
            print("⚠️ KMeans model failed to load — falling back to heuristic.")
        }
    }

    /// Returns the predicted Segment for a Customer's 8 features.
    /// Falls back to a deterministic heuristic if the Core ML model is unavailable
    /// (so the demo never breaks even without the .mlmodel compiled).
    func classify(_ customer: Customer) -> SegmentResult {
        if let mlResult = predictWithModel(features: customer.kmeansFeatures) {
            return mlResult
        }
        return heuristic(customer: customer)
    }

    // MARK: - Core ML inference

    private func predictWithModel(features: [Double]) -> SegmentResult? {
        // Model expects (C=8, H=1, W=1) — rank-3 is required by the legacy
        // NeuralNetwork inner_product layer. Linear indexing still works,
        // so we just walk the 8 raw feature values into the array in order.
        guard let model = model,
              let input = try? MLMultiArray(shape: [8, 1, 1], dataType: .double)
        else { return nil }

        for (i, v) in features.enumerated() { input[i] = NSNumber(value: v) }

        do {
            let prediction = try model.prediction(input: input)
            let distances = prediction.cluster_distances

            // Inner-product k-means: HIGHEST value == closest cluster.
            var bestIndex = 0
            var bestValue = distances[0].doubleValue
            var allValues: [Double] = []

            for i in 0..<distances.count {
                let v = distances[i].doubleValue
                allValues.append(v)
                if v > bestValue {
                    bestValue = v
                    bestIndex = i
                }
            }

            let segment = Segment(rawValue: bestIndex) ?? .youngSaver
            let confidence = softmaxConfidence(values: allValues, winner: bestIndex)
            return SegmentResult(segment: segment,
                                 confidence: confidence,
                                 source: .coreML,
                                 distances: allValues)
        } catch {
            print("Prediction error: \(error)")
            return nil
        }
    }

    /// Normalises the cluster_distances into a 0..1 confidence score for the winner.
    private func softmaxConfidence(values: [Double], winner: Int) -> Double {
        guard !values.isEmpty else { return 0 }
        let maxV = values.max() ?? 0
        let exps = values.map { exp($0 - maxV) }
        let sum  = exps.reduce(0, +)
        return sum == 0 ? 0 : exps[winner] / sum
    }

    // MARK: - Fallback heuristic

    private func heuristic(customer c: Customer) -> SegmentResult {
        // Simple rule-of-thumb so the UI works even pre-model-compile.
        let segment: Segment = {
            if c.atipico > 0.5 || c.diasDesdeUltimoLogin > 30 { return .atRisk }
            if c.utilizacionPct > 0.7                         { return .creditReliant }
            if c.scoreBuro > 700 && c.numProductos >= 3       { return .creditOptimizer }
            return .youngSaver
        }()
        return SegmentResult(segment: segment,
                             confidence: 0.72,
                             source: .heuristic,
                             distances: [])
    }
}

// MARK: - Result

struct SegmentResult {
    enum Source { case coreML, heuristic }
    let segment: Segment
    let confidence: Double
    let source: Source
    let distances: [Double]

    var sourceLabel: String {
        source == .coreML ? "Core ML · En dispositivo" : "Heurística de respaldo"
    }
}
