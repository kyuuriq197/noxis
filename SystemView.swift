import SwiftUI

struct SystemView: View {
    @EnvironmentObject private var store: NoxisStore
    @State private var showingLog = false

    private let colors = ["Violet", "Blue", "Mint", "Orange", "Pink"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Внешний вид") {
                    Picker("Акцентный цвет", selection: $store.accentName) {
                        ForEach(colors, id: \.self) { Text($0).tag($0) }
                    }
                    Toggle("Тёмная тема", isOn: $store.darkMode)
                }
                Section("Журнал") {
                    Button { showingLog = true } label: {
                        Label("Открыть hotdog_wallet.log", systemImage: "doc.text.magnifyingglass")
                    }
                    Text(store.status).font(.caption).foregroundStyle(.secondary)
                }
                Section("О приложении") {
                    LabeledContent("Приложение", value: "Noxis")
                    LabeledContent("Автор", value: "kyuuriq197")
                    LabeledContent("Telegram", value: "@kyuuriq")
                    LabeledContent("Версия", value: "0.1.0")
                }
            }
            .navigationTitle("Система")
            .sheet(isPresented: $showingLog) {
                NavigationStack {
                    ScrollView {
                        Text(store.readLog())
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                    }
                    .navigationTitle("Журнал Noxis")
                    .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Готово") { showingLog = false } } }
                }
            }
        }
    }
}
