import SwiftUI

// MARK: - 用户资料（可编辑，持久化到 UserDefaults）

final class UserProfile: ObservableObject {
    @Published var name: String {
        didSet { UserDefaults.standard.set(name, forKey: "profile.name") }
    }
    @Published var avatarData: Data? {
        didSet { UserDefaults.standard.set(avatarData, forKey: "profile.avatar") }
    }
    @Published var gender: String {
        didSet { UserDefaults.standard.set(gender, forKey: "profile.gender") }
    }
    @Published var phone: String {
        didSet { UserDefaults.standard.set(phone, forKey: "profile.phone") }
    }
    @Published var email: String {
        didSet { UserDefaults.standard.set(email, forKey: "profile.email") }
    }
    @Published var className: String {
        didSet { UserDefaults.standard.set(className, forKey: "profile.className") }
    }
    @Published var classInfo: String {
        didSet { UserDefaults.standard.set(classInfo, forKey: "profile.classInfo") }
    }

    var avatarImage: UIImage? {
        avatarData.flatMap(UIImage.init(data:))
    }

    init() {
        let d = UserDefaults.standard
        name = d.string(forKey: "profile.name") ?? "但柘汐"
        avatarData = d.data(forKey: "profile.avatar")
        gender = d.string(forKey: "profile.gender") ?? "男"
        phone = d.string(forKey: "profile.phone") ?? "15201413755"
        email = d.string(forKey: "profile.email") ?? "lijiarui929@163.com"
        className = d.string(forKey: "profile.className") ?? "23级北初中3班"
        classInfo = d.string(forKey: "profile.classInfo") ?? "教学组织-学生/北校区初三"
    }
}

// MARK: - 会话数据

// 九宫格里的一格：头像图片或纯色补位
enum AvatarTile {
    case image(String)
    case color(Color)
}

struct Chat: Identifiable {
    let id = UUID()
    let name: String
    let preview: String
    let time: String
    let unread: Int
    let tiles: [AvatarTile]
}

extension Chat {
    /// 图片在前、纯色补足 9 格（26 张头像不重复地分给各群）
    private static func tiles(images: [Int], colors: [Color]) -> [AvatarTile] {
        let imageTiles = images.map { AvatarTile.image("avatar\($0)") }
        let colorTiles = colors.prefix(9 - imageTiles.count).map { AvatarTile.color($0) }
        return imageTiles + colorTiles
    }

    static let samples: [Chat] = [
        Chat(name: "物理 II-3",
             preview: "唐若瑶: [图片]",
             time: "2分钟前", unread: 0,
             tiles: tiles(images: [1, 2, 3, 4],
                          colors: [.pink, .teal, .purple, .indigo, .mint])),
        Chat(name: "地理 II-4",
             preview: "沈琦: [高二下学期期末段考 讲评试卷 20…",
             time: "10:26", unread: 0,
             tiles: tiles(images: [5, 6, 7, 8],
                          colors: [.blue, .gray, .pink, .brown, .cyan])),
        Chat(name: "高中英语 I_4",
             preview: "范明婕: 以上为期末听口查分链接",
             time: "昨天", unread: 2,
             tiles: tiles(images: [9, 10, 11, 12],
                          colors: [.orange, .black, .green, .teal, .pink])),
        Chat(name: "化学 II-2",
             preview: "郭东华: 年级平均分 74.2，化二平均分 6…",
             time: "星期五", unread: 0,
             tiles: tiles(images: [13, 14, 15, 16],
                          colors: [.gray, .blue, .mint, .pink, .cyan])),
        Chat(name: "高二数学 I-2教学班",
             preview: "郑媛媛: 娃们可以领答题卡 @所有人",
             time: "星期五", unread: 0,
             tiles: tiles(images: [17, 18, 19, 20],
                          colors: [.purple, .gray, .white, .cyan, .black])),
        Chat(name: "高二语文 II-2班",
             preview: "贾骄阳: [高二期末答案解析.docx]",
             time: "星期五", unread: 0,
             tiles: tiles(images: [21, 22, 23],
                          colors: [.blue, .green, .teal, .indigo, .pink, .cyan])),
        Chat(name: "2024级地理选考群 202408…",
             preview: "何永德: 日照时数（实照时数）一、标准…",
             time: "10:45", unread: 0,
             tiles: tiles(images: [24, 25, 26],
                          colors: [.mint, .green, .orange, .teal, .pink, .blue])),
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
