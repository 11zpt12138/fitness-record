import Foundation

/// 内置动作库的单个条目，数据来自网页版 `FitnessWeb/exercises.js`，两边保持同步。
struct LibraryExercise {
    let name: String
    let group: String
    let equip: String
    let en: String
}

enum ExerciseLibrary {
    /// 动作库版本，用于把旧安装里只有 10 个动作的数据一次性升级到完整库
    static let version = 2

    /// 分类顺序，选动作页的横条按这个顺序排
    static let groups: [String] = ["胸", "背", "肩", "臂", "腿", "臀", "核心", "有氧"]

    static let items: [LibraryExercise] = [
        // 胸
        LibraryExercise(name: "平板杠铃卧推", group: "胸", equip: "杠铃", en: "Barbell Bench Press"),
        LibraryExercise(name: "上斜杠铃卧推", group: "胸", equip: "杠铃", en: "Incline Barbell Bench Press"),
        LibraryExercise(name: "下斜杠铃卧推", group: "胸", equip: "杠铃", en: "Decline Barbell Bench Press"),
        LibraryExercise(name: "平板哑铃卧推", group: "胸", equip: "哑铃", en: "Dumbbell Bench Press"),
        LibraryExercise(name: "上斜哑铃卧推", group: "胸", equip: "哑铃", en: "Incline Dumbbell Press"),
        LibraryExercise(name: "下斜哑铃卧推", group: "胸", equip: "哑铃", en: "Decline Dumbbell Press"),
        LibraryExercise(name: "哑铃飞鸟", group: "胸", equip: "哑铃", en: "Dumbbell Fly"),
        LibraryExercise(name: "上斜哑铃飞鸟", group: "胸", equip: "哑铃", en: "Incline Dumbbell Fly"),
        LibraryExercise(name: "绳索夹胸", group: "胸", equip: "绳索", en: "Cable Crossover"),
        LibraryExercise(name: "下斜绳索夹胸", group: "胸", equip: "绳索", en: "High to Low Cable Fly"),
        LibraryExercise(name: "蝴蝶机夹胸", group: "胸", equip: "器械", en: "Pec Deck Fly"),
        LibraryExercise(name: "器械推胸", group: "胸", equip: "器械", en: "Chest Press Machine"),
        LibraryExercise(name: "史密斯卧推", group: "胸", equip: "器械", en: "Smith Machine Bench Press"),
        LibraryExercise(name: "双杠臂屈伸", group: "胸", equip: "自重", en: "Chest Dip"),
        LibraryExercise(name: "俯卧撑", group: "胸", equip: "自重", en: "Push Up"),
        LibraryExercise(name: "上斜俯卧撑", group: "胸", equip: "自重", en: "Incline Push Up"),
        LibraryExercise(name: "下斜俯卧撑", group: "胸", equip: "自重", en: "Decline Push Up"),
        LibraryExercise(name: "哑铃仰卧上拉", group: "胸", equip: "哑铃", en: "Dumbbell Pullover"),
        LibraryExercise(name: "地板卧推", group: "胸", equip: "杠铃", en: "Floor Press"),
        // 背
        LibraryExercise(name: "引体向上", group: "背", equip: "自重", en: "Pull Up"),
        LibraryExercise(name: "反握引体向上", group: "背", equip: "自重", en: "Chin Up"),
        LibraryExercise(name: "辅助引体向上", group: "背", equip: "器械", en: "Assisted Pull Up"),
        LibraryExercise(name: "高位下拉", group: "背", equip: "器械", en: "Lat Pulldown"),
        LibraryExercise(name: "窄握高位下拉", group: "背", equip: "器械", en: "Close Grip Lat Pulldown"),
        LibraryExercise(name: "杠铃划船", group: "背", equip: "杠铃", en: "Barbell Row"),
        LibraryExercise(name: "俯身哑铃划船", group: "背", equip: "哑铃", en: "Bent Over Dumbbell Row"),
        LibraryExercise(name: "单臂哑铃划船", group: "背", equip: "哑铃", en: "One Arm Dumbbell Row"),
        LibraryExercise(name: "T杠划船", group: "背", equip: "杠铃", en: "T Bar Row"),
        LibraryExercise(name: "坐姿绳索划船", group: "背", equip: "绳索", en: "Seated Cable Row"),
        LibraryExercise(name: "器械划船", group: "背", equip: "器械", en: "Machine Row"),
        LibraryExercise(name: "单臂绳索划船", group: "背", equip: "绳索", en: "Single Arm Cable Row"),
        LibraryExercise(name: "反向划船", group: "背", equip: "自重", en: "Inverted Row"),
        LibraryExercise(name: "传统硬拉", group: "背", equip: "杠铃", en: "Deadlift"),
        LibraryExercise(name: "罗马尼亚硬拉", group: "背", equip: "杠铃", en: "Romanian Deadlift"),
        LibraryExercise(name: "直腿硬拉", group: "背", equip: "杠铃", en: "Stiff Leg Deadlift"),
        LibraryExercise(name: "直臂下压", group: "背", equip: "绳索", en: "Straight Arm Pulldown"),
        LibraryExercise(name: "山羊挺身", group: "背", equip: "器械", en: "Back Extension"),
        LibraryExercise(name: "杠铃耸肩", group: "背", equip: "杠铃", en: "Barbell Shrug"),
        LibraryExercise(name: "哑铃耸肩", group: "背", equip: "哑铃", en: "Dumbbell Shrug"),
        // 肩
        LibraryExercise(name: "站姿杠铃推举", group: "肩", equip: "杠铃", en: "Overhead Press"),
        LibraryExercise(name: "坐姿杠铃推举", group: "肩", equip: "杠铃", en: "Seated Barbell Press"),
        LibraryExercise(name: "哑铃推肩", group: "肩", equip: "哑铃", en: "Dumbbell Shoulder Press"),
        LibraryExercise(name: "阿诺德推举", group: "肩", equip: "哑铃", en: "Arnold Press"),
        LibraryExercise(name: "史密斯推肩", group: "肩", equip: "器械", en: "Smith Machine Shoulder Press"),
        LibraryExercise(name: "哑铃侧平举", group: "肩", equip: "哑铃", en: "Dumbbell Lateral Raise"),
        LibraryExercise(name: "绳索侧平举", group: "肩", equip: "绳索", en: "Cable Lateral Raise"),
        LibraryExercise(name: "器械侧平举", group: "肩", equip: "器械", en: "Machine Lateral Raise"),
        LibraryExercise(name: "哑铃前平举", group: "肩", equip: "哑铃", en: "Front Raise"),
        LibraryExercise(name: "俯身哑铃飞鸟", group: "肩", equip: "哑铃", en: "Bent Over Reverse Fly"),
        LibraryExercise(name: "反向蝴蝶机", group: "肩", equip: "器械", en: "Reverse Pec Deck"),
        LibraryExercise(name: "杠铃直立划船", group: "肩", equip: "杠铃", en: "Upright Row"),
        LibraryExercise(name: "面拉", group: "肩", equip: "绳索", en: "Face Pull"),
        LibraryExercise(name: "倒立撑", group: "肩", equip: "自重", en: "Handstand Push Up"),
        LibraryExercise(name: "古巴推举", group: "肩", equip: "哑铃", en: "Cuban Press"),
        // 臂
        LibraryExercise(name: "杠铃弯举", group: "臂", equip: "杠铃", en: "Barbell Curl"),
        LibraryExercise(name: "哑铃弯举", group: "臂", equip: "哑铃", en: "Dumbbell Curl"),
        LibraryExercise(name: "锤式弯举", group: "臂", equip: "哑铃", en: "Hammer Curl"),
        LibraryExercise(name: "牧师凳弯举", group: "臂", equip: "器械", en: "Preacher Curl"),
        LibraryExercise(name: "绳索弯举", group: "臂", equip: "绳索", en: "Cable Curl"),
        LibraryExercise(name: "集中弯举", group: "臂", equip: "哑铃", en: "Concentration Curl"),
        LibraryExercise(name: "斜托哑铃弯举", group: "臂", equip: "哑铃", en: "Incline Dumbbell Curl"),
        LibraryExercise(name: "反握弯举", group: "臂", equip: "杠铃", en: "Reverse Curl"),
        LibraryExercise(name: "窄距卧推", group: "臂", equip: "杠铃", en: "Close Grip Bench Press"),
        LibraryExercise(name: "绳索下压", group: "臂", equip: "绳索", en: "Triceps Pushdown"),
        LibraryExercise(name: "单臂绳索下压", group: "臂", equip: "绳索", en: "Single Arm Pushdown"),
        LibraryExercise(name: "过顶哑铃臂屈伸", group: "臂", equip: "哑铃", en: "Overhead Dumbbell Extension"),
        LibraryExercise(name: "仰卧杠铃臂屈伸", group: "臂", equip: "杠铃", en: "Skull Crusher"),
        LibraryExercise(name: "凳上反屈伸", group: "臂", equip: "自重", en: "Bench Dip"),
        LibraryExercise(name: "杠铃腕弯举", group: "臂", equip: "杠铃", en: "Wrist Curl"),
        // 腿
        LibraryExercise(name: "杠铃深蹲", group: "腿", equip: "杠铃", en: "Barbell Back Squat"),
        LibraryExercise(name: "前蹲", group: "腿", equip: "杠铃", en: "Front Squat"),
        LibraryExercise(name: "高脚杯深蹲", group: "腿", equip: "哑铃", en: "Goblet Squat"),
        LibraryExercise(name: "史密斯深蹲", group: "腿", equip: "器械", en: "Smith Machine Squat"),
        LibraryExercise(name: "腿举", group: "腿", equip: "器械", en: "Leg Press"),
        LibraryExercise(name: "单腿腿举", group: "腿", equip: "器械", en: "Single Leg Press"),
        LibraryExercise(name: "哈克深蹲", group: "腿", equip: "器械", en: "Hack Squat"),
        LibraryExercise(name: "保加利亚分腿蹲", group: "腿", equip: "哑铃", en: "Bulgarian Split Squat"),
        LibraryExercise(name: "哑铃箭步蹲", group: "腿", equip: "哑铃", en: "Walking Lunge"),
        LibraryExercise(name: "反向箭步蹲", group: "腿", equip: "哑铃", en: "Reverse Lunge"),
        LibraryExercise(name: "腿屈伸", group: "腿", equip: "器械", en: "Leg Extension"),
        LibraryExercise(name: "俯卧腿弯举", group: "腿", equip: "器械", en: "Lying Leg Curl"),
        LibraryExercise(name: "坐姿腿弯举", group: "腿", equip: "器械", en: "Seated Leg Curl"),
        LibraryExercise(name: "站姿提踵", group: "腿", equip: "器械", en: "Standing Calf Raise"),
        LibraryExercise(name: "坐姿提踵", group: "腿", equip: "器械", en: "Seated Calf Raise"),
        LibraryExercise(name: "徒手深蹲", group: "腿", equip: "自重", en: "Bodyweight Squat"),
        LibraryExercise(name: "手枪深蹲", group: "腿", equip: "自重", en: "Pistol Squat"),
        LibraryExercise(name: "深蹲跳", group: "腿", equip: "自重", en: "Squat Jump"),
        LibraryExercise(name: "跳箱", group: "腿", equip: "自重", en: "Box Jump"),
        // 臀
        LibraryExercise(name: "杠铃臀推", group: "臀", equip: "杠铃", en: "Barbell Hip Thrust"),
        LibraryExercise(name: "臀桥", group: "臀", equip: "自重", en: "Glute Bridge"),
        LibraryExercise(name: "单腿臀桥", group: "臀", equip: "自重", en: "Single Leg Glute Bridge"),
        LibraryExercise(name: "髋外展", group: "臀", equip: "器械", en: "Hip Abduction"),
        LibraryExercise(name: "绳索后踢腿", group: "臀", equip: "绳索", en: "Cable Kickback"),
        LibraryExercise(name: "相扑硬拉", group: "臀", equip: "杠铃", en: "Sumo Deadlift"),
        LibraryExercise(name: "侧卧抬腿", group: "臀", equip: "自重", en: "Side Lying Leg Raise"),
        LibraryExercise(name: "弹力带侧步", group: "臀", equip: "弹力带", en: "Band Lateral Walk"),
        // 核心
        LibraryExercise(name: "卷腹", group: "核心", equip: "自重", en: "Crunch"),
        LibraryExercise(name: "仰卧起坐", group: "核心", equip: "自重", en: "Sit Up"),
        LibraryExercise(name: "悬垂举腿", group: "核心", equip: "自重", en: "Hanging Leg Raise"),
        LibraryExercise(name: "悬垂屈膝举腿", group: "核心", equip: "自重", en: "Hanging Knee Raise"),
        LibraryExercise(name: "仰卧举腿", group: "核心", equip: "自重", en: "Leg Raise"),
        LibraryExercise(name: "俄罗斯转体", group: "核心", equip: "负重", en: "Russian Twist"),
        LibraryExercise(name: "平板支撑", group: "核心", equip: "自重", en: "Plank"),
        LibraryExercise(name: "侧平板支撑", group: "核心", equip: "自重", en: "Side Plank"),
        LibraryExercise(name: "健腹轮", group: "核心", equip: "器械", en: "Ab Wheel Rollout"),
        LibraryExercise(name: "绳索卷腹", group: "核心", equip: "绳索", en: "Cable Crunch"),
        LibraryExercise(name: "死虫", group: "核心", equip: "自重", en: "Dead Bug"),
        LibraryExercise(name: "鸟狗", group: "核心", equip: "自重", en: "Bird Dog"),
        LibraryExercise(name: "登山跑", group: "核心", equip: "自重", en: "Mountain Climber"),
        LibraryExercise(name: "哑铃侧屈", group: "核心", equip: "哑铃", en: "Dumbbell Side Bend"),
        // 有氧
        LibraryExercise(name: "跑步机慢跑", group: "有氧", equip: "器械", en: "Treadmill Run"),
        LibraryExercise(name: "跑步机爬坡", group: "有氧", equip: "器械", en: "Incline Treadmill Walk"),
        LibraryExercise(name: "椭圆机", group: "有氧", equip: "器械", en: "Elliptical"),
        LibraryExercise(name: "划船机", group: "有氧", equip: "器械", en: "Rowing Machine"),
        LibraryExercise(name: "动感单车", group: "有氧", equip: "器械", en: "Stationary Bike"),
        LibraryExercise(name: "爬楼机", group: "有氧", equip: "器械", en: "Stair Climber"),
        LibraryExercise(name: "跳绳", group: "有氧", equip: "自重", en: "Jump Rope"),
        LibraryExercise(name: "开合跳", group: "有氧", equip: "自重", en: "Jumping Jack"),
        LibraryExercise(name: "波比跳", group: "有氧", equip: "自重", en: "Burpee"),
        LibraryExercise(name: "高抬腿", group: "有氧", equip: "自重", en: "High Knees"),
        LibraryExercise(name: "战绳", group: "有氧", equip: "器械", en: "Battle Rope"),
        LibraryExercise(name: "游泳", group: "有氧", equip: "自重", en: "Swimming"),
    ]

    private static let index: [String: LibraryExercise] = {
        Dictionary(items.map { ($0.name, $0) }, uniquingKeysWith: { first, _ in first })
    }()

    static func item(named name: String) -> LibraryExercise? {
        index[name]
    }
}
