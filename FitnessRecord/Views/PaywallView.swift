import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var purchase: StoreManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Spacer(minLength: 12)

                Image(systemName: "dumbbell.fill")
                    .font(.system(size: 54))
                    .foregroundColor(Color("AccentColor"))

                Text("专业版 · 一次买断")
                    .font(.system(size: Metrics.large, weight: .bold))

                Text("不是订阅。付一次，永久解锁。")
                    .font(.system(size: Metrics.body))
                    .foregroundColor(.secondary)

                VStack(alignment: .leading, spacing: 12) {
                    feature("每场最多 6 个动作", detail: "免费版每场只能选 2 个")
                    feature("完整历史记录", detail: "免费版只显示最近 5 场")
                    feature("CSV 数据导出", detail: "随时把数据拿走")
                    feature("数据仍然只在你的 iPhone 上", detail: "不需要注册账号")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 8)

                Spacer(minLength: 8)

                if let error = purchase.errorMessage {
                    Text(error)
                        .font(.system(size: Metrics.caption))
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }

                Button {
                    Task {
                        await purchase.purchase()
                        if purchase.isPro { dismiss() }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text("一次性买断")
                        Text(purchase.displayPrice)
                            .fontWeight(.semibold)
                    }
                }
                .modifier(PrimaryButton())
                .disabled(purchase.isLoading || purchase.product == nil)

                Button {
                    Task {
                        await purchase.restore()
                        if purchase.isPro { dismiss() }
                    }
                } label: {
                    Text("恢复购买")
                        .font(.system(size: Metrics.body))
                        .frame(minHeight: Metrics.minTap)
                }
                .disabled(purchase.isLoading)

                Button("稍后再说") { dismiss() }
                    .font(.system(size: Metrics.caption))
                    .foregroundColor(.secondary)
                    .frame(minHeight: Metrics.minTap)
            }
            .padding()
            .navigationTitle("解锁完整版")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private func feature(_ title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(Color("AccentColor"))
                Text(title)
                    .font(.system(size: Metrics.body, weight: .semibold))
            }
            Text(detail)
                .font(.system(size: Metrics.caption))
                .foregroundColor(.secondary)
                .padding(.leading, 28)
        }
    }
}
