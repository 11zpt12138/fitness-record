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
                Spacer(minLength: 40)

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
                }

                Spacer(minLength: 40)

                Button {
                    if data.activeWorkout != nil {
                        showActiveAlert = true
                    } else {
                        selected = []
                        showPicker = true
                    }
                } label: {
                    Text("开始训练")
                }
                .modifier(PrimaryButton())
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            .navigationTitle("今日")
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
}
