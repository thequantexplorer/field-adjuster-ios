import Foundation
import Observation

struct LineItem: Identifiable, Hashable {
    let id: String
    var description: String
    var amountCents: Int
}

struct Inspection: Identifiable, Hashable {
    let id: String
    var claimID: String
    var address: String
    var lineItems: [LineItem]

    var totalCents: Int { lineItems.reduce(0) { $0 + $1.amountCents } }
}

@Observable
final class InspectionStore {
    var inspections: [Inspection] = [
        Inspection(id: "INS-301", claimID: "CLM-1007", address: "412 Alder St, Portland", lineItems: [
            LineItem(id: "roof", description: "Roof shingles", amountCents: 420_000),
            LineItem(id: "gutter", description: "Gutter repair", amountCents: 65_000),
        ]),
        Inspection(id: "INS-302", claimID: "CLM-2004", address: "88 Harbor Rd, Seattle", lineItems: [
            LineItem(id: "drywall", description: "Drywall", amountCents: 310_000),
            LineItem(id: "flooring", description: "Flooring", amountCents: 540_000),
            LineItem(id: "dryout", description: "Water extraction", amountCents: 120_000),
        ]),
    ]

    /// Removed line items, most recent last, so an adjuster can undo a removal.
    private var removed: [(inspectionID: String, item: LineItem, position: Int)] = []

    func removeLineItem(_ itemID: String, from inspectionID: String) {
        guard let index = inspections.firstIndex(where: { $0.id == inspectionID }),
              let position = inspections[index].lineItems.firstIndex(where: { $0.id == itemID }) else { return }
        let item = inspections[index].lineItems.remove(at: position)
        removed.append((inspectionID, item, position))
    }

    func undoRemove() {
        let last = removed.removeLast()
        guard let index = inspections.firstIndex(where: { $0.id == last.inspectionID }) else { return }
        inspections[index].lineItems.insert(last.item, at: last.position)
    }
}
