import SwiftUI

// MARK: - 用户资料（可编辑，持久化到 UserDefaults）

final class UserProfile: ObservableObject {
    @Published var name: String {
        didSet { UserDefaults.standard.set(name, forKey: "profile.name") }
    }
    @Published var avatarData: Data? {
        didSet { UserDefaults.standard.set(avatarData, forKey: "profile.avatar") }
    }

    var avatarImage: UIImage? {
        avatarData.flatMap(UIImage.init(data:))
    }

    init() {
        name = UserDefaults.standard.string(forKey: "profile.name") ?? "但柘汐"
        avatarData = UserDefaults.standard.data(forKey: "profile.avatar")
    }
}

// MARK: - 会话数据

struct Chat: Identifiable {
    let id = UUID()
    let name: String
    let preview: String
    let time: String
    let unread: Int
    let palette: [Color]
}

extension Chat {
    static let samples: [Chat] = [
        Chat(name: "物理 II-3",
             preview: "唐若瑶: [图片]",
             time: "2分钟前", unread: 0,
             palette: [.pink, .teal, .purple, .indigo, .mint, .orange, .brown, .cyan, .gray]),
        Chat(name: "地理 II-4",
             preview: "沈琦: [高二下学期期末段考 讲评试卷 20…",
             time: "10:26", unread: 0,
             palette: [.blue, .gray, .pink, .brown, .cyan, .yellow, .indigo, .teal, .orange]),
        Chat(name: "高中英语 I_4",
             preview: "范明婕: 以上为期末听口查分链接",
             time: "昨天", unread: 2,
             palette: [.orange, .black, .green, .teal, .pink, .gray, .blue, .purple, .mint]),
        Chat(name: "化学 II-2",
             preview: "郭东华: 年级平均分 74.2，化二平均分 6…",
             time: "星期五", unread: 0,
             palette: [.gray, .blue, .mint, .pink, .cyan, .indigo, .teal, .orange, .brown]),
        Chat(name: "高二数学 I-2教学班",
             preview: "郑媛媛: 娃们可以领答题卡 @所有人",
             time: "星期五", unread: 0,
             palette: [.purple, .gray, .white, .cyan, .black, .blue, .pink, .teal, .indigo]),
        Chat(name: "高二语文 II-2班",
             preview: "贾骄阳: [高二期末答案解析.docx]",
             time: "星期五", unread: 0,
             palette: [.blue, .green, .teal, .indigo, .pink, .cyan, .mint, .gray, .brown]),
        Chat(name: "2024级地理选考群 202408…",
             preview: "何永德: 日照时数（实照时数）一、标准…",
             time: "10:45", unread: 0,
             palette: [.mint, .green, .orange, .teal, .pink, .blue, .brown, .cyan, .yellow]),
    ]
}

// MARK: - 企业

struct Corp: Identifiable {
    let id = UUID()
    let name: String
    let unread: Int
    let selected: Bool
}

extension Corp {
    static let samples: [Corp] = [
        Corp(name: "北京市十一学校", unread: 0, selected: true),
        Corp(name: "Siri", unread: 17, selected: false),
        Corp(name: "BNDSTV", unread: 2, selected: false),
    ]
}
