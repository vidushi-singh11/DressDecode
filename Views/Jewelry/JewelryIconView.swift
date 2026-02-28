import SwiftUI

/// A custom jewelry icon depicting a necklace with a gem pendant.
/// Replaces the "sparkles" SF Symbol which resembled the Gemini logo.
struct JewelryIconView: View {
    var size: CGFloat = 36
    var color: Color = .purple

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let midX = w / 2

            // ── Necklace Chain (arc) ──
            var chainPath = Path()
            chainPath.move(to: CGPoint(x: w * 0.12, y: h * 0.08))
            chainPath.addQuadCurve(
                to: CGPoint(x: w * 0.88, y: h * 0.08),
                control: CGPoint(x: midX, y: h * 0.62)
            )

            context.stroke(
                chainPath,
                with: .color(color.opacity(0.7)),
                style: StrokeStyle(lineWidth: w * 0.04, lineCap: .round)
            )

            // ── Pendant connector (small vertical line from chain bottom) ──
            let chainBottomY = h * 0.42
            var connectorPath = Path()
            connectorPath.move(to: CGPoint(x: midX, y: chainBottomY))
            connectorPath.addLine(to: CGPoint(x: midX, y: chainBottomY + h * 0.08))

            context.stroke(
                connectorPath,
                with: .color(color.opacity(0.6)),
                style: StrokeStyle(lineWidth: w * 0.03, lineCap: .round)
            )

            // ── Gem / Diamond pendant ──
            let gemTop = chainBottomY + h * 0.08
            let gemW = w * 0.30
            let gemH = h * 0.38

            var gemPath = Path()
            // Top point
            gemPath.move(to: CGPoint(x: midX, y: gemTop))
            // Right shoulder
            gemPath.addLine(to: CGPoint(x: midX + gemW / 2, y: gemTop + gemH * 0.30))
            // Bottom point
            gemPath.addLine(to: CGPoint(x: midX, y: gemTop + gemH))
            // Left shoulder
            gemPath.addLine(to: CGPoint(x: midX - gemW / 2, y: gemTop + gemH * 0.30))
            gemPath.closeSubpath()

            // Gem fill with gradient
            let gemRect = CGRect(
                x: midX - gemW / 2,
                y: gemTop,
                width: gemW,
                height: gemH
            )
            context.fill(
                gemPath,
                with: .linearGradient(
                    Gradient(colors: [color, color.opacity(0.6)]),
                    startPoint: CGPoint(x: midX, y: gemTop),
                    endPoint: CGPoint(x: midX, y: gemTop + gemH)
                )
            )
            context.stroke(
                gemPath,
                with: .color(color.opacity(0.85)),
                style: StrokeStyle(lineWidth: w * 0.02)
            )

            // ── Gem facet lines (inner detail) ──
            var facetPath = Path()
            // Horizontal line across shoulders
            facetPath.move(to: CGPoint(x: midX - gemW / 2, y: gemTop + gemH * 0.30))
            facetPath.addLine(to: CGPoint(x: midX + gemW / 2, y: gemTop + gemH * 0.30))
            // Top to left
            facetPath.move(to: CGPoint(x: midX, y: gemTop))
            facetPath.addLine(to: CGPoint(x: midX - gemW * 0.18, y: gemTop + gemH * 0.30))
            // Top to right
            facetPath.move(to: CGPoint(x: midX, y: gemTop))
            facetPath.addLine(to: CGPoint(x: midX + gemW * 0.18, y: gemTop + gemH * 0.30))
            // Left shoulder to bottom center
            facetPath.move(to: CGPoint(x: midX - gemW * 0.18, y: gemTop + gemH * 0.30))
            facetPath.addLine(to: CGPoint(x: midX, y: gemTop + gemH))
            // Right shoulder to bottom center
            facetPath.move(to: CGPoint(x: midX + gemW * 0.18, y: gemTop + gemH * 0.30))
            facetPath.addLine(to: CGPoint(x: midX, y: gemTop + gemH))

            context.stroke(
                facetPath,
                with: .color(.white.opacity(0.45)),
                style: StrokeStyle(lineWidth: w * 0.015)
            )

            // ── Small sparkle dots ──
            let sparklePositions = [
                CGPoint(x: midX - gemW * 0.08, y: gemTop + gemH * 0.18),
                CGPoint(x: w * 0.22, y: h * 0.18),
                CGPoint(x: w * 0.78, y: h * 0.18)
            ]
            for pos in sparklePositions {
                let dotSize = w * 0.04
                let dotRect = CGRect(x: pos.x - dotSize / 2, y: pos.y - dotSize / 2, width: dotSize, height: dotSize)
                context.fill(Path(ellipseIn: dotRect), with: .color(.white.opacity(0.9)))
            }
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    VStack(spacing: 20) {
        JewelryIconView(size: 60, color: AppTheme.plum)
        JewelryIconView(size: 36, color: .purple)
        JewelryIconView(size: 100, color: AppTheme.plum)
    }
    .padding()
    .background(Color(red: 0.90, green: 0.85, blue: 0.90))
}
