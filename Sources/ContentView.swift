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
        // 在 body 顶层直接读取状态：GeometryReader 的闭包是延迟执行的，
        // 只在闭包里读 drawerOpen 不会让 SwiftUI 登记依赖，状态变了视图不刷新
        let isOpen = drawerOpen

        GeometryReader { geo in
            let drawerWidth = geo.size.width * 0.82
            let topInset = UIApplication.safeInsets.top
            let bottomInset = UIApplication.safeInsets.bottom

            ZStack(alignment: .leading) {
                SideDrawerView(isOpen: $drawerOpen,
                               topInset: topInset,
                               bottomInset: bottomInset)
                    .frame(width: drawerWidth, height: geo.size.height)

                MessagesView(drawerOpen: $drawerOpen,
                             topInset: topInset,
                             bottomInset: bottomInset)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipShape(RoundedRectangle(cornerRadius: isOpen ? 36 : 0,
                                                style: .continuous))
                    .offset(x: isOpen ? drawerWidth : 0)
                    .allowsHitTesting(!isOpen)
                    .overlay(alignment: .leading) {
                        if isOpen {
                            // 展开时点主页面任意处收回抽屉
                            Color.white.opacity(0.001)
                                .frame(width: geo.size.width)
                                .offset(x: drawerWidth)
                                .onTapGesture { toggle(false) }
                        }
                    }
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

#Preview {
    ContentView().environmentObject(UserProfile())
}
