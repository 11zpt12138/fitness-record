import SwiftUI

struct TodayView: View {
    @EnvironmentObject var data: DataStore
    @EnvironmentObject var purchase: StoreManager

    @Binding var tab: Int
    @Binding var showPaywall: Bool

    @State private var showPicker = false
    @State private var selected: [UUID] = []
    @State private var showActiveAlert = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Spacer(minLength: 28)

                if let last = data.lastWorkout {
                    let names = last.exerciseIDs.prefix(3).map { data.exerciseName($0) }.joined(separator: "、")
                    Text("上次训练：\(shortDate(last.startTime))")
                        .font(.system(size: Metrics.caption))
                        .foregroundColor(.secondary)
                    Text(names.isEmpty ? "没有记录动作" : names)
                        .font(.system(size: Metrics.body))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.primary)
                } else {
                    Text("还没有训练记录")
                        .font(.system(size: Metrics.body))
                        .foregroundColor(.secondary)
                    Text("点下面的按钮，选好动作就能开始记录")
                        .font(.system(size: Metrics.caption))
                        .foregroundColor(.secondary)
                }

                Spacer(minLength: 28)

                Button {
                    startFreshWorkout()
                } label: {
                    Text("开始训练")
                }
                .modifier(PrimaryButton())

                if !continueExerciseIDs.isEmpty {
                    Button {
                        continueLastWorkout()
                    } label: {
                        Text("继续上次训练 · \(continueExerciseIDs.count) 个动作")
                            .font(.system(size: Metrics.body, weight: .semibold))
                            .foregroundColor(Color("AccentColor"))
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .background(Color("AccentColor").opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }

                Text(limitHint)
                    .font(.system(size: Metrics.caption))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 14)
            .navigationTitle("今日")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if purchase.isPro {
                        Label("已解锁专业版", systemImage: "checkmark.seal.fill")
                            .font(.system(size: Metrics.caption, weight: .semibold))
                            .foregroundColor(Color("AccentColor"))
                    } else {
                        Button {
                            showPaywall = true
                        } label: {
                            Text("专业版 ¥1")
                                .font(.system(size: Metrics.caption, weight: .bold))
                                .foregroundColor(Color("AccentColor"))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color("AccentColor").opacity(0.14))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
            .sheet(isPresented: $showPicker) {
                ExercisePickerView(
                    mode: .multiple,
                    selectedIDs: $selected,
                    limit: AppLimit.maxExercises(isPro: purchase.isPro),
                    onLimitReached: {
                        selected = []
                        showPicker = false
                        showPaywall = true
                    },
                    onConfirm: {
                        data.startWorkout(exerciseIDs: selected)
                        selected = []
                        tab = 1
                    }
                )
            }
            .alert("已有进行中的训练", isPresented: $showActiveAlert) {
                Button("继续训练") { tab = 1 }
                Button("取消", role: .cancel) {}
            } message: {
                Text("请先结束当前这场训练，再开始新的一场。")
            }
        }
    }

    /// 上次训练里仍然存在的动作（已删除的自定义动作会自动跳过），并受本场动作上限约束
    private var continueExerciseIDs: [UUID] {
        guard let last = data.lastWorkout else { return [] }
        let existing = last.exerciseIDs.filter { data.exercise(with: $0) != nil }
        return Array(existing.prefix(AppLimit.maxExercises(isPro: purchase.isPro)))
    }

    private var limitHint: String {
        if purchase.isPro {
            return "专业版已解锁：每场最多 6 个动作 · 完整历史 · CSV 导出"
        }
        return "免费版每场 2 个动作 · 历史最近 5 场 · ¥1 解锁全部"
    }

    private func startFreshWorkout() {
        if data.activeWorkout != nil {
            showActiveAlert = true
        } else {
            selected = []
            showPicker = true
        }
    }

    private func continueLastWorkout() {
        if data.activeWorkout != nil {
            showActiveAlert = true
        } else if !continueExerciseIDs.isEmpty {
            data.startWorkout(exerciseIDs: continueExerciseIDs)
            tab = 1
        }
    }
}
