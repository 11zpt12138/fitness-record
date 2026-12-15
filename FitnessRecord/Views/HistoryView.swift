import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var data: DataStore
    @EnvironmentObject var purchase: StoreManager

    @Binding var showPaywall: Bool
    @State private var mode = 0
    @State private var showPicker = false
    @State private var selectedExerciseID: UUID?

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("查看方式", selection: $mode) {
                    Text("按日期").tag(0)
                    Text("按动作").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 8)

                if mode == 0 { dateList } else { exerciseList }
            }
            .navigationTitle("历史")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if purchase.isPro {
                        ShareLink(item: data.exportCSV(), subject: Text("训练记录"), message: Text("导出的 CSV 数据")) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    } else {
                        Button { showPaywall = true } label: {
                            Image(systemName: "lock")
                        }
                    }
                }
            }
            .sheet(isPresented: $showPicker) {
                ExercisePickerView(
                    mode: .single,
                    selectedIDs: .constant([]),
                    limit: 0,
                    onSingleSelect: { selectedExerciseID = $0.id }
                )
            }
            .navigationDestination(for: Workout.self) { workout in
                WorkoutDetailView(workout: workout)
            }
        }
    }

    // MARK: 按日期翻

    private var dateList: some View {
        let all = data.finishedWorkouts
        let visible = all.prefix(AppLimit.visibleWorkouts(isPro: purchase.isPro))
        return Group {
            if all.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Text("还没有训练记录")
                        .font(.system(size: Metrics.body))
                        .foregroundColor(.secondary)
                    Text("结束一场训练后会出现在这里")
                        .font(.system(size: Metrics.caption))
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                List {
                    ForEach(visible, id: \.self) { workout in
                        NavigationLink(value: workout) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(shortDate(workout.startTime))
                                        .font(.system(size: Metrics.body, weight: .semibold))
                                    Text("\(workout.exerciseIDs.count) 个动作 · \(data.totalSets(workoutID: workout.id)) 组")
                                        .font(.system(size: Metrics.caption))
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .frame(minHeight: Metrics.minTap + 8)
                        }
                    }
                    if !purchase.isPro && all.count > AppLimit.visibleWorkouts(isPro: false) {
                        Section {
                            Button { showPaywall = true } label: {
                                Label("免费版只看最近 5 场 · 解锁完整历史", systemImage: "lock.fill")
                                    .font(.system(size: Metrics.body))
                                    .frame(minHeight: Metrics.minTap)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: 按动作反查最近十次

    private var exerciseList: some View {
        VStack(spacing: 12) {
            Button { showPicker = true } label: {
                Label("选择动作查看历史", systemImage: "magnifyingglass")
            }
            .modifier(SecondaryButton())
            .padding(.horizontal, 16)

            if let id = selectedExerciseID {
                let rows = data.recentRecords(for: id)
                if rows.isEmpty {
                    VStack(spacing: 12) {
                        Spacer()
                        Text("「\(data.exerciseName(id))」还没有记录")
                            .font(.system(size: Metrics.body))
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                } else {
                    List(rows) { row in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(slashDate(row.workout.startTime))　\(weightText(row.heaviest)) 公斤")
                                .font(.system(size: Metrics.body, weight: .semibold))
                            Text(row.repsText)
                                .font(.system(size: Metrics.caption))
                                .foregroundColor(.secondary)
                        }
                        .frame(minHeight: Metrics.minTap + 8)
                    }
                }
            } else {
                VStack(spacing: 12) {
                    Spacer()
                    Text("站在器械前，按动作查比翻日期快")
                        .font(.system(size: Metrics.body))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    Spacer()
                }
            }
        }
    }
}

struct WorkoutDetailView: View {
    @EnvironmentObject var data: DataStore
    let workout: Workout

    var body: some View {
        List {
            ForEach(workout.exerciseIDs, id: \.self) { id in
                Section {
                    ForEach(data.sets(workoutID: workout.id, exerciseID: id)) { set in
                        HStack {
                            Text("第 \(set.setNumber) 组")
                                .font(.system(size: Metrics.body))
                            Spacer()
                            Text("\(weightText(set.weight)) 公斤 × \(set.reps) 次")
                                .font(.system(size: Metrics.body))
                                .foregroundColor(.secondary)
                        }
                        .frame(minHeight: Metrics.minTap)
                    }
                } header: {
                    Text("\(data.exerciseName(id)) · \(data.setCount(workoutID: workout.id, exerciseID: id)) 组")
                }
            }
        }
        .navigationTitle(shortDate(workout.startTime) + " " + timeText(workout.startTime))
        .navigationBarTitleDisplayMode(.inline)
    }
}
