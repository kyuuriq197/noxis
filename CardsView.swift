import SwiftUI
import UniformTypeIdentifiers

struct CardsView: View {
    @EnvironmentObject private var store: NoxisStore
    @State private var importing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    NoxisHeader(subtitle: "Твоя цифровая библиотека")
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Мои карты")
                                .font(.title2.bold())
                            Text("\(store.items.count) импортированных файлов")
                                .foregroundStyle(.secondary)
                                .font(.caption)
                        }
                        Spacer()
                        Button { importing = true } label: {
                            Label("Импорт", systemImage: "plus")
                                .font(.subheadline.bold())
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    if store.items.isEmpty {
                        EmptyState(symbol: "rectangle.stack", title: "Пока пусто", detail: "Импортируй поддерживаемый файл, чтобы он появился здесь.")
                    } else {
                        ForEach(store.items) { item in
                            NavigationLink {
                                FileDetailView(item: item)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: icon(for: item.kind))
                                        .font(.title2)
                                        .frame(width: 48, height: 48)
                                        .background(store.accent.opacity(0.16), in: RoundedRectangle(cornerRadius: 14))
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.name).font(.headline).lineLimit(1)
                                        Text("\(item.kind) · \(item.date.formatted(date: .abbreviated, time: .shortened))")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                                }
                                .padding(14)
                                .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) { store.delete(item) } label: {
                                    Label("Удалить", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationBarHidden(true)
            .fileImporter(isPresented: $importing, allowedContentTypes: [.item], allowsMultipleSelection: false) { result in
                do { if let url = try result.get().first { try store.importFile(url) } }
                catch { store.status = error.localizedDescription }
            }
        }
    }

    private func icon(for kind: String) -> String {
        switch kind {
        case "PNG", "JPG", "JPEG", "HEIC": return "photo"
        case "ZIP", "PASSTHM": return "archivebox"
        default: return "doc.text"
        }
    }
}

struct FileDetailView: View {
    @EnvironmentObject private var store: NoxisStore
    let item: ImportedItem
    @State private var plistText = ""
    @State private var showPlist = false

    var body: some View {
        List {
            Section("Файл") {
                LabeledContent("Имя", value: item.name)
                LabeledContent("Тип", value: item.kind)
                LabeledContent("Добавлен", value: item.date.formatted())
            }
            Section {
                ShareLink(item: store.fileURL(for: item)) {
                    Label("Поделиться / экспортировать", systemImage: "square.and.arrow.up")
                }
                Button("Попробовать прочитать как plist") {
                    plistText = store.readPlist(item)
                    showPlist = true
                }
            }
        }
        .navigationTitle("Информация")
        .sheet(isPresented: $showPlist) {
            NavigationStack {
                ScrollView { Text(plistText).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding() }
                    .navigationTitle("Содержимое plist")
                    .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Готово") { showPlist = false } } }
            }
        }
    }
}
