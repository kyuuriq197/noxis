import SwiftUI
import UniformTypeIdentifiers

struct PasscodeView: View {
    @EnvironmentObject private var store: NoxisStore
    @State private var importing = false
    private var passcodeFiles: [ImportedItem] { store.items.filter { $0.kind == "PASSTHM" || $0.kind == "ZIP" } }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button { importing = true } label: {
                        Label("Импортировать .passthm / .zip", systemImage: "square.and.arrow.down")
                    }
                    Text("Файлы сохраняются в Documents/Imports внутри Noxis. Их содержимое можно проверять и экспортировать.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Импортированные файлы") {
                    if passcodeFiles.isEmpty {
                        Text("Подходящих файлов пока нет.").foregroundStyle(.secondary)
                    } else {
                        ForEach(passcodeFiles) { item in
                            NavigationLink(item.name) {
                                FileDetailView(item: item)
                            }
                        }
                    }
                }
                Section("Резервные копии") {
                    Text("Резервные копии можно хранить и восстанавливать внутри собственного контейнера Noxis.")
                    Text("Изменение /private/var/mobile/Library/Caches/TelephonyUI-10/ из стороннего приложения не поддерживается этим проектом.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Пинкод")
            .fileImporter(isPresented: $importing, allowedContentTypes: [.item], allowsMultipleSelection: false) { result in
                do { if let url = try result.get().first { try store.importFile(url) } }
                catch { store.status = error.localizedDescription }
            }
        }
    }
}
