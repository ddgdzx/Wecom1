import SwiftUI

struct SideDrawerView: View {
    @Binding var isOpen: Bool
    let topInset: CGFloat
    let bottomInset: CGFloat

    @EnvironmentObject private var profile: UserProfile
    @State private var showingEditor = false
    @State private var showingMe = false

    private let line = Color.white.opacity(0.15)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            profileHeader
                .padding(.top, topInset + 24)
                .padding(.horizontal, 22)
                .padding(.bottom, 24)

            Rectangle().fill(line).frame(height: 0.5).padding(.leading, 22)

            row(icon: "qrcode", title: "我的名片")
                .padding(.horizontal, 22)
                .padding(.vertical, 18)

            Rectangle().fill(line).frame(height: 0.5).padding(.leading, 22)

            corpList
                .padding(.top, 10)

            Spacer()

            row(icon: "v.circle", title: "高级功能")
                .padding(.horizontal, 22)
                .padding(.vertical, 16)

            Rectangle().fill(line).frame(height: 0.5).padding(.leading, 22)

            row(icon: "building.2", title: "创建/加入企业")
                .padding(.horizontal, 22)
                .padding(.top, 16)
                .padding(.bottom, 10)

            Button {
                showingEditor = true
            } label: {
                row(icon: "gearshape", title: "设置")
                    .padding(.horizontal, 22)
                    .padding(.top, 10)
                    .padding(.bottom, bottomInset + 16)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Color(red: 0.09, green: 0.17, blue: 0.36),
                                    Color(red: 0.05, green: 0.12, blue: 0.30)],
                           startPoint: .top, endPoint: .bottom)
        )
        .sheet(isPresented: $showingEditor) {
            ProfileEditView()
        }
        .fullScreenCover(isPresented: $showingMe) {
            MeView()
        }
    }

    // MARK: 顶部个人资料（点击进入「我」页面；编辑入口在底部「设置」）

    private var profileHeader: some View {
        Button {
            showingMe = true
        } label: {
            HStack(spacing: 16) {
                AvatarView(size: 64)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 4) {
                        Text(profile.name)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    HStack(spacing: 4) {
                        Text("北京市十一学校")
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.75))
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(.green)
                    }
                }
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: 企业列表

    private var corpList: some View {
        VStack(spacing: 0) {
            ForEach(Corp.samples) { corp in
                HStack(spacing: 14) {
                    Image(systemName: "building.columns.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(corp.selected ? Color.blue : Color.white.opacity(0.55))
                        .frame(width: 42, height: 42)
                        .background(
                            corp.selected ? Color.white : Color.white.opacity(0.12),
                            in: RoundedRectangle(cornerRadius: 10)
                        )

                    Text(corp.name)
                        .font(.system(size: 19, weight: corp.selected ? .semibold : .regular))
                        .foregroundStyle(.white)

                    Spacer()

                    if corp.selected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                    } else if corp.unread > 0 {
                        RedBadge(count: corp.unread)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .background(corp.selected ? Color.white.opacity(0.10) : .clear)
            }
        }
    }

    // MARK: 通用行

    private func row(icon: String, title: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 19))
                .foregroundStyle(.white.opacity(0.85))
                .frame(width: 26)
            Text(title)
                .font(.system(size: 18))
                .foregroundStyle(.white)
            Spacer()
        }
        .contentShape(Rectangle())
    }
}

// MARK: - 头像（自定义图片或默认渐变+首字）

struct AvatarView: View {
    @EnvironmentObject private var profile: UserProfile
    let size: CGFloat

    var body: some View {
        Group {
            if let image = profile.avatarImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(colors: [.cyan, .blue],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .overlay {
                        Text(String(profile.name.prefix(1)))
                            .font(.system(size: size * 0.42, weight: .semibold))
                            .foregroundStyle(.white)
                    }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.16))
    }
}
