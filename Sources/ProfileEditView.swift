import SwiftUI
import PhotosUI

struct ProfileEditView: View {
    @EnvironmentObject private var profile: UserProfile
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var gender: String = "男"
    @State private var phone: String = ""
    @State private var email: String = ""
    @State private var className: String = ""
    @State private var classInfo: String = ""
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

                Section("性别") {
                    Picker("性别", selection: $gender) {
                        Text("男").tag("男")
                        Text("女").tag("女")
                    }
                    .pickerStyle(.segmented)
                }

                Section("联系方式") {
                    TextField("手机", text: $phone)
                        .keyboardType(.numberPad)
                    TextField("邮箱", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("标签") {
                    TextField("班级", text: $className)
                    TextField("描述", text: $classInfo)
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
                        profile.gender = gender
                        profile.phone = phone.trimmingCharacters(in: .whitespaces)
                        profile.email = email.trimmingCharacters(in: .whitespaces)
                        profile.className = className.trimmingCharacters(in: .whitespaces)
                        profile.classInfo = classInfo.trimmingCharacters(in: .whitespaces)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                name = profile.name
                gender = profile.gender
                phone = profile.phone
                email = profile.email
                className = profile.className
                classInfo = profile.classInfo
            }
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
