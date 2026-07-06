import SwiftUI

// MARK: - 爱云校-学生请假管理（从消息列表进入，移植自 NIUBI）

private func pingFang(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
    .custom("PingFang SC", size: size).weight(weight)
}

struct LeaveManagementView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        // 注意：状态相关内容全部放在 LeaveScreen 子视图里，
        // GeometryReader 闭包只取尺寸（闭包不会因状态变化重跑）
        GeometryReader { proxy in
            LeaveScreen(screenWidth: proxy.size.width,
                        screenHeight: proxy.size.height,
                        onBack: { dismiss() })
        }
    }
}

private struct LeaveScreen: View {
    let screenWidth: CGFloat
    let screenHeight: CGFloat
    let onBack: () -> Void

    private let designWidth: CGFloat = 430
    private let background = Color(red: 0.934, green: 0.946, blue: 0.958)

    @State private var record = LeaveRecord()
    @State private var isEditing = false
    @State private var detailRecord: LeaveRecord? = nil   // 用于展示详情页的记录

    private var records: [LeaveRecord] {
        LeaveRecord.sampleRecords(named: record.name) + [record]
    }

    private var detailRecords: [LeaveRecord] {
        records.reversed()
    }

    var body: some View {
        let scale = screenWidth / designWidth

        ZStack(alignment: .topLeading) {
            background
                .ignoresSafeArea()

            WatermarkLayer(name: record.name, schoolCode: record.schoolCode, scale: scale)

            VStack(spacing: 0) {
                HeaderView(scale: scale, onBack: onBack) {
                    isEditing = true
                }

                ScrollViewReader { scrollProxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 0) {
                            ForEach(Array(records.enumerated()), id: \.element.id) { _, leaveRecord in
                                VStack(spacing: 0) {
                                    TimestampView(text: leaveRecord.timestamp, scale: scale)

                                    LeaveCard(record: leaveRecord, scale: scale) {
                                        // 点“详情”打开这个记录的独立详情页
                                        detailRecord = leaveRecord
                                    }
                                        .padding(.horizontal, 20 * scale)
                                        .padding(.top, 14 * scale)
                                }
                                .id(leaveRecord.id)
                            }
                        }
                        .padding(.bottom, 18 * scale)
                    }
                    .onAppear {
                        DispatchQueue.main.async {
                            scrollProxy.scrollTo(record.id, anchor: .bottom)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                BottomBar(scale: scale) {
                    // 底部「请假记录」标签：打开全部请假记录页（最新在前）
                    detailRecord = record
                }
            }
            .frame(width: screenWidth, height: screenHeight, alignment: .top)
        }
        .font(pingFang(17 * scale, weight: .semibold))
        .sheet(isPresented: $isEditing) {
            EditLeaveView(record: $record)
        }
        .fullScreenCover(item: $detailRecord) { rec in
            LeaveRecordsDetailView(
                selectedRecord: rec,
                records: detailRecords,
                onBack: { detailRecord = nil }
            )
        }
    }
}

private struct LeaveRecordsDetailView: View {
    let selectedRecord: LeaveRecord
    let records: [LeaveRecord]
    let onBack: () -> Void

    private let background = Color(red: 0.952, green: 0.953, blue: 0.958)

    private var orderedRecords: [LeaveRecord] {
        if records.first?.id == selectedRecord.id {
            return records
        }

        return [selectedRecord] + records.filter { $0.id != selectedRecord.id }
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = proxy.size.width / 430

            VStack(spacing: 0) {
                DetailNavigationBar(scale: scale, onBack: onBack)

                HStack(spacing: 10 * scale) {
                    SearchBox(scale: scale)

                    GreenActionButton(title: "搜索", scale: scale)
                    GreenActionButton(title: "筛选", scale: scale)
                }
                .padding(.horizontal, 13 * scale)
                .padding(.vertical, 9 * scale)
                .background(Color(red: 0.923, green: 0.925, blue: 0.934))

                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 22 * scale) {
                        ForEach(orderedRecords) { record in
                            DetailRecordCard(record: record, scale: scale)
                        }
                    }
                    .padding(.horizontal, 23 * scale)
                    .padding(.top, 10 * scale)
                    .padding(.bottom, 28 * scale)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(background.ignoresSafeArea())
            .font(pingFang(17 * scale, weight: .semibold))
        }
    }
}

private struct DetailNavigationBar: View {
    let scale: CGFloat
    let onBack: () -> Void

    var body: some View {
        ZStack {
            Text("请假记录")
                .font(pingFang(18 * scale, weight: .bold))

            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 23 * scale, weight: .regular))
                        .frame(width: 40 * scale, height: 44 * scale, alignment: .leading)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("leaveDetailBackButton")

                Spacer()

                Text("•••")
                    .font(pingFang(18 * scale, weight: .bold))
                    .frame(width: 44 * scale, height: 44 * scale, alignment: .trailing)
            }
            .padding(.horizontal, 12 * scale)
        }
        .frame(height: 44 * scale)
        .foregroundStyle(.black)
        .background(Color.white)
    }
}

private struct SearchBox: View {
    let scale: CGFloat

    var body: some View {
        HStack(spacing: 5 * scale) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 17 * scale, weight: .regular))
                .foregroundStyle(Color(red: 0.69, green: 0.70, blue: 0.72))

            Text("学生姓名")
                .font(pingFang(17 * scale, weight: .semibold))
                .foregroundStyle(Color(red: 0.68, green: 0.69, blue: 0.71))

            Spacer()

            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 17 * scale))
                .foregroundStyle(Color(red: 0.72, green: 0.73, blue: 0.75))
        }
        .padding(.horizontal, 12 * scale)
        .frame(height: 37 * scale)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 4 * scale, style: .continuous))
    }
}

private struct GreenActionButton: View {
    let title: String
    let scale: CGFloat

    var body: some View {
        Text(title)
            .font(pingFang(17 * scale, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 69 * scale, height: 37 * scale)
            .background(Color(red: 0.03, green: 0.72, blue: 0.07))
            .clipShape(RoundedRectangle(cornerRadius: 4 * scale, style: .continuous))
    }
}

private struct DetailRecordCard: View {
    let record: LeaveRecord
    let scale: CGFloat
    private let labelWidth: CGFloat = 104
    private let valueWidth: CGFloat = 138

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("已批准")
                .font(pingFang(19 * scale, weight: .bold))
                .foregroundStyle(Color(red: 0.02, green: 0.72, blue: 0.08))
                .padding(.top, 18 * scale)
                .padding(.leading, 23 * scale)

            Rectangle()
                .fill(Color.black.opacity(0.10))
                .frame(height: 1 / UIScreen.main.scale)
                .padding(.horizontal, 23 * scale)
                .padding(.top, 12 * scale)

            VStack(spacing: 16 * scale) {
                HStack(alignment: .center, spacing: 0) {
                    DetailLabel("学生姓名", scale: scale)
                        .frame(width: labelWidth * scale, alignment: .leading)

                    Text(record.name)
                        .font(pingFang(18 * scale, weight: .semibold))
                        .frame(width: valueWidth * scale, alignment: .leading)

                    TagLabel(title: "事假", color: Color(red: 0.10, green: 0.72, blue: 0.16), scale: scale)

                    TagLabel(title: "离校", color: Color(red: 1.0, green: 0.12, blue: 0.14), scale: scale)
                        .padding(.leading, 6 * scale)
                }

                DetailRowLine(label: "开始时间", date: record.startDateDisplay, period: record.startPeriodDisplay, scale: scale)
                DetailRowLine(label: "结束时间", date: record.endDateDisplay, period: record.endPeriodDisplay, scale: scale)

                HStack(alignment: .top, spacing: 0) {
                    DetailLabel("事由", scale: scale)
                        .frame(width: labelWidth * scale, alignment: .leading)

                    Text(record.reason)
                        .font(pingFang(18 * scale, weight: .semibold))
                        .foregroundStyle(.black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.86)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, 23 * scale)
            .padding(.top, 14 * scale)

            Spacer(minLength: 0)
        }
        .frame(minHeight: 246 * scale)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10 * scale, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10 * scale, style: .continuous)
                .stroke(Color.black.opacity(0.16), lineWidth: 1 / UIScreen.main.scale)
        )
    }
}

private struct DetailLabel: View {
    let text: String
    let scale: CGFloat

    init(_ text: String, scale: CGFloat) {
        self.text = text
        self.scale = scale
    }

    var body: some View {
        Text(text)
            .font(pingFang(18 * scale, weight: .semibold))
            .foregroundStyle(Color(red: 0.37, green: 0.45, blue: 0.62))
    }
}

private struct DetailRowLine: View {
    let label: String
    let date: String
    let period: String
    let scale: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            DetailLabel(label, scale: scale)
                .frame(width: 104 * scale, alignment: .leading)

            Text(date)
                .font(pingFang(18 * scale, weight: .semibold))
                .foregroundStyle(.black)
                .frame(width: 138 * scale, alignment: .leading)

            Text(period)
                .font(pingFang(18 * scale, weight: .semibold))
                .foregroundStyle(.black)

            Spacer(minLength: 0)
        }
    }
}

private struct TagLabel: View {
    let title: String
    let color: Color
    let scale: CGFloat

    var body: some View {
        HStack(spacing: 4 * scale) {
            Text(title)
                .font(pingFang(15 * scale, weight: .semibold))
                .lineLimit(1)

            Circle()
                .stroke(color, lineWidth: 1.5 * scale)
                .frame(width: 7 * scale, height: 7 * scale)
        }
        .foregroundStyle(color)
        .frame(width: 45 * scale, height: 27 * scale)
        .overlay(
            RoundedRectangle(cornerRadius: 1 * scale, style: .continuous)
                .stroke(color, lineWidth: 1.5 * scale)
        )
    }
}

private struct LeaveRecord: Identifiable {
    var id = "latest"
    var name = "但柘汐"
    var schoolCode = "1873"
    var timestamp = "今天 12:15"
    var startTime = "2026-05-27 第 7 节"
    var endTime = "2026-05-27第14节"
    var reason = "去医院看病。"

    var startDateDisplay: String {
        displayDate(from: startTime)
    }

    var endDateDisplay: String {
        displayDate(from: endTime)
    }

    var startPeriodDisplay: String {
        displayPeriod(from: startTime)
    }

    var endPeriodDisplay: String {
        displayPeriod(from: endTime)
    }

    private func displayDate(from text: String) -> String {
        var datePart = text
        if let range = text.range(of: "第") {
            datePart = String(text[..<range.lowerBound])
        } else if let firstPart = text.split(separator: " ").first {
            datePart = String(firstPart)
        }

        datePart = datePart.replacingOccurrences(of: " ", with: "")
        let parts = datePart.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else {
            return datePart
        }

        return "\(parts[0])-\(parts[1])-\(parts[2])"
    }

    private func displayPeriod(from text: String) -> String {
        guard let range = text.range(of: "第") else {
            return ""
        }

        return text[range.lowerBound...]
            .replacingOccurrences(of: " ", with: "")
    }

    static func sampleRecords(named name: String) -> [LeaveRecord] {
        [
            LeaveRecord(id: "sample-8", name: name, timestamp: "05-09 09:24", startTime: "2026-05-09 第 2 节", endTime: "2026-05-09第3节", reason: "家长接回办理证件。"),
            LeaveRecord(id: "sample-7", name: name, timestamp: "05-12 21:16", startTime: "2026-05-12 第 11 节", endTime: "2026-05-12第12节", reason: "头疼，回家休息。"),
            LeaveRecord(id: "sample-6", name: name, timestamp: "05-15 12:03", startTime: "2026-05-15 第 5 节", endTime: "2026-05-15第7节", reason: "去医院做检查。"),
            LeaveRecord(id: "sample-5", name: name, timestamp: "05-18 18:27", startTime: "2026-05-18 第 11 节", endTime: "2026-05-18第12节", reason: "头晕，回家休息观察。"),
            LeaveRecord(id: "sample-4", name: name, timestamp: "05-20 07:51", startTime: "2026-05-20 第 1 节", endTime: "2026-05-20第2节", reason: "身体不适，到医院复诊。"),
            LeaveRecord(id: "sample-3", name: name, timestamp: "05-22 13:08", startTime: "2026-05-22 第 6 节", endTime: "2026-05-22第8节", reason: "牙疼，家长带去医院。"),
            LeaveRecord(id: "sample-2", name: name, timestamp: "周一 19:42", startTime: "2026-05-25 第 9 节", endTime: "2026-05-25第10节", reason: "家中有事，需要回家处理。"),
            LeaveRecord(id: "sample-1", name: name, timestamp: "昨天 08:36", startTime: "2026-05-26 第 3 节", endTime: "2026-05-26第4节", reason: "胃不舒服，去校医室检查。")
        ]
    }
}

private struct HeaderView: View {
    let scale: CGFloat
    let onBack: () -> Void
    let onEdit: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text("爱云校-学生请假管理")
                    .font(pingFang(19 * scale, weight: .bold))

                HStack(spacing: 0) {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 24 * scale, weight: .semibold))
                            .frame(width: 34 * scale, height: 54 * scale)
                            .padding(.leading, 8 * scale)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("leaveBackButton")

                    Text("2")
                        .font(pingFang(18 * scale, weight: .bold))
                        .frame(width: 28 * scale, height: 28 * scale)
                        .background(Circle().fill(Color(red: 0.85, green: 0.865, blue: 0.888)))
                        .padding(.leading, 1 * scale)

                    Spacer()

                    Button(action: onEdit) {
                        Text("•••")
                            .font(pingFang(21 * scale, weight: .bold))
                            .frame(width: 48 * scale, height: 54 * scale, alignment: .trailing)
                            .padding(.trailing, 20 * scale)
                            .offset(y: -2 * scale)
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(height: 53 * scale)

            Rectangle()
                .fill(Color.black.opacity(0.05))
                .frame(height: 1 / UIScreen.main.scale)
        }
        .foregroundStyle(.black)
        .background(Color(red: 0.925, green: 0.937, blue: 0.95).ignoresSafeArea(edges: .top))
    }
}

private struct TimestampView: View {
    let text: String
    let scale: CGFloat

    var body: some View {
        Text(text)
            .font(pingFang(18 * scale, weight: .semibold))
            .foregroundStyle(Color(red: 0.61, green: 0.635, blue: 0.665))
            .frame(maxWidth: .infinity)
            .padding(.top, 20 * scale)
            .padding(.bottom, 0)
    }
}

private struct LeaveCard: View {
    let record: LeaveRecord
    let scale: CGFloat
    let onDetail: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("\(record.name)同学请假申请已通过,点击详情")
                .font(pingFang(20 * scale, weight: .black))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 17 * scale)
                .padding(.top, 14 * scale)
            Text("可查看!")
                .font(pingFang(20 * scale, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 17 * scale)
                .padding(.bottom, 12 * scale)

            Text("""
            姓名： \(record.name)
            班级： 高二 24级高中11班
            请假时段： \(record.startTime)
            ~\(record.endTime)
            请假类型： 事假
            是否离校： 离校
            请假事由： \(record.reason)
            操作人： 焦超

            """)
            .font(pingFang(17 * scale, weight: .regular))
            .lineSpacing(1.0 * scale)
            .padding(.horizontal, 17 * scale)
            .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            Divider()
                .padding(.horizontal, 17 * scale)

            DetailRow(scale: scale, action: onDetail)
                .frame(height: 42 * scale)
        }
        .frame(minHeight: 300 * scale, alignment: .top)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 5 * scale, style: .continuous))
    }
}

private struct DetailRow: View {
    let scale: CGFloat
    var action: (() -> Void)?

    var body: some View {
        Button(action: { action?() }) {
            HStack {
                Text("详情")
                    .font(pingFang(17 * scale, weight: .semibold))
                    .foregroundStyle(Color(red: 0.62, green: 0.645, blue: 0.67))

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 22 * scale, weight: .medium))
                    .foregroundStyle(Color(red: 0.62, green: 0.645, blue: 0.67))
            }
        }
        .disabled(action == nil)
        .buttonStyle(.plain)
        .padding(.horizontal, 17 * scale)
    }
}

private struct BottomBar: View {
    let scale: CGFloat
    var onRecords: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.black.opacity(0.04))
                .frame(height: 1 / UIScreen.main.scale)

            HStack(spacing: 0) {
                CircleGridIcon(scale: scale)
                    .frame(width: 49 * scale, height: 40 * scale)

                Divider()
                    .frame(height: 20 * scale)

                TabLabel("请假申请", scale: scale)

                Divider()
                    .frame(height: 20 * scale)

                TabLabel("请假审批", scale: scale)

                Divider()
                    .frame(height: 20 * scale)

                Button(action: onRecords) {
                    TabLabel("请假记录", scale: scale)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .frame(height: 69 * scale)
            .background(Color.white.opacity(0.72))
        }
        .background(Color.white.opacity(0.72).ignoresSafeArea(edges: .bottom))
    }
}

private struct TabLabel: View {
    let title: String
    let scale: CGFloat

    init(_ title: String, scale: CGFloat) {
        self.title = title
        self.scale = scale
    }

    var body: some View {
        Text(title)
            .font(pingFang(18 * scale, weight: .semibold))
            .foregroundStyle(Color(red: 0.135, green: 0.155, blue: 0.18))
            .frame(maxWidth: .infinity)
    }
}

private struct CircleGridIcon: View {
    let scale: CGFloat

    var body: some View {
        Image(systemName: "circle.grid.3x3.circle")
            .font(.system(size: 29 * scale, weight: .regular))
            .foregroundStyle(Color(red: 0.19, green: 0.21, blue: 0.23))
    }
}

// MARK: - 消息列表里的紫色时钟头像（供 MessagesView 使用）

struct LeaveClockAvatar: View {
    var scale: CGFloat = 1

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.81, green: 0.20, blue: 0.96),
                    Color(red: 0.66, green: 0.18, blue: 0.93)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Circle()
                .fill(Color.white)
                .frame(width: 33 * scale, height: 33 * scale)

            Path { path in
                path.move(to: CGPoint(x: 26 * scale, y: 17 * scale))
                path.addLine(to: CGPoint(x: 26 * scale, y: 28 * scale))
                path.addLine(to: CGPoint(x: 17 * scale, y: 35 * scale))
            }
            .stroke(Color(red: 0.72, green: 0.20, blue: 0.93), style: StrokeStyle(lineWidth: 3 * scale, lineCap: .round, lineJoin: .round))
        }
        .clipShape(RoundedRectangle(cornerRadius: 9 * scale, style: .continuous))
    }
}

private struct WatermarkLayer: View {
    let name: String
    let schoolCode: String
    let scale: CGFloat

    private var todayChinese: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    var body: some View {
        ZStack {
            ForEach(0..<5) { row in
                HStack(spacing: 72 * scale) {
                    ForEach(0..<4) { col in
                        Text("\(name)@北京市十一学校\(schoolCode)\n\(todayChinese)")
                            .font(pingFang(16 * scale, weight: .semibold))
                            .foregroundStyle(Color(red: 0.72, green: 0.75, blue: 0.78).opacity(0.32))
                            .fixedSize(horizontal: true, vertical: true)
                            .rotationEffect(.degrees(-24))
                            .offset(x: CGFloat(col % 2) * 18 * scale)
                    }
                }
                .offset(y: CGFloat(row) * 170 * scale + 90 * scale)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .clipped()
    }
}

private struct EditLeaveView: View {
    @Binding var record: LeaveRecord
    @Environment(\.dismiss) private var dismiss
    @State private var draft: LeaveRecord

    init(record: Binding<LeaveRecord>) {
        _record = record
        _draft = State(initialValue: record.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("学生信息") {
                    TextField("姓名", text: $draft.name)
                    TextField("学校编号", text: $draft.schoolCode)
                }

                Section("显示时间") {
                    TextField("灰色时间", text: $draft.timestamp)
                }

                Section("请假时间") {
                    TextField("开始时间", text: $draft.startTime)
                    TextField("结束时间", text: $draft.endTime)
                }

                Section("请假原因") {
                    TextField("原因", text: $draft.reason, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("修改请假信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        record = draft
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    LeaveManagementView()
}
