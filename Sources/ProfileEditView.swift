import SwiftUI
import PhotosUI

struct ProfileEditView: View {
    @EnvironmentObject private var profile: UserProfile
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var pickedItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            Form {
                Section("头像") {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $pickedItem, matching: .images) {
                            AvatarView(size: 96)
                                .overlay(alignment: .bottomTrailing) {
                                    Image(systemName: "camera.circle.fill")
                                        .font(.system(size: 26))
                                        .foregroundStyle(.blue, .white)
                                        .offset(x: 6, y: 6)
                                }
                        }
                        Spacer()
                    }
                    .padding(.vertical, 8)

                    if profile.avatarData != nil {
                        Button("恢复默认头像", role: .destructive) {
                            profile.avatarData = nil
                        }
                    }
                }

                Section("名字") {
                    TextField("请输入名字", text: $name)
                }
            }
            .navigationTitle("编辑资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let trimmed = name.trimmingCharacters(in: .whitespaces)
                        if !trimmed.isEmpty {
                            profile.name = trimmed
                        }
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear { name = profile.name }
            .onChange(of: pickedItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        profile.avatarData = data
                    }
                }
            }
        }
    }
}

#Preview {
    ProfileEditView().environmentObject(UserProfile())
}
