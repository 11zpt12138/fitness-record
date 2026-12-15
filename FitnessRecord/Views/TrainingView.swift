import SwiftUI

struct TrainingView: View {
    @EnvironmentObject var data: DataStore

    @StateObject private var rest = RestTimer()
    @State private var completedSummary: WorkoutSummary?
    @State private var showAdjust = false
    @State private var draftWeight: Double = 20
    @State private var draftReps: Int = 10
    @State private var didLongPress = false
    @State private var showEndConfirm = false
    @State private var showUndoConfirm = false
    @State private var exerciseToDelete: Exercise?

    var body: some View {
        NavigationStack {
            Group {
                if let workout = data.activeWorkout, !workout.exerciseIDs.isEmpty {
                    trainingContent(workout: workout)
                } else {
                    VStack(spacing: 12) {
                        Spacer()
                        Image(systemName: "dumbbell")
                            .font(.system(size: 44))
                            .foregroundColor(.secondary)
                        Text("还没有进行中的训练")
                            .font(.system(size: Metrics.body))
                        Text("去「今日」点开始训练")
                            .font(.system(size: Metrics.caption))
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                }
            }
            .navigationTitle("训练中")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showAdjust) { adjustSheet }
        .alert("结束训练", isPresented: $showEndConfirm) {
            Button("结束", role: .destructive) {
                if let workout = data.activeWorkout {
                    completedSummary = data.summary(for: workout.id)
                }
                data.endWorkout()
                rest.stop()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("本场训练会写入历史，结束后不能继续加组。")
        }
        .alert("撤销上一组", isPresented: $showUndoConfirm) {
            Button("删除", role: .destructive) { data.undoLastSet() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("删除当前动作的最后一条组记录，组数会自动减一。")
        }
        .confirmationDialog(
            "删除动作",
            isPresented: Binding(
                get: { exerciseToDelete != nil },
                set: { if !$0 { exerciseToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("删除「\(exerciseToDelete?.name ?? "")」及其全部组记录", role: .destructive) {
                if let exercise = exerciseToDelete {
                    data.removeExerciseFromActiveWorkout(exercise.id)
                }
                exerciseToDelete = nil
            }
            Button("取消", role: .cancel) {}
        }
        .sheet(item: $completedSummary) { summary in
            WorkoutSummaryView(summary: summary)
        }
    }

    // MARK: - 训练主屏

    private func trainingContent(workout: Workout) -> some View {
        let currentID = data.currentExerciseID ?? workout.exerciseIDs.first
        let currentCount = currentID.map { data.setCount(workoutID: workout.id, exerciseID: $0) } ?? 0
        let total = data.totalSets(workoutID: workout.id)
        let lastSet = currentID.flatMap { data.sets(workoutID: workout.id, exerciseID: $0).last }

        return VStack(spacing: Metrics.spacing) {
            VStack(spacing: 4) {
                Text(currentID.map { data.exerciseName($0) } ?? "")
                    .font(.system(size: Metrics.large, weight: .semibold))
                    .lineLimit(1)

                // 全屏最大的字：当前组数
                Text("第 \(currentCount) / \(total) 组")
                    .font(.system(size: Metrics.huge, weight: .black))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .foregroundColor(Color("AccentColor"))

                if let set = lastSet {
                    Text("上一组：\(weightText(set.weight)) 公斤 × \(set.reps) 次")
                        .font(.system(size: Metrics.body))
                        .foregroundColor(.secondary)
                } else {
                    Text("下一组：\(weightText(data.nextWeight)) 公斤 × \(data.nextReps) 次")
                        .font(.system(size: Metrics.body))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.top, 8)

            ScrollView {
                VStack(spacing: Metrics.spacing) {
                    if let currentID, let exercise = data.exercise(with: currentID) {
                        postureCard(for: exercise)
                    }
                    ForEach(workout.exerciseIDs, id: \.self) { id in
                        exerciseCard(id: id, isCurrent: id == currentID)
                    }
                }
            }
            .frame(maxHeight: .infinity)

            VStack(spacing: Metrics.spacing) {
                if rest.isRunning || rest.isFinished {
                    restBanner
                }

                addSetButton

                HStack(spacing: Metrics.spacing) {
                    Button("调整数值") { openAdjust() }
                        .modifier(SecondaryButton())
                    Button("撤销上一组") { showUndoConfirm = true }
                        .modifier(SecondaryButton())
                }

                Button("结束训练") { showEndConfirm = true }
                    .font(.system(size: Metrics.body, weight: .semibold))
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity, minHeight: Metrics.minTap)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    private func exerciseCard(id: UUID, isCurrent: Bool) -> some View {
        let workoutID = data.activeWorkoutID ?? UUID()
        let count = data.setCount(workoutID: workoutID, exerciseID: id)
        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(data.exerciseName(id))
                    .font(.system(size: Metrics.body, weight: .semibold))
                    .foregroundColor(isCurrent ? .primary : .secondary)
                Text("已做 \(count) 组")
                    .font(.system(size: Metrics.caption))
                    .foregroundColor(.secondary)
            }
            Spacer()
            if isCurrent {
                Image(systemName: "chevron.right")
                    .foregroundColor(Color("AccentColor"))
            }
        }
        .padding(.horizontal, 12)
        .frame(minHeight: Metrics.minTap + 8)
        .background(isCurrent ? Color("AccentColor").opacity(0.14) : Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isCurrent ? Color("AccentColor") : Color.clear, lineWidth: 1.5)
        )
        .contentShape(Rectangle())
        .onTapGesture { data.switchExercise(id) }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                exerciseToDelete = data.exercise(with: id)
            } label: {
                Label("删除动作", systemImage: "trash")
            }
        }
    }

    /// 单击加一组，长按 0.4 秒弹出数值面板，两者互斥。
    private var addSetButton: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("AccentColor"))
            Text("+1 组")
                .font(.system(size: Metrics.large, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, minHeight: Metrics.primaryHeight)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.4, perform: {
            didLongPress = true
            openAdjust()
        }, onPressingChanged: { pressing in
            if !pressing {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    didLongPress = false
                }
            }
        })
        .onTapGesture {
            if !didLongPress {
                data.addSet()
                rest.start()
            }
        }
    }

    // MARK: - 当前动作的标准姿势示意 + 组间休息

    /// 当前动作的极简火柴人 + 器械示意，随动作切换自动更新
    private func postureCard(for exercise: Exercise) -> some View {
        let pattern = StickFigureLibrary.pattern(for: exercise)
        return HStack(spacing: 10) {
            StickFigureView(pattern: pattern)
                .frame(width: 122, height: 92)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(pattern.title) · 标准姿势")
                    .font(.system(size: Metrics.caption, weight: .semibold))
                    .foregroundColor(.secondary)
                Text(pattern.tip)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("示意图，供训练时快速对照")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var restBanner: some View {
        HStack(spacing: 8) {
            if rest.isRunning {
                Image(systemName: "timer")
                    .foregroundColor(Color("AccentColor"))
                Text("休息 \(rest.timeText)")
                    .font(.system(size: Metrics.body, weight: .bold))
                    .monospacedDigit()
                Spacer(minLength: 4)
                Button("-15s") { rest.add(-15) }
                    .font(.system(size: Metrics.caption, weight: .semibold))
                    .frame(minWidth: 48, minHeight: 40)
                Button("+15s") { rest.add(15) }
                    .font(.system(size: Metrics.caption, weight: .semibold))
                    .frame(minWidth: 48, minHeight: 40)
                Button("跳过") { rest.stop() }
                    .font(.system(size: Metrics.caption, weight: .bold))
                    .foregroundColor(Color("AccentColor"))
                    .frame(minWidth: 48, minHeight: 40)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(Color("AccentColor"))
                Text("休息结束，开始下一组")
                    .font(.system(size: Metrics.body, weight: .semibold))
                Spacer(minLength: 4)
                Button("知道了") { rest.stop() }
                    .font(.system(size: Metrics.caption, weight: .bold))
                    .foregroundColor(Color("AccentColor"))
                    .frame(minWidth: 56, minHeight: 40)
            }
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 48)
        .background(Color("AccentColor").opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func openAdjust() {
        draftWeight = data.nextWeight
        draftReps = data.nextReps
        showAdjust = true
    }

    // MARK: - 数值面板（不用系统键盘）

    private var adjustSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("调整下一组的数值")
                    .font(.system(size: Metrics.large, weight: .bold))

                stepperRow(
                    title: "重量（公斤）",
                    value: Binding(get: { draftWeight }, set: { draftWeight = $0 }),
                    step: 2.5,
                    label: weightText(draftWeight)
                )

                stepperRow(
                    title: "次数",
                    value: Binding(get: { Double(draftReps) }, set: { draftReps = Int($0) }),
                    step: 1,
                    label: String(draftReps)
                )

                Spacer(minLength: 0)

                HStack(spacing: Metrics.spacing) {
                    Button("取消") { showAdjust = false }
                        .modifier(SecondaryButton())
                    Button("确认") {
                        data.nextWeight = draftWeight
                        data.nextReps = draftReps
                        data.save()
                        showAdjust = false
                    }
                    .modifier(PrimaryButton())
                }
            }
            .padding()
            .presentationDetents([.height(380)])
        }
    }

    private func stepperRow(title: String, value: Binding<Double>, step: Double, label: String) -> some View {
        VStack(spacing: Metrics.spacing) {
            Text(title)
                .font(.system(size: Metrics.caption))
                .foregroundColor(.secondary)
            HStack(spacing: Metrics.spacing) {
                Button {
                    value.wrappedValue = max(0, value.wrappedValue - step)
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: Metrics.large, weight: .semibold))
                }
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Color(.systemGray5))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Text(label)
                    .font(.system(size: Metrics.large, weight: .bold))
                    .frame(minWidth: 100)

                Button {
                    value.wrappedValue += step
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: Metrics.large, weight: .semibold))
                }
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Color(.systemGray5))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}
