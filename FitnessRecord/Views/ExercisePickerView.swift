import SwiftUI

struct ExercisePickerView: View {
    enum Mode { case multiple, single }

    @EnvironmentObject var data: DataStore
    @Environment(\.dismiss) private var dismiss

    let mode: Mode
    @Binding var selectedIDs: [UUID]
    let limit: Int
    var onLimitReached: (() -> Void)? = nil
    var onSingleSelect: ((Exercise) -> Void)? = nil
    var onConfirm: (() -> Void)? = nil

    /// 分类横条里的两个固定项，其余来自 ExerciseLibrary.groups
    private let allGroup = "全部"
    private let recentGroup = "最近"

    @State private var query = ""
    @State private var activeGroup = "全部"
    @State private var showAddCustom = false
    @State private var customName = ""
    @State private var customGroup = "胸"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                groupBar
                content
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(titleText)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: searchBinding,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "搜索动作，如 卧推 / bench / 绳索"
            )
            .autocorrectionDisabled(true)
            .textInputAutocapitalization(.never)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItemGroup(placement: .confirmationAction) {
                    Button("新建") {
                        startCreatingCustom(prefill: trimmedQuery)
                    }
                    if mode == .multiple {
                        Button("确认 \(selectedIDs.count)/\(limit)") {
                            onConfirm?()
                            dismiss()
                        }
                        .disabled(selectedIDs.isEmpty)
                    }
                }
            }
            .sheet(isPresented: $showAddCustom) {
                customSheet
            }
        }
    }

    private var titleText: String {
        mode == .multiple ? "选择动作（最多 \(limit) 个）" : "选择一个动作"
    }

    /// 一开始打字就自动切回「全部」，避免停在「有氧」里搜「卧推」搜不到。
    private var searchBinding: Binding<String> {
        Binding(
            get: { query },
            set: { newValue in
                query = newValue
                if !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && activeGroup != allGroup {
                    activeGroup = allGroup
                }
            }
        )
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - 分类横条

    private var availableGroups: [String] {
        var groups = [allGroup, recentGroup] + ExerciseLibrary.groups
        let extras = Set(data.exercises.map { effectiveGroup($0) })
            .filter { !groups.contains($0) }
            .sorted()
        groups.append(contentsOf: extras)
        return groups
    }

    private var groupBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(availableGroups, id: \.self) { group in
                    Button {
                        activeGroup = group
                    } label: {
                        Text(group)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(group == activeGroup ? .white : .secondary)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 36)
                            .background(
                                Capsule().fill(group == activeGroup ? Color("AccentColor") : Color(.systemGray5))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color(.systemBackground))
    }

    // MARK: - 列表内容

    private struct ExerciseSection: Identifiable {
        let title: String
        let exercises: [Exercise]
        var id: String { title }
    }

    private var content: some View {
        let pool = filteredExercises
        return Group {
            if pool.isEmpty {
                emptyState
            } else if activeGroup == allGroup && trimmedQuery.isEmpty {
                groupedList
            } else {
                plainList(pool)
            }
        }
    }

    private var groupedList: some View {
        let sections = groupedSections
        return List {
            ForEach(sections) { section in
                Section {
                    ForEach(section.exercises) { exercise in
                        row(exercise)
                    }
                } header: {
                    HStack {
                        Text(section.title)
                        Spacer()
                        Text("\(section.exercises.count)")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func plainList(_ items: [Exercise]) -> some View {
        List {
            Section {
                ForEach(items) { exercise in
                    row(exercise)
                }
            } header: {
                Text(listHeader(count: items.count))
            }
        }
        .listStyle(.insetGrouped)
    }

    private func listHeader(count: Int) -> String {
        if !trimmedQuery.isEmpty { return "找到 \(count) 个动作" }
        if activeGroup == recentGroup { return "最近练过 \(count) 个" }
        return "\(count) 个动作"
    }

    private func row(_ exercise: Exercise) -> some View {
        Button {
            tapped(exercise)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected(exercise.id) ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected(exercise.id) ? Color("AccentColor") : .secondary)
                    .font(.system(size: Metrics.body))
                VStack(alignment: .leading, spacing: 2) {
                    Text(highlightedName(exercise.name))
                        .font(.system(size: Metrics.body))
                        .foregroundColor(.primary)
                    Text(subtitle(for: exercise))
                        .font(.system(size: Metrics.caption))
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .contentShape(Rectangle())
            .frame(minHeight: Metrics.minTap)
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Spacer(minLength: 40)
            Image(systemName: trimmedQuery.isEmpty ? "tray" : "magnifyingglass")
                .font(.system(size: 36))
                .foregroundColor(.secondary.opacity(0.6))

            if !trimmedQuery.isEmpty {
                Text("没有找到「\(trimmedQuery)」")
                    .font(.system(size: Metrics.body, weight: .semibold))
                Text("换个叫法试试，或直接建成自己的动作")
                    .font(.system(size: Metrics.caption))
                    .foregroundColor(.secondary)
                Button {
                    startCreatingCustom(prefill: trimmedQuery)
                } label: {
                    Label("新建「\(trimmedQuery)」", systemImage: "plus.circle")
                }
                .modifier(SecondaryButton())
                .padding(.horizontal, 36)
                .padding(.top, 6)
            } else if activeGroup == recentGroup {
                Text("还没有练过的动作")
                    .font(.system(size: Metrics.body, weight: .semibold))
                Text("先练几组，这里会变成最近常用的动作")
                    .font(.system(size: Metrics.caption))
                    .foregroundColor(.secondary)
            } else {
                Text("这个分类还没有动作")
                    .font(.system(size: Metrics.body, weight: .semibold))
                Text("可以点右上角「新建」自己加一个")
                    .font(.system(size: Metrics.caption))
                    .foregroundColor(.secondary)
            }

            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .multilineTextAlignment(.center)
    }

    // MARK: - 过滤与排序

    private func effectiveGroup(_ exercise: Exercise) -> String {
        exercise.muscleGroup.isEmpty ? "其他" : exercise.muscleGroup
    }

    private var groupedSections: [ExerciseSection] {
        var order = ExerciseLibrary.groups
        let extras = Set(data.exercises.map { effectiveGroup($0) })
            .filter { !order.contains($0) }
            .sorted()
        order.append(contentsOf: extras)
        return order.compactMap { group in
            let items = data.exercises.filter { effectiveGroup($0) == group }
            return items.isEmpty ? nil : ExerciseSection(title: group, exercises: items)
        }
    }

    private var filteredExercises: [Exercise] {
        var pool: [Exercise]
        if activeGroup == recentGroup {
            pool = data.recentExerciseIDs().compactMap { data.exercise(with: $0) }
        } else if activeGroup == allGroup {
            pool = data.exercises
        } else {
            pool = data.exercises.filter { effectiveGroup($0) == activeGroup }
        }

        let raw = trimmedQuery.lowercased()
        guard !raw.isEmpty else { return pool }

        let compact = raw.replacingOccurrences(of: " ", with: "")
        let tokens = raw.split(separator: " ").map(String.init)

        return pool
            .map { exercise -> (Exercise, Int) in
                (exercise, matchScore(exercise, q: compact, tokens: tokens))
            }
            .filter { $0.1 > 0 }
            .sorted { left, right in
                if left.1 != right.1 { return left.1 > right.1 }
                let leftIndex = data.exercises.firstIndex(of: left.0) ?? Int.max
                let rightIndex = data.exercises.firstIndex(of: right.0) ?? Int.max
                return leftIndex < rightIndex
            }
            .map { $0.0 }
    }

    private func normalize(_ value: String) -> String {
        value.lowercased().replacingOccurrences(of: " ", with: "")
    }

    /// 排序规则与网页版一致：名字完全一致 > 名字开头 > 名字包含 > 英文名 > 多词匹配 > 分类 > 器械
    private func matchScore(_ exercise: Exercise, q: String, tokens: [String]) -> Int {
        let name = normalize(exercise.name)
        let en = normalize(exercise.en)
        let group = normalize(effectiveGroup(exercise))
        let equip = normalize(exercise.equip)

        if name == q { return 100 }
        if name.hasPrefix(q) { return 90 }
        if name.contains(q) { return 80 }
        if en == q { return 75 }
        if en.hasPrefix(q) { return 70 }
        if en.contains(q) { return 60 }
        if tokens.count > 1 {
            let text = name + en
            if tokens.allSatisfy({ text.contains($0) }) { return 55 }
        }
        if group.contains(q) { return 35 }
        if equip.contains(q) { return 30 }
        return 0
    }

    private func subtitle(for exercise: Exercise) -> String {
        var parts: [String] = []
        if !exercise.muscleGroup.isEmpty { parts.append(exercise.muscleGroup) }
        if !exercise.equip.isEmpty { parts.append(exercise.equip) }
        if exercise.isCustom { parts.append("自定义") }
        return parts.joined(separator: " · ")
    }

    /// 搜索命中的字高亮加粗，和网页版的黄底一致
    private func highlightedName(_ name: String) -> AttributedString {
        var attributed = AttributedString(name)
        let q = trimmedQuery
        guard !q.isEmpty,
              let match = name.range(of: q, options: .caseInsensitive) else {
            return attributed
        }
        let lowerOffset = name.distance(from: name.startIndex, to: match.lowerBound)
        let length = name.distance(from: match.lowerBound, to: match.upperBound)
        let start = attributed.characters.index(attributed.characters.startIndex, offsetBy: lowerOffset)
        let end = attributed.characters.index(start, offsetBy: length)
        attributed[start..<end].backgroundColor = Color(red: 1.0, green: 0.88, blue: 0.65)
        attributed[start..<end].font = .system(size: Metrics.body, weight: .bold)
        return attributed
    }

    // MARK: - 选择

    private func isSelected(_ id: UUID) -> Bool { selectedIDs.contains(id) }

    private func tapped(_ exercise: Exercise) {
        if mode == .single {
            onSingleSelect?(exercise)
            dismiss()
            return
        }
        if isSelected(exercise.id) {
            selectedIDs.removeAll { $0 == exercise.id }
        } else if selectedIDs.count < limit {
            selectedIDs.append(exercise.id)
        } else {
            onLimitReached?()
        }
    }

    // MARK: - 新建动作

    private func startCreatingCustom(prefill: String) {
        customName = prefill.trimmingCharacters(in: .whitespacesAndNewlines)
        if activeGroup != allGroup && activeGroup != recentGroup && ExerciseLibrary.groups.contains(activeGroup) {
            customGroup = activeGroup
        }
        showAddCustom = true
    }

    private func saveCustom() {
        guard let exercise = data.findOrAddCustomExercise(name: customName, muscleGroup: customGroup) else { return }
        if mode == .multiple, !isSelected(exercise.id), selectedIDs.count < limit {
            selectedIDs.append(exercise.id)
        }
        customName = ""
        query = ""
        activeGroup = allGroup
        showAddCustom = false
    }

    private var customSheet: some View {
        NavigationStack {
            Form {
                Section("动作名称") {
                    TextField("例如：器械夹胸", text: $customName)
                        .font(.system(size: Metrics.body))
                }
                Section("放进哪个分类") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(ExerciseLibrary.groups, id: \.self) { group in
                                Button {
                                    customGroup = group
                                } label: {
                                    Text(group)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(customGroup == group ? .white : .secondary)
                                        .padding(.horizontal, 14)
                                        .frame(minHeight: 36)
                                        .background(
                                            Capsule().fill(customGroup == group ? Color("AccentColor") : Color(.systemGray5))
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                Section {
                    Text("新建的动作只存在这台 iPhone 上，会出现在「全部」和你选的分类里。")
                        .font(.system(size: Metrics.caption))
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("新建动作")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { showAddCustom = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { saveCustom() }
                        .disabled(customName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
