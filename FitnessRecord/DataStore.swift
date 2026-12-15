import Foundation

/// 本地数据仓库。所有数据存成 Documents 目录下的一个 JSON 文件，
/// 每次变化立刻写盘，不依赖后端、不依赖登录。
final class DataStore: ObservableObject {

    @Published var exercises: [Exercise] = []
    @Published var workouts: [Workout] = []
    @Published var setRecords: [SetRecord] = []

    @Published var activeWorkoutID: UUID?
    @Published var currentExerciseID: UUID?
    @Published var nextWeight: Double = 20
    @Published var nextReps: Int = 10

    private struct Snapshot: Codable {
        var exercises: [Exercise]
        var workouts: [Workout]
        var setRecords: [SetRecord]
        var activeWorkoutID: UUID?
        var currentExerciseID: UUID?
        var nextWeight: Double
        var nextReps: Int
        /// 下面两个是后加的字段，旧版本数据里没有，用可选值兼容
        var libraryVersion: Int?
        var removedExercises: [String]?
    }

    /// 旧版本 10 个内置动作的旧名字 → 动作库里的规范名字，按 id 原地改名，历史记录不受影响
    private let legacyRenames: [String: String] = [
        "平板卧推": "平板杠铃卧推",
        "深蹲": "杠铃深蹲",
        "侧平举": "哑铃侧平举"
    ]

    private var removedExercises: [String] = []

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("fitness-data.json")
    }()

    init() {
        load()
        seedDemoIfNeeded()
    }

    // MARK: - 演示数据（仅用于云端模拟器自动截图）

    /// 启动参数带 -demo 时，在空数据下生成一份示例，方便自动截图展示姿势卡 / 历史趋势。
    /// 正常启动（不带参数）完全不会走到这里，真实用户数据不受影响。
    static let isDemoLaunch = ProcessInfo.processInfo.arguments.contains("-demo")

    private func seedDemoIfNeeded() {
        guard DataStore.isDemoLaunch, workouts.isEmpty else { return }
        guard let bench = exercises.first(where: { $0.name == "平板杠铃卧推" })?.id,
              let squat = exercises.first(where: { $0.name == "杠铃深蹲" })?.id else { return }
        let now = Date()
        // 过去三次深蹲，重量递增，用于历史页的趋势图
        let history: [(Int, Double, Int)] = [(7, 40, 8), (4, 45, 8), (2, 50, 6)]
        for (daysAgo, weight, reps) in history {
            let day = Calendar.current.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            let start = day.addingTimeInterval(-3600 * 3)
            let w = Workout(date: start, startTime: start, endTime: start.addingTimeInterval(2400), exerciseIDs: [squat])
            workouts.append(w)
            for i in 1...3 {
                setRecords.append(SetRecord(workoutID: w.id, exerciseID: squat, setNumber: i, weight: weight, reps: reps, completedAt: start.addingTimeInterval(Double(i) * 240)))
            }
        }
        // 当前进行中的训练：平板杠铃卧推已有两组
        let current = Workout(date: now, startTime: now.addingTimeInterval(-600), endTime: nil, exerciseIDs: [bench, squat])
        workouts.append(current)
        activeWorkoutID = current.id
        currentExerciseID = bench
        for i in 1...2 {
            setRecords.append(SetRecord(workoutID: current.id, exerciseID: bench, setNumber: i, weight: 60, reps: 10, completedAt: now.addingTimeInterval(Double(i - 2) * 180)))
        }
        prepareDefaults()
        save()
    }

    // MARK: - 持久化

    func save() {
        let snapshot = Snapshot(
            exercises: exercises,
            workouts: workouts,
            setRecords: setRecords,
            activeWorkoutID: activeWorkoutID,
            currentExerciseID: currentExerciseID,
            nextWeight: nextWeight,
            nextReps: nextReps,
            libraryVersion: ExerciseLibrary.version,
            removedExercises: removedExercises
        )
        do {
            let data = try JSONEncoder().encode(snapshot)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("保存失败：\(error.localizedDescription)")
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else {
            seedExercises()
            return
        }
        exercises = snapshot.exercises
        workouts = snapshot.workouts
        setRecords = snapshot.setRecords
        activeWorkoutID = snapshot.activeWorkoutID
        currentExerciseID = snapshot.currentExerciseID
        nextWeight = snapshot.nextWeight
        nextReps = snapshot.nextReps
        removedExercises = snapshot.removedExercises ?? []

        if migrateLibrary(fromVersion: snapshot.libraryVersion ?? 1) {
            save()
        }
    }

    private func seedExercises() {
        exercises = ExerciseLibrary.items.map {
            Exercise(name: $0.name, muscleGroup: $0.group, equip: $0.equip, en: $0.en)
        }
        save()
    }

    /// 老数据升级：先按规范名改名并对齐器械/英文名，再把动作库里缺的一次性补进来。
    /// 用户自己新建的动作、以及将来删掉不再想要的库内动作（记在 removedExercises）都不会被动。
    private func migrateLibrary(fromVersion: Int) -> Bool {
        var changed = false

        for index in exercises.indices {
            if let renamed = legacyRenames[exercises[index].name] {
                exercises[index].name = renamed
                changed = true
            }
            if let item = ExerciseLibrary.item(named: exercises[index].name) {
                if exercises[index].equip.isEmpty {
                    exercises[index].equip = item.equip
                    changed = true
                }
                if exercises[index].en.isEmpty {
                    exercises[index].en = item.en
                    changed = true
                }
                if exercises[index].muscleGroup.isEmpty {
                    exercises[index].muscleGroup = item.group
                    changed = true
                }
            }
        }

        if fromVersion < ExerciseLibrary.version {
            let have = Set(exercises.map { $0.name })
            let removed = Set(removedExercises)
            for item in ExerciseLibrary.items where !have.contains(item.name) && !removed.contains(item.name) {
                exercises.append(Exercise(name: item.name, muscleGroup: item.group, equip: item.equip, en: item.en))
            }
            changed = true
        }

        return changed
    }

    // MARK: - 查询

    var activeWorkout: Workout? {
        guard let id = activeWorkoutID else { return nil }
        return workouts.first { $0.id == id }
    }

    var finishedWorkouts: [Workout] {
        workouts.filter { $0.isFinished }.sorted { $0.startTime > $1.startTime }
    }

    var lastWorkout: Workout? { finishedWorkouts.first }

    func exercise(with id: UUID) -> Exercise? { exercises.first { $0.id == id } }

    func exerciseName(_ id: UUID) -> String { exercise(with: id)?.name ?? "未知动作" }

    /// 当前组数直接由组记录条数数出来，不存任何计数字段。
    func sets(workoutID: UUID, exerciseID: UUID) -> [SetRecord] {
        setRecords
            .filter { $0.workoutID == workoutID && $0.exerciseID == exerciseID }
            .sorted { $0.setNumber < $1.setNumber }
    }

    func setCount(workoutID: UUID, exerciseID: UUID) -> Int {
        sets(workoutID: workoutID, exerciseID: exerciseID).count
    }

    func totalSets(workoutID: UUID) -> Int {
        setRecords.filter { $0.workoutID == workoutID }.count
    }

    func currentSetCount() -> Int {
        guard let w = activeWorkoutID, let e = currentExerciseID else { return 0 }
        return setCount(workoutID: w, exerciseID: e)
    }

    func totalCurrentSets() -> Int {
        guard let w = activeWorkoutID else { return 0 }
        return totalSets(workoutID: w)
    }

    /// 按动作反查最近十次：只取已结束的训练，按时间倒序。
    func recentRecords(for exerciseID: UUID, limit: Int = 10) -> [ExerciseRecordRow] {
        finishedWorkouts.compactMap { workout in
            let rows = sets(workoutID: workout.id, exerciseID: exerciseID)
            return rows.isEmpty ? nil : ExerciseRecordRow(workout: workout, sets: rows)
        }
        .prefix(limit)
        .map { $0 }
    }

    /// 最近练过的动作，按最后完成那组的时间倒序，用于选动作页的「最近」分类。
    func recentExerciseIDs(limit: Int = 24) -> [UUID] {
        var seen = Set<UUID>()
        var ids: [UUID] = []
        for record in setRecords.sorted(by: { $0.completedAt > $1.completedAt }) {
            if seen.contains(record.exerciseID) { continue }
            if exercise(with: record.exerciseID) == nil { continue }
            seen.insert(record.exerciseID)
            ids.append(record.exerciseID)
            if ids.count >= limit { break }
        }
        return ids
    }

    // MARK: - 训练流程

    func startWorkout(exerciseIDs: [UUID]) {
        guard !exerciseIDs.isEmpty else { return }
        let now = Date()
        let workout = Workout(date: now, startTime: now, endTime: nil, exerciseIDs: exerciseIDs)
        workouts.append(workout)
        activeWorkoutID = workout.id
        currentExerciseID = exerciseIDs.first
        prepareDefaults()
        save()
    }

    func switchExercise(_ id: UUID) {
        guard let w = activeWorkout, w.exerciseIDs.contains(id) else { return }
        currentExerciseID = id
        prepareDefaults()
        save()
    }

    /// 下一组的默认值：本次上一组 → 上次训练该动作最后一组 → 20 公斤 10 次
    func prepareDefaults() {
        guard let wID = activeWorkoutID, let eID = currentExerciseID else { return }
        if let last = sets(workoutID: wID, exerciseID: eID).last {
            nextWeight = last.weight
            nextReps = last.reps
            return
        }
        let past = workouts
            .filter { $0.id != wID && $0.isFinished }
            .sorted { $0.startTime > $1.startTime }
        for workout in past {
            if let last = sets(workoutID: workout.id, exerciseID: eID).last {
                nextWeight = last.weight
                nextReps = last.reps
                return
            }
        }
        nextWeight = 20
        nextReps = 10
    }

    /// 单击「+1 组」：零输入，直接沿用默认值写入一条新组记录。
    func addSet() {
        guard let wID = activeWorkoutID, let eID = currentExerciseID else { return }
        let number = setCount(workoutID: wID, exerciseID: eID) + 1
        let record = SetRecord(
            workoutID: wID,
            exerciseID: eID,
            setNumber: number,
            weight: nextWeight,
            reps: nextReps,
            completedAt: Date()
        )
        setRecords.append(record)
        save()
    }

    func undoLastSet() {
        guard let wID = activeWorkoutID, let eID = currentExerciseID else { return }
        guard let last = sets(workoutID: wID, exerciseID: eID).last else { return }
        setRecords.removeAll { $0.id == last.id }
        prepareDefaults()
        save()
    }

    func removeExerciseFromActiveWorkout(_ id: UUID) {
        guard let wID = activeWorkoutID else { return }
        setRecords.removeAll { $0.workoutID == wID && $0.exerciseID == id }
        if var workout = workouts.first(where: { $0.id == wID }) {
            workout.exerciseIDs.removeAll { $0 == id }
            if let index = workouts.firstIndex(where: { $0.id == wID }) {
                workouts[index] = workout
            }
        }
        if currentExerciseID == id {
            currentExerciseID = workouts.first(where: { $0.id == wID })?.exerciseIDs.first
            prepareDefaults()
        }
        save()
    }

    func endWorkout() {
        guard let wID = activeWorkoutID else { return }
        if let index = workouts.firstIndex(where: { $0.id == wID }) {
            workouts[index].endTime = Date()
        }
        activeWorkoutID = nil
        currentExerciseID = nil
        save()
    }

    /// 一次训练（含进行中的）的总结：总组数、总容量、用时、刷新个人纪录的动作。
    /// 必须在 endWorkout() 之前调用，PR 判断会自动排除本场训练。
    func summary(for workoutID: UUID) -> WorkoutSummary? {
        guard let workout = workouts.first(where: { $0.id == workoutID }) else { return nil }
        let records = setRecords.filter { $0.workoutID == workoutID }
        let volume = records.reduce(0.0) { $0 + $1.weight * Double($1.reps) }
        let end = workout.endTime ?? Date()
        let duration = end.timeIntervalSince(workout.startTime)

        var prs: [String] = []
        for exID in workout.exerciseIDs {
            let mine = records.filter { $0.exerciseID == exID }
            guard let myBest = bestSet(mine) else { continue }
            if let previous = personalBest(for: exID, excludingWorkout: workoutID), isBetter(myBest, than: previous) {
                prs.append(exerciseName(exID))
            }
        }

        return WorkoutSummary(
            workoutID: workoutID,
            date: workout.startTime,
            duration: duration,
            exerciseCount: workout.exerciseIDs.count,
            totalSets: records.count,
            totalVolume: volume,
            prs: prs
        )
    }

    /// 个人最佳：先比重量，同重量再比次数。
    func personalBest(for exerciseID: UUID, excludingWorkout: UUID? = nil) -> (weight: Double, reps: Int)? {
        let finishedIDs = Set(finishedWorkouts.map { $0.id })
        let candidates = setRecords.filter {
            $0.exerciseID == exerciseID && finishedIDs.contains($0.workoutID) && $0.workoutID != excludingWorkout
        }
        return bestSet(candidates)
    }

    private func bestSet(_ list: [SetRecord]) -> (weight: Double, reps: Int)? {
        guard var best = list.first.map({ (weight: $0.weight, reps: $0.reps) }) else { return nil }
        for item in list.dropFirst() {
            if item.weight > best.weight || (item.weight == best.weight && item.reps > best.reps) {
                best = (item.weight, item.reps)
            }
        }
        return best
    }

    private func isBetter(_ a: (weight: Double, reps: Int), than b: (weight: Double, reps: Int)) -> Bool {
        a.weight > b.weight || (a.weight == b.weight && a.reps > b.reps)
    }

    // MARK: - 自定义动作与导出

    /// 新建自定义动作；如果同名动作已经存在（可能上次就建过），直接返回已有的那个，不重复添加。
    @discardableResult
    func findOrAddCustomExercise(name: String, muscleGroup: String) -> Exercise? {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "  ", with: " ")
        guard !clean.isEmpty else { return nil }
        if let existing = exercises.first(where: { $0.name.caseInsensitiveCompare(clean) == .orderedSame }) {
            return existing
        }
        let exercise = Exercise(name: clean, muscleGroup: muscleGroup, isCustom: true)
        exercises.append(exercise)
        save()
        return exercise
    }

    /// 整库 JSON 备份（免费功能）：动作库、训练、组记录、进行中的训练都能完整恢复。
    func exportBackup() -> Data {
        let snapshot = Snapshot(
            exercises: exercises,
            workouts: workouts,
            setRecords: setRecords,
            activeWorkoutID: activeWorkoutID,
            currentExerciseID: currentExerciseID,
            nextWeight: nextWeight,
            nextReps: nextReps,
            libraryVersion: ExerciseLibrary.version,
            removedExercises: removedExercises
        )
        return (try? JSONEncoder().encode(snapshot)) ?? Data()
    }

    /// 从 JSON 备份恢复，成功返回 true；格式不对时不改动现有数据。
    @discardableResult
    func importBackup(_ data: Data) -> Bool {
        guard let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else { return false }
        exercises = snapshot.exercises
        workouts = snapshot.workouts
        setRecords = snapshot.setRecords
        activeWorkoutID = snapshot.activeWorkoutID
        currentExerciseID = snapshot.currentExerciseID
        nextWeight = snapshot.nextWeight
        nextReps = snapshot.nextReps
        removedExercises = snapshot.removedExercises ?? []
        _ = migrateLibrary(fromVersion: snapshot.libraryVersion ?? 1)
        save()
        return true
    }

    func exportCSV() -> String {
        var lines = ["日期,动作,第几组,重量(kg),次数,完成时间"]
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        for record in setRecords.sorted(by: { $0.completedAt < $1.completedAt }) {
            let parts = [
                formatter.string(from: record.completedAt),
                exerciseName(record.exerciseID),
                String(record.setNumber),
                String(format: "%g", record.weight),
                String(record.reps),
                formatter.string(from: record.completedAt)
            ]
            lines.append(parts.joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }
}
