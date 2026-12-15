import SwiftUI

/// 极简火柴人 + 器械的动作示意：两帧关键帧之间来回平滑插值，循环播放。
/// 画布逻辑尺寸 200 x 150，按视图大小等比缩放居中。
struct StickFigureView: View {
    let pattern: StickFigurePattern

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                // 3.6 秒一个来回：0→1（1.8 秒）→0（1.8 秒），两端缓停
                let t = CGFloat(timeline.date.timeIntervalSinceReferenceDate)
                let phase = t.truncatingRemainder(dividingBy: 3.6) / 1.8
                let raw = phase <= 1 ? phase : 2 - phase
                let k = raw * raw * (3 - 2 * raw)
                draw(pattern: pattern, k: k, context: &context, size: size)
            }
        }
        .accessibilityHidden(true)
    }

    private func draw(pattern: StickFigurePattern, k: CGFloat, context: inout GraphicsContext, size: CGSize) {
        let scale = min(size.width / 200, size.height / 150)
        let ox = (size.width - 200 * scale) / 2
        let oy = (size.height - 150 * scale) / 2

        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: ox + x * scale, y: oy + y * scale)
        }
        func color(_ style: Int) -> Color {
            switch style {
            case 1: return Color.secondary.opacity(0.55)
            case 2: return Color("AccentColor")
            default: return Color.primary
            }
        }
        func lineWidth(_ style: Int) -> CGFloat {
            switch style {
            case 1: return 2.6
            case 2: return 4.4
            default: return 3.6
            }
        }

        // 线段：每 5 个数一组 [x1, y1, x2, y2, style]
        let segCount = min(pattern.segsA.count, pattern.segsB.count) / 5
        for i in 0..<segCount {
            let b = i * 5
            let style = Int(pattern.segsA[b + 4])
            let x1 = pattern.segsA[b] + (pattern.segsB[b] - pattern.segsA[b]) * k
            let y1 = pattern.segsA[b + 1] + (pattern.segsB[b + 1] - pattern.segsA[b + 1]) * k
            let x2 = pattern.segsA[b + 2] + (pattern.segsB[b + 2] - pattern.segsA[b + 2]) * k
            let y2 = pattern.segsA[b + 3] + (pattern.segsB[b + 3] - pattern.segsA[b + 3]) * k
            var path = Path()
            path.move(to: point(x1, y1))
            path.addLine(to: point(x2, y2))
            context.stroke(
                path,
                with: .color(color(style)),
                style: StrokeStyle(lineWidth: lineWidth(style) * scale, lineCap: .round, lineJoin: .round)
            )
        }

        // 圆点：每 4 个数一组 [cx, cy, r, style]
        let dotCount = min(pattern.dotsA.count, pattern.dotsB.count) / 4
        for i in 0..<dotCount {
            let b = i * 4
            let style = Int(pattern.dotsA[b + 3])
            let cx = pattern.dotsA[b] + (pattern.dotsB[b] - pattern.dotsA[b]) * k
            let cy = pattern.dotsA[b + 1] + (pattern.dotsB[b + 1] - pattern.dotsA[b + 1]) * k
            let r = (pattern.dotsA[b + 2] + (pattern.dotsB[b + 2] - pattern.dotsA[b + 2]) * k) * scale
            let rect = CGRect(x: ox + cx * scale - r, y: oy + cy * scale - r, width: r * 2, height: r * 2)
            context.fill(Path(ellipseIn: rect), with: .color(color(style)))
        }
    }
}
