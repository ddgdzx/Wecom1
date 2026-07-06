import SwiftUI

// MARK: - 「个人信息」页面（从「我」页名片进入）

struct PersonalInfoView: View {
    @EnvironmentObject private var profile: UserProfile
    @Environment(\.dismiss) private var dismiss

    private let pageBackground = Color(red: 0.92, green: 0.94, blue: 0.96)
    private let valueGray = Color.gray.opacity(0.65)

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(spacing: 10) {
                    // 第一组：头像 / 姓名 / 别名 / 性别
                    section {
                        avatarRow
                        divider
                        infoRow(title: "姓名") {
                            Text(profile.name)
                        }
                        divider
                        infoRow(title: "别名") {
                            Text("无").foregroundStyle(valueGray)
                        }
                        divider
                        infoRow(title: "性别") {
                            Text(profile.gender)
                        }
                    }

                    // 第二组：对外信息显示
                    section {
                        infoRow(title: "对外信息显示", titleIcon: wecomLogo) {
                            (Text(profile.name).foregroundStyle(valueGray)
                             + Text("@北京市十一学校").foregroundStyle(.orange))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                    }

                    // 第三组：工作签名 / 所属企业 / 发票抬头
                    section {
                        infoRow(title: "工作签名") { EmptyView() }
                        divider
                        infoRow(title: "所属企业") {
                            HStack(spacing: 5) {
                                Image(systemName: "checkmark.shield.fill")
                                    .font(.system(size: 16))
                                    .foregroundStyle(.green)
                                Text("北京市十一学校")
                            }
                        }
                        divider
                        infoRow(title: "发票抬头") {
                            Text("无").foregroundStyle(valueGray)
                        }
                    }

                    // 第四组：联系方式
                    section {
                        infoRow(title: "手机") { Text(profile.phone) }
                        divider
                        infoRow(title: "座机") {
                            Text("无").foregroundStyle(valueGray)
                        }
                        divider
                        infoRow(title: "邮箱") {
                            // verbatim 避免系统把邮箱识别成蓝色链接
                            Text(verbatim: profile.email)
                                .foregroundStyle(.black.opacity(0.85))
                        }
                        divider
                        infoRow(title: "地址") {
                            Text("北京市海淀区玉泉路66号北京十一学校")
                                .multilineTextAlignment(.trailing)
                        }
                        divider
                        infoRow(title: "行业标签") {
                            Text("无").foregroundStyle(valueGray)
                        }
                    }

                    // 第五组：班级
                    section {
                        classRow
                    }
                }
                .padding(.top, 10)
            }
        }
        .background(pageBackground)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: 顶部：返回箭头 + 居中「个人信息」

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("personalInfoBackButton")
            .padding(.leading, 8)

            Spacer()
        }
        .overlay {
            Text("个人信息")
                .font(.system(size: 20, weight: .semibold))
        }
        .frame(height: 44)
        .background(pageBackground)
    }

    // MARK: 行与分组

    private func section(@ViewBuilder content: () -> some View) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(Color.white)
    }

    private var divider: some View {
        Divider()
            .opacity(0.6)
            .padding(.leading, 18)
    }

    /// 通用信息行：左标题，右内容 + 灰色箭头
    private func infoRow(title: String,
                         titleIcon: (some View)? = EmptyView(),
                         @ViewBuilder value: () -> some View) -> some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 19))
                    .foregroundStyle(.black.opacity(0.9))
                if let titleIcon {
                    titleIcon
                }
            }

            Spacer(minLength: 20)

            value()
                .font(.system(size: 19))
                .foregroundStyle(.black.opacity(0.85))

            Image(systemName: "chevron.right")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.gray.opacity(0.45))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 19)
        .contentShape(Rectangle())
    }

    /// 头像行：右侧图片占位（之后换成真实图片）
    private var avatarRow: some View {
        HStack {
            Text("头像")
                .font(.system(size: 19))
                .foregroundStyle(.black.opacity(0.9))

            Spacer()

            // 与「设置」里的头像共用（未设置时显示渐变+首字占位）
            AvatarView(size: 64)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
    }

    /// 班级行：标题 + 灰色副标题
    private var classRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(profile.className)
                    .font(.system(size: 20))
                    .foregroundStyle(.black.opacity(0.9))
                Text(profile.classInfo)
                    .font(.system(size: 14))
                    .foregroundStyle(valueGray)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.gray.opacity(0.45))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .contentShape(Rectangle())
    }

    /// 企业微信小徽标（橙色圆 + 白色 W）
    private var wecomLogo: some View {
        Circle()
            .fill(Color.orange.gradient)
            .frame(width: 19, height: 19)
            .overlay {
                Text("W")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(.white)
            }
    }
}

#Preview {
    NavigationStack {
        PersonalInfoView().environmentObject(UserProfile())
    }
}
