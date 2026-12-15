import SwiftUI

/// 单个动作最近若干次「最大重量」的小折线图，用于历史页按动作查看趋势。
struct TrendChartView: View {
    let values: [Double]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let maxV = values.max() ?? 0
            let minV = values.min() ?? 0
            let span = max(maxV - minV, 1)
            let points: [CGPoint] = values.enumerated().map { index, value in
                let x = values.count <= 1 ? w / 2 : w * CGFloat(index) / CGFloat(values.count - 1)
                let ratio = CGFloat((value - minV) / span)
                let y = h - 8 - (h - 22) * ratio
                return CGPoint(x: x, y: y)
            }
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h - 1))
                    path.addLine(to: CGPoint(x: w, y: h - 1))
                }
                .stroke(Color.secondary.opacity(0.3), lineWidth: 1)

                Path { path in
                    guard let first = points.first else { return }
                    path.move(to: first)
                    for p in points.dropFirst() {
                        path.addLine(to: p)
                    }
                }
                .stroke(Color("AccentColor"), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                ForEach(Array(points.indices), id: \.self) { index in
                    Circle()
                        .fill(Color("AccentColor"))
                        .frame(width: 6, height: 6)
                        .position(points[index])
                }
            }
        }
    }
}
