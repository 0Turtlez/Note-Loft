import SwiftUI

@available(iOS 16.0, *)
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        let viewSizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let dimensions = layout(for: viewSizes, in: width)
        return CGSize(width: width, height: dimensions.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let viewSizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let dimensions = layout(for: viewSizes, in: bounds.width)
        var x = bounds.minX
        var y = bounds.minY
        
        for i in 0..<subviews.count {
            if x + viewSizes[i].width > bounds.maxX {
                x = bounds.minX
                y += dimensions.rowHeight
            }
            subviews[i].place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += viewSizes[i].width + spacing
        }
    }

    private func layout(for sizes: [CGSize], in containerWidth: CGFloat) -> (height: CGFloat, rowHeight: CGFloat) {
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for size in sizes {
            if x + size.width > containerWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        y += rowHeight
        return (height: y, rowHeight: rowHeight)
    }
}
