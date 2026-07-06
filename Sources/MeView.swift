import SwiftUI

// MARK: - 「我」页面（从抽屉名片进入）

struct MeView: View {
    @EnvironmentObject private var profile: UserProfile
    @Environment(\.dismiss) private var dismiss

    private let pageBackground = Color(red: 0.92, green: 0.94, blue: 0.96)

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(spacing: 18) {
                    profileCard
                    featureGrid
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }
        }
        .background(pageBackground)
    }

    // MARK: 顶部：下箭头 + 居中「我」

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("meCloseButton")
            .padding(.leading, 8)

            Spacer()
        }
        .overlay {
            Text("我")
                .font(.system(size: 20, weight: .semibold))
        }
        .frame(height: 44)
    }

    // MARK: 个人信息卡

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                HStack(spacing: 4) {
                    Text("北京市十一学校")
                        .font(.system(size: 19))
                        .foregroundStyle(.black.opacity(0.8))
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.green)
                }

                Spacer()

                // 头像占位：之后换成图片（Image("...")）即可
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(white: 0.9))
                    .frame(width: 88, height: 88)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.system(size: 26))
                            .foregroundStyle(.gray.opacity(0.6))
                    }
            }
            .padding(.top, 24)

            Text(profile.name)
                .font(.system(size: 27, weight: .semibold))
                .padding(.top, 8)

            Divider()
                .padding(.top, 22)

            HStack(spacing: 14) {
                Image(systemName: "face.smiling.inverse")
                    .font(.system(size: 24))
                    .foregroundStyle(.gray.opacity(0.55))
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "plus")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.gray.opacity(0.55))
                            .offset(x: 5, y: -4)
                    }
                Text("填写工作签名")
                    .font(.system(size: 19))
                    .foregroundStyle(.gray.opacity(0.7))
            }
            .padding(.vertical, 20)
        }
        .padding(.horizontal, 22)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: 功能卡片：收藏 / 红包 / 通勤

    private var featureGrid: some View {
        let cols = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
        return LazyVGrid(columns: cols, spacing: 14) {
            featureCard(title: "收藏") {
                Image(systemName: "cube.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.orange.gradient)
            }
            featureCard(title: "红包") {
                RedPacketIcon()
                    .frame(width: 32, height: 34)
            }
            featureCard(title: "通勤") {
                CommuteIcon()
                    .frame(width: 32, height: 36)
            }
        }
    }

    private func featureCard(title: String, @ViewBuilder icon: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            icon()
                .frame(height: 38, alignment: .bottomLeading)
            Text(title)
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(.black.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 22)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - 红包图标（红色圆角方块 + 顶部弧线）

private struct RedPacketIcon: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(Color(red: 0.98, green: 0.33, blue: 0.25).gradient)
            .overlay(alignment: .top) {
                Ellipse()
                    .stroke(Color.white, lineWidth: 2.5)
                    .frame(width: 40, height: 26)
                    .offset(y: -14)
            }
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

// MARK: - 通勤图标（橙色地图钉 + 白色时钟）

private struct CommuteIcon: View {
    var body: some View {
        Image(systemName: "drop.fill")
            .resizable()
            .scaledToFit()
            .rotationEffect(.degrees(180))
            .foregroundStyle(.orange.gradient)
            .overlay(alignment: .top) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(.white)
                    .padding(.top, 5)
            }
    }
}

#Preview {
    MeView().environmentObject(UserProfile())
}
