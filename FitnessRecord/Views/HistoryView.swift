import SwiftUI
import UniformTypeIdentifiers

struct HistoryView: View {
    @EnvironmentObject var data: DataStore
    @EnvironmentObject var purchase: StoreManager

    @Binding var showPaywall: Bool
    @State private var mode = 0
    @State private var showPicker = false
    @State private var selectedExerciseID: UUID?
    @State private var backupDoc: JSONBackup?
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var showImportAlert = false
    @State private var importSucceeded = false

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
                    Menu {
                        if purchase.isPro {
                            ShareLink(item: data.exportCSV(), subject: Text("训练记录"), message: Text("导出的 CSV 数据")) {
                                Label("导出 CSV", systemImage: "tablecells")
                            }
                        } else {
                            Button { showPaywall = true } label: {
                                Label("导出 CSV（专业版）", systemImage: "lock")
                            }
                        }
                        Button {
                            backupDoc = JSONBackup(data: data.exportBackup())
                            showExporter = true
                        } label: {
                            Label("备份数据（JSON）", systemImage: "square.and.arrow.up")
                        }
                        Button {
                            showImporter = true
                        } label: {
                            Label("从备份恢复", systemImage: "square.and.arrow.down")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 20))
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
            .fileExporter(
                isPresented: $showExporter,
                document: backupDoc,
                contentType: .json,
                defaultFilename: "fitness-backup"
            ) { _ in }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    let accessing = url.startAccessingSecurityScopedResource()
                    defer { if accessing { url.stopAccessingSecurityScopedResource() } }
                    if let raw = try? Data(contentsOf: url), data.importBackup(raw) {
                        importSucceeded = true
                    } else {
                        importSucceeded = false
                    }
                    showImportAlert = true
                case .failure:
                    importSucceeded = false
                    showImportAlert = true
                }
            }
            .alert(importSucceeded ? "导入成功" : "导入失败", isPresented: $showImportAlert) {
                Button("好") {}
            } message: {
                Text(importSucceeded ? "训练记录已从备份恢复。" : "这个文件不是有效的训练记录备份，现有数据没有改动。")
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
                    VStack(spacing: 10) {
                        trendCard(id: id, rows: rows)
                            .padding(.horizontal, 16)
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

    /// 动作历史顶部的「个人最佳 + 最近几次最大重量趋势」
    private func trendCard(id: UUID, rows: [ExerciseRecordRow]) -> some View {
        let trend = rows.reversed().map { $0.heaviest }
        return VStack(alignment: .leading, spacing: 8) {
            if let best = data.personalBest(for: id) {
                HStack {
                    Label("个人最佳", systemImage: "trophy.fill")
                        .font(.system(size: Metrics.caption, weight: .semibold))
                        .foregroundColor(Color("AccentColor"))
                    Spacer()
                    Text("\(weightText(best.weight)) 公斤 × \(best.reps) 次")
                        .font(.system(size: Metrics.body, weight: .semibold))
                }
            }
            if trend.count >= 2 {
                Text("最近 \(trend.count) 次最大重量")
                    .font(.system(size: Metrics.caption))
                    .foregroundColor(.secondary)
                TrendChartView(values: trend)
                    .frame(height: 64)
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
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
