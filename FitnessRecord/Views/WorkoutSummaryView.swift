import SwiftUI

/// 结束训练后的本次总结：动作数、总组数、用时、总容量、刷新个人纪录的动作。
struct WorkoutSummaryView: View {
    @Environment(\.dismiss) private var dismiss
    let summary: WorkoutSummary

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 52))
                    .foregroundColor(Color("AccentColor"))

                Text("训练完成")
                    .font(.system(size: Metrics.large, weight: .bold))

                Text(shortDate(summary.date) + " " + timeText(summary.date))
                    .font(.system(size: Metrics.caption))
                    .foregroundColor(.secondary)

                HStack(spacing: 10) {
                    statCard(title: "动作", value: "\(summary.exerciseCount) 个")
                    statCard(title: "总组数", value: "\(summary.totalSets) 组")
                    statCard(title: "用时", value: durationText(summary.duration))
                }

                if summary.totalVolume > 0 {
                    HStack(spacing: 6) {
                        Image(systemName: "scalemass.fill")
                            .foregroundColor(Color("AccentColor"))
                        Text("总容量 \(weightText(summary.totalVolume)) 公斤")
                            .font(.system(size: Metrics.body, weight: .semibold))
                    }
                }

                if !summary.prs.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("本次刷新个人纪录", systemImage: "trophy.fill")
                            .font(.system(size: Metrics.body, weight: .semibold))
                            .foregroundColor(Color("AccentColor"))
                        ForEach(summary.prs, id: \.self) { name in
                            Text("· \(name)")
                                .font(.system(size: Metrics.body))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Color("AccentColor").opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Spacer(minLength: 0)

                Button("完成") { dismiss() }
                    .modifier(PrimaryButton())
            }
            .padding(20)
            .navigationTitle("本次总结")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func statCard(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.system(size: Metrics.caption))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 84)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func durationText(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        let minutes = total / 60
        if minutes >= 60 {
            return "\(minutes / 60)时\(minutes % 60)分"
        }
        if minutes == 0 {
            return "\(max(total, 1)) 秒"
        }
        return "\(minutes) 分钟"
    }
}
