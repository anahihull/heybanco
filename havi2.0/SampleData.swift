//
//  SampleData.swift
//  havi2.0
//
//  Perfiles de demo + transacciones para 8 semanas de historial.
//  Categorías en español para el gráfico de tendencias.
//

import Foundation

enum SampleData {

    // MARK: - Personas (un perfil por cluster)

    static let personas: [Customer] = [

        // Cluster 0 — Optimizador de Crédito
        Customer(id: UUID(),
                 name: "Daniela Reyes",
                 avatar: "person.crop.circle.fill",
                 city: "CDMX",
                 edad: 34,
                 ingresoMensual: 78_000,
                 saldoActual: 145_000,
                 numProductos: 5,
                 scoreBuro: 780,
                 utilizacionPct: 0.22,
                 diasDesdeUltimoLogin: 1,
                 atipico: 0,
                 antiguedad: 48,
                 heyPro: 1,
                 nomina: 1,
                 remesas: 0,
                 shop: 1,
                 seguro: 1),

        // Cluster 1 — En Riesgo
        Customer(id: UUID(),
                 name: "Roberto Vega",
                 avatar: "person.crop.circle",
                 city: "Monterrey",
                 edad: 41,
                 ingresoMensual: 22_000,
                 saldoActual: 1_850,
                 numProductos: 2,
                 scoreBuro: 540,
                 utilizacionPct: 0.45,
                 diasDesdeUltimoLogin: 47,
                 atipico: 1,
                 antiguedad: 8,
                 heyPro: 0,
                 nomina: 0,
                 remesas: 0,
                 shop: 0,
                 seguro: 0),

        // Cluster 2 — Ahorrador Joven
        Customer(id: UUID(),
                 name: "Anahí Hull",
                 avatar: "person.crop.circle.fill.badge.checkmark",
                 city: "Tijuana",
                 edad: 22,
                 ingresoMensual: 18_500,
                 saldoActual: 24_300,
                 numProductos: 2,
                 scoreBuro: 660,
                 utilizacionPct: 0.18,
                 diasDesdeUltimoLogin: 0,
                 atipico: 0,
                 antiguedad: 14,
                 heyPro: 0,
                 nomina: 0,
                 remesas: 1,
                 shop: 1,
                 seguro: 0),

        // Cluster 3 — Dependiente del Crédito
        Customer(id: UUID(),
                 name: "Carlos Méndez",
                 avatar: "person.crop.circle.badge.exclamationmark",
                 city: "Guadalajara",
                 edad: 38,
                 ingresoMensual: 35_000,
                 saldoActual: 4_200,
                 numProductos: 4,
                 scoreBuro: 580,
                 utilizacionPct: 0.92,
                 diasDesdeUltimoLogin: 2,
                 atipico: 0,
                 antiguedad: 30,
                 heyPro: 0,
                 nomina: 1,
                 remesas: 0,
                 shop: 0,
                 seguro: 1),
    ]

    // MARK: - Transacciones por persona (8 semanas de historial)

    static func transactions(for customer: Customer) -> [Transaction] {
        let now = Date()
        let cal = Calendar.current
        func d(_ daysAgo: Int) -> Date { cal.date(byAdding: .day, value: -daysAgo, to: now)! }

        switch customer.name {

        // ── Optimizador de Crédito ────────────────────────────────────────
        case "Daniela Reyes":
            return [
                Transaction(merchant: "Salario — Hey Banco",    category: "Salario",        amount:  78_000, date: d(1),  status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Costco Polanco",         category: "Supermercado",   amount:  -3_240, date: d(2),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Spotify Premium",        category: "Suscripción",    amount:    -169, date: d(3),  status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Pujol Restaurant",       category: "Restaurantes",   amount:  -2_400, date: d(6),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Hey Smart Investment",   category: "Transferencia",  amount: -15_000, date: d(9),  status: .procesada,    kind: .transfSalida),
                Transaction(merchant: "Netflix",                category: "Suscripción",    amount:    -299, date: d(10), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "El Cardenal",            category: "Restaurantes",   amount:  -1_800, date: d(11), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Superama",               category: "Supermercado",   amount:  -2_780, date: d(13), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Aeromexico",             category: "Transporte",     amount:  -8_500, date: d(17), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Restaurante DF",         category: "Restaurantes",   amount:  -1_200, date: d(18), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Amazon Prime",           category: "Suscripción",    amount:    -169, date: d(19), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Salario — Hey Banco",    category: "Salario",        amount:  78_000, date: d(31), status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Costco Polanco",         category: "Supermercado",   amount:  -4_100, date: d(33), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Quintonil",              category: "Restaurantes",   amount:  -3_500, date: d(35), status: .procesada,    kind: .cargo),
                Transaction(merchant: "OXXO Gas",               category: "Transporte",     amount:    -950, date: d(36), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Starbucks",              category: "Restaurantes",   amount:    -180, date: d(37), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Hey Smart Investment",   category: "Transferencia",  amount: -10_000, date: d(38), status: .procesada,    kind: .transfSalida),
                Transaction(merchant: "Superama",               category: "Supermercado",   amount:  -3_200, date: d(44), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber",                   category: "Transporte",     amount:    -340, date: d(45), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Sanborns",               category: "Restaurantes",   amount:    -890, date: d(46), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Spotify Premium",        category: "Suscripción",    amount:    -169, date: d(50), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Liverpool",              category: "Compras",        amount:  -5_600, date: d(51), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Salario — Hey Banco",    category: "Salario",        amount:  78_000, date: d(62), status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Costco Polanco",         category: "Supermercado",   amount:  -2_900, date: d(55), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Restaurantes CDMX",     category: "Restaurantes",   amount:  -1_650, date: d(56), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Netflix",                category: "Suscripción",    amount:    -299, date: d(57), status: .procesada,    kind: .cargoRecurrente),
            ]

        // ── En Riesgo ─────────────────────────────────────────────────────
        case "Roberto Vega":
            return [
                Transaction(merchant: "EscapeRoom MX",         category: "Entretenimiento", amount:    -650, date: d(2),  status: .no_procesada, kind: .cargo),
                Transaction(merchant: "Uber",                  category: "Transporte",      amount:    -180, date: d(5),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Netflix",               category: "Suscripción",     amount:    -219, date: d(10), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "OXXO",                  category: "Supermercado",    amount:    -340, date: d(12), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Taco Bell",             category: "Restaurantes",    amount:    -290, date: d(20), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Bodega Aurrera",        category: "Supermercado",    amount:    -510, date: d(25), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Depósito nómina",       category: "Salario",         amount:  22_000, date: d(30), status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "OXXO",                  category: "Supermercado",    amount:    -220, date: d(32), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Rappi",                 category: "Restaurantes",    amount:    -380, date: d(38), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Netflix",               category: "Suscripción",     amount:    -219, date: d(40), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Retiro ATM",            category: "Supermercado",    amount:  -1_000, date: d(42), status: .procesada,    kind: .retiro),
                Transaction(merchant: "OXXO",                  category: "Supermercado",    amount:    -160, date: d(48), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Depósito nómina",       category: "Salario",         amount:  22_000, date: d(60), status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Taco Inn",              category: "Restaurantes",    amount:    -210, date: d(50), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber",                  category: "Transporte",      amount:    -220, date: d(55), status: .procesada,    kind: .cargo),
            ]

        // ── Ahorrador Joven ───────────────────────────────────────────────
        case "Anahí Hull":
            return [
                Transaction(merchant: "Beca CETYS",            category: "Depósito",        amount:  18_500, date: d(1),  status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Starbucks",             category: "Restaurantes",    amount:    -125, date: d(1),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Spotify Student",       category: "Suscripción",     amount:     -59, date: d(2),  status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Netflix",               category: "Suscripción",     amount:    -149, date: d(2),  status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "GamerPass",             category: "Suscripción",     amount:    -169, date: d(3),  status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Apple Music",           category: "Suscripción",     amount:     -99, date: d(3),  status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Walmart",               category: "Supermercado",    amount:    -780, date: d(4),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber",                  category: "Transporte",      amount:    -210, date: d(5),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Amazon Libros",         category: "Compras",         amount:    -640, date: d(7),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Soriana",               category: "Supermercado",    amount:    -590, date: d(9),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Starbucks",             category: "Restaurantes",    amount:    -145, date: d(10), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber",                  category: "Transporte",      amount:    -185, date: d(11), status: .procesada,    kind: .cargo),
                Transaction(merchant: "McDonald's",            category: "Restaurantes",    amount:    -230, date: d(13), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Beca CETYS",            category: "Depósito",        amount:  18_500, date: d(16), status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Spotify Student",       category: "Suscripción",     amount:     -59, date: d(16), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Netflix",               category: "Suscripción",     amount:    -149, date: d(17), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Walmart",               category: "Supermercado",    amount:    -920, date: d(18), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber",                  category: "Transporte",      amount:    -160, date: d(19), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Tacos el Güero",        category: "Restaurantes",    amount:    -180, date: d(20), status: .procesada,    kind: .cargo),
                Transaction(merchant: "GamerPass",             category: "Suscripción",     amount:    -169, date: d(24), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Soriana",               category: "Supermercado",    amount:    -670, date: d(25), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Starbucks",             category: "Restaurantes",    amount:    -110, date: d(26), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Rappi",                 category: "Restaurantes",    amount:    -270, date: d(27), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Beca CETYS",            category: "Depósito",        amount:  18_500, date: d(31), status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Amazon Libros",         category: "Compras",         amount:    -390, date: d(33), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Walmart",               category: "Supermercado",    amount:    -840, date: d(35), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber",                  category: "Transporte",      amount:    -220, date: d(36), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Netflix",               category: "Suscripción",     amount:    -149, date: d(38), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Starbucks",             category: "Restaurantes",    amount:    -130, date: d(40), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Soriana",               category: "Supermercado",    amount:    -720, date: d(42), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Beca CETYS",            category: "Depósito",        amount:  18_500, date: d(46), status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Spotify Student",       category: "Suscripción",     amount:     -59, date: d(47), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "McDonald's",            category: "Restaurantes",    amount:    -195, date: d(48), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Walmart",               category: "Supermercado",    amount:    -610, date: d(49), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber",                  category: "Transporte",      amount:    -175, date: d(50), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Apple Music",           category: "Suscripción",     amount:     -99, date: d(54), status: .procesada,    kind: .cargoRecurrente),
                Transaction(merchant: "Soriana",               category: "Supermercado",    amount:    -680, date: d(55), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Starbucks",             category: "Restaurantes",    amount:    -155, date: d(56), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Rappi",                 category: "Restaurantes",    amount:    -240, date: d(57), status: .procesada,    kind: .cargo),
            ]

        // ── Dependiente del Crédito ───────────────────────────────────────
        case "Carlos Méndez":
            return [
                Transaction(merchant: "Liverpool",             category: "Compras",         amount:  -8_900, date: d(1),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "CFE",                   category: "Servicios",       amount:  -2_100, date: d(3),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Salario",               category: "Salario",         amount:  35_000, date: d(5),  status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Pago mínimo tarjeta",   category: "Transferencia",   amount:  -1_200, date: d(7),  status: .procesada,    kind: .transfSalida),
                Transaction(merchant: "Uber Eats",             category: "Restaurantes",    amount:    -480, date: d(8),  status: .procesada,    kind: .cargo),
                Transaction(merchant: "Telmex",                category: "Servicios",       amount:    -899, date: d(10), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber Eats",             category: "Restaurantes",    amount:    -650, date: d(12), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Bodega Aurrera",        category: "Supermercado",    amount:  -2_300, date: d(14), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Pago mínimo tarjeta",   category: "Transferencia",   amount:  -1_200, date: d(16), status: .procesada,    kind: .transfSalida),
                Transaction(merchant: "Gasolinera",            category: "Transporte",      amount:    -950, date: d(18), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber Eats",             category: "Restaurantes",    amount:    -520, date: d(20), status: .procesada,    kind: .cargo),
                Transaction(merchant: "CFE",                   category: "Servicios",       amount:  -1_900, date: d(22), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Salario",               category: "Salario",         amount:  35_000, date: d(35), status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Bodega Aurrera",        category: "Supermercado",    amount:  -2_100, date: d(37), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Liverpool",             category: "Compras",         amount:  -4_200, date: d(39), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Uber Eats",             category: "Restaurantes",    amount:    -430, date: d(41), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Pago mínimo tarjeta",   category: "Transferencia",   amount:  -1_200, date: d(45), status: .procesada,    kind: .transfSalida),
                Transaction(merchant: "Gasolinera",            category: "Transporte",      amount:    -800, date: d(48), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Telmex",                category: "Servicios",       amount:    -899, date: d(50), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Bodega Aurrera",        category: "Supermercado",    amount:  -1_850, date: d(52), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Salario",               category: "Salario",         amount:  35_000, date: d(65), status: .procesada,    kind: .transfEntrada),
                Transaction(merchant: "Uber Eats",             category: "Restaurantes",    amount:    -590, date: d(55), status: .procesada,    kind: .cargo),
                Transaction(merchant: "CFE",                   category: "Servicios",       amount:  -2_050, date: d(58), status: .procesada,    kind: .cargo),
                Transaction(merchant: "Liverpool",             category: "Compras",         amount:  -3_100, date: d(60), status: .procesada,    kind: .cargo),
            ]

        default:
            return []
        }
    }
}
