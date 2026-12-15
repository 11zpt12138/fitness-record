import Foundation

/// 动作：名称、部位、器械、英文名、是否自定义
struct Exercise: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var muscleGroup: String
    var equip: String
    var en: String
    var isCustom: Bool

    init(id: UUID = UUID(), name: String, muscleGroup: String, equip: String = "", en: String = "", isCustom: Bool = false) {
        self.id = id
        self.name = name
        self.muscleGroup = muscleGroup
        self.equip = equip
        self.en = en
        self.isCustom = isCustom
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, muscleGroup, equip, en, isCustom
    }

    /// 旧版本存的数据没有 equip / en，按空字符串读，避免升级后读不出历史数据。
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        muscleGroup = try container.decodeIfPresent(String.self, forKey: .muscleGroup) ?? ""
        equip = try container.decodeIfPresent(String.self, forKey: .equip) ?? ""
        en = try container.decodeIfPresent(String.self, forKey: .en) ?? ""
        isCustom = try container.decodeIfPresent(Bool.self, forKey: .isCustom) ?? false
    }
}

/// 训练：日期、开始时间、结束时间、本次选择的动作
struct Workout: Codable, Identifiable, Hashable {
    let id: UUID
    var date: Date
    var startTime: Date
    var endTime: Date?
    var exerciseIDs: [UUID]

    init(id: UUID = UUID(), date: Date = Date(), startTime: Date = Date(), endTime: Date? = nil, exerciseIDs: [UUID] = []) {
        self.id = id
        self.date = date
        self.startTime = startTime
        self.endTime = endTime
        self.exerciseIDs = exerciseIDs
    }

    var isFinished: Bool { endTime != nil }
}

/// 组记录：属于哪次训练、哪个动作、第几组、重量、次数、完成时间
struct SetRecord: Codable, Identifiable, Hashable {
    let id: UUID
    var workoutID: UUID
    var exerciseID: UUID
    var setNumber: Int
    var weight: Double
    var reps: Int
    var completedAt: Date

    init(id: UUID = UUID(), workoutID: UUID, exerciseID: UUID, setNumber: Int, weight: Double, reps: Int, completedAt: Date = Date()) {
        self.id = id
        self.workoutID = workoutID
        self.exerciseID = exerciseID
        self.setNumber = setNumber
        self.weight = weight
        self.reps = reps
        self.completedAt = completedAt
    }
}

/// 按动作反查时的一行结果
struct ExerciseRecordRow: Identifiable {
    let id = UUID()
    let workout: Workout
    let sets: [SetRecord]

    var heaviest: Double { sets.map(\.weight).max() ?? 0 }
    var repsText: String { sets.map { String($0.reps) }.joined(separator: " / ") }
}

/// 一次训练结束后的总结（用于结束训练总结页）
struct WorkoutSummary: Identifiable {
    let id = UUID()
    let workoutID: UUID
    let date: Date
    let duration: TimeInterval
    let exerciseCount: Int
    let totalSets: Int
    let totalVolume: Double
    let prs: [String]
}

enum AppLimit {
    static func maxExercises(isPro: Bool) -> Int { isPro ? 6 : 2 }
    static func visibleWorkouts(isPro: Bool) -> Int { isPro ? Int.max : 5 }
}
