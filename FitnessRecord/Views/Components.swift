import SwiftUI

/// 手册里定死的尺寸变量，全工程统一引用，不在别处写死像素。
enum Metrics {
    static let huge: CGFloat = 56
    static let large: CGFloat = 28
    static let body: CGFloat = 17
    static let caption: CGFloat = 13
    static let minTap: CGFloat = 48
    static let primaryHeight: CGFloat = 72
    static let tabHeight: CGFloat = 56
    static let spacing: CGFloat = 8
}

func weightText(_ value: Double) -> String {
    String(format: "%g", value)
}

func shortDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "zh_CN")
    formatter.dateFormat = "M 月 dd 日 EEE"
    return formatter.string(from: date)
}

func slashDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "MM/dd"
    return formatter.string(from: date)
}

func timeText(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "zh_CN")
    formatter.dateFormat = "HH:mm"
    return formatter.string(from: date)
}

struct PrimaryButton: ViewModifier {
    var color: Color = Color("AccentColor")
    func body(content: Content) -> some View {
        content
            .font(.system(size: Metrics.large, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, minHeight: Metrics.primaryHeight)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct SecondaryButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: Metrics.body, weight: .semibold))
            .foregroundColor(.primary)
            .frame(maxWidth: .infinity, minHeight: Metrics.minTap)
            .background(Color(.systemGray5))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
