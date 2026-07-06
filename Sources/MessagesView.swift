import SwiftUI

struct MessagesView: View {
    @Binding var drawerOpen: Bool
    let topInset: CGFloat
    let bottomInset: CGFloat

    @EnvironmentObject private var profile: UserProfile
    @State private var showingLeave = false

    private let headerColor = Color(red: 0.85, green: 0.89, blue: 0.97)

    var body: some View {
        VStack(spacing: 0) {
            header
            filterBar
            Divider().opacity(0.6)
            chatList
            tabBar
        }
        .background(Color.white)
    }

    // MARK: 顶部：双横杠 / 消息 / 加号 + 搜索框

    private var header: some View {
        VStack(spacing: 6) {
            HStack {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        drawerOpen = true
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        Capsule().frame(width: 22, height: 3.5)
                        Capsule().frame(width: 14, height: 3.5)
                    }
                    .foregroundStyle(.black)
                    .overlay(alignment: .topTrailing) {
                        RedBadge(count: 5)
                            .offset(x: 14, y: -10)
                    }
                    // 扩大可点击区域到 44x44，否则只有两条线本身能响应点击
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("openDrawerButton")
                .padding(.leading, 20)

                Spacer()

                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(.black)
                    .padding(.trailing, 20)
            }
            .overlay {
                Text("消息")
                    .font(.system(size: 20, weight: .semibold))
            }
            .frame(height: 44)

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.gray)
                Text("搜索")
                    .foregroundStyle(.gray)
                    .font(.system(size: 17))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .padding(.top, topInset)
        .background(headerColor)
    }

    // MARK: 筛选栏：全部 / 日程 / 待办 / 会议

    private var filterBar: some View {
        HStack(spacing: 0) {
            filterItem(icon: "bubble.left", title: "全部", chevron: true)
            sep
            filterItem(icon: "calendar", title: "日程")
            sep
            filterItem(icon: "checkmark.circle", title: "待办")
            sep
            filterItem(icon: "video", title: "会议")
        }
        .padding(.vertical, 14)
        .background(Color.white)
    }

    private var sep: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .frame(width: 1, height: 18)
    }

    private func filterItem(icon: String, title: String, chevron: Bool = false) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 17))
            Text(title)
                .font(.system(size: 17))
            if chevron {
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.gray)
            }
        }
        .foregroundStyle(.black.opacity(0.85))
        .frame(maxWidth: .infinity)
    }

    // MARK: 会话列表

    private var chatList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                leaveRow
                Divider()
                    .padding(.leading, 88)
                    .opacity(0.5)

                ForEach(Chat.samples) { chat in
                    ChatRow(chat: chat)
                    Divider()
                        .padding(.leading, 88)
                        .opacity(0.5)
                }
            }
        }
        .background(Color.white)
        .fullScreenCover(isPresented: $showingLeave) {
            LeaveManagementView()
        }
    }

    // MARK: 爱云校-学生请假管理 入口

    private var leaveRow: some View {
        Button {
            showingLeave = true
        } label: {
            HStack(spacing: 14) {
                LeaveClockAvatar()
                    .frame(width: 54, height: 54)

                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("爱云校-学生请假管理")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(.black)
                            .lineLimit(1)
                        Spacer()
                        Text("19:28")
                            .font(.system(size: 13))
                            .foregroundStyle(.gray)
                    }
                    Text("\(profile.name)同学请假申请已通过,点击详情可…")
                        .font(.system(size: 15))
                        .foregroundStyle(.gray)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: 底部 Tab 栏

    private var tabBar: some View {
        HStack {
            tabItem(icon: "message.fill", title: "消息", active: true, badge: 2)
            tabItem(icon: "envelope", title: "邮件")
            tabItem(icon: "doc.text", title: "文档")
            tabItem(icon: "square.grid.2x2", title: "工作台")
            tabItem(icon: "person.2", title: "通讯录")
        }
        .padding(.top, 8)
        .padding(.bottom, max(bottomInset, 8))
        .background(Color(red: 0.97, green: 0.97, blue: 0.98))
        .overlay(alignment: .top) { Divider().opacity(0.6) }
    }

    private func tabItem(icon: String, title: String, active: Bool = false, badge: Int = 0) -> some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .overlay(alignment: .topTrailing) {
                    if badge > 0 {
                        RedBadge(count: badge)
                            .offset(x: 12, y: -8)
                    }
                }
            Text(title)
                .font(.system(size: 11))
        }
        .foregroundStyle(active ? Color.blue : Color.black.opacity(0.75))
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 会话行

struct ChatRow: View {
    let chat: Chat

    var body: some View {
        HStack(spacing: 14) {
            GridAvatarView(tiles: chat.tiles)
                .frame(width: 54, height: 54)
                .overlay(alignment: .topTrailing) {
                    if chat.unread > 0 {
                        RedBadge(count: chat.unread)
                            .offset(x: 8, y: -8)
                    }
                }

            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline) {
                    Text(chat.name)
                        .font(.system(size: 19, weight: .semibold))
                        .lineLimit(1)
                    Spacer()
                    Text(chat.time)
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)
                }
                Text(chat.preview)
                    .font(.system(size: 15))
                    .foregroundStyle(.gray)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }
}

// MARK: - 九宫格群头像（真实头像图片 + 纯色补位）

struct GridAvatarView: View {
    let tiles: [AvatarTile]

    var body: some View {
        let cols = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)
        LazyVGrid(columns: cols, spacing: 2) {
            ForEach(0..<9, id: \.self) { i in
                tileView(tiles[i % tiles.count])
                    .aspectRatio(1, contentMode: .fit)
                    .clipped()
            }
        }
        .padding(3)
        .background(Color(white: 0.92))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    @ViewBuilder
    private func tileView(_ tile: AvatarTile) -> some View {
        switch tile {
        case .image(let name):
            Color.clear
                .overlay {
                    Image(name)
                        .resizable()
                        .scaledToFill()
                }
        case .color(let color):
            Rectangle()
                .fill(color.gradient)
        }
    }
}

// MARK: - 红色角标

struct RedBadge: View {
    let count: Int

    var body: some View {
        Text("\(count)")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 5)
            .frame(minWidth: 18, minHeight: 18)
            .background(Color.red, in: Capsule())
    }
}
