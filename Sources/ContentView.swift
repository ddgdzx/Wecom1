import SwiftUI

extension UIApplication {
    static var safeInsets: UIEdgeInsets {
        shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .safeAreaInsets ?? .zero
    }
}

struct ContentView: View {
    // 支持启动参数 -openDrawer，方便自动化测试时直接展开抽屉
    @State private var drawerOpen = ProcessInfo.processInfo.arguments.contains("-openDrawer")

    var body: some View {
        // 注意：GeometryReader 的内容闭包只在几何尺寸变化时重新执行，
        // 状态变化不会让它重跑。所以所有依赖 drawerOpen 的布局修饰符
        // 都必须放在子视图（MainPanel）的 body 里读取，不能写在闭包里
        let isOpen = drawerOpen

        return GeometryReader { geo in
            let drawerWidth = geo.size.width * 0.82
            let topInset = UIApplication.safeInsets.top
            let bottomInset = UIApplication.safeInsets.bottom

            ZStack(alignment: .leading) {
                SideDrawerView(isOpen: $drawerOpen,
                               topInset: topInset,
                               bottomInset: bottomInset)
                    .frame(width: drawerWidth, height: geo.size.height)

                MainPanel(drawerOpen: $drawerOpen,
                          drawerWidth: drawerWidth,
                          size: geo.size,
                          topInset: topInset,
                          bottomInset: bottomInset)
            }
            .background(Color(red: 0.06, green: 0.14, blue: 0.33))
            .gesture(
                DragGesture(minimumDistance: 30)
                    .onEnded { value in
                        if value.translation.width > 60 { toggle(true) }
                        if value.translation.width < -60 { toggle(false) }
                    }
            )
        }
        .ignoresSafeArea()
    }

    private func toggle(_ open: Bool) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            drawerOpen = open
        }
    }
}

// 主页面面板：所有依赖 drawerOpen 的修饰符都在这个子视图的 body 里读取，
// 确保状态变化时子视图自身被重新求值（GeometryReader 的内容闭包不会因状态变化重跑）
private struct MainPanel: View {
    @Binding var drawerOpen: Bool
    let drawerWidth: CGFloat
    let size: CGSize
    let topInset: CGFloat
    let bottomInset: CGFloat

    var body: some View {
        let isOpen = drawerOpen

        return MessagesView(drawerOpen: $drawerOpen,
                            topInset: topInset,
                            bottomInset: bottomInset)
            .frame(width: size.width, height: size.height)
            .clipShape(RoundedRectangle(cornerRadius: isOpen ? 36 : 0,
                                        style: .continuous))
            .offset(x: isOpen ? drawerWidth : 0)
            .allowsHitTesting(!isOpen)
            .overlay(alignment: .leading) {
                if isOpen {
                    // 展开时点主页面任意处收回抽屉
                    Color.white.opacity(0.001)
                        .frame(width: size.width)
                        .offset(x: drawerWidth)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                drawerOpen = false
                            }
                        }
                }
            }
    }
}

#Preview {
    ContentView().environmentObject(UserProfile())
}
