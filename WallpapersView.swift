import SwiftUI
import PhotosUI

struct WallpapersView: View {
    @EnvironmentObject private var store: NoxisStore
    @State private var pickerItem: PhotosPickerItem?
    @State private var preview: UIImage?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    NoxisHeader(subtitle: "Галерея оформления")
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label("Выбрать изображение", systemImage: "photo.on.rectangle.angled")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(store.accent, in: RoundedRectangle(cornerRadius: 16))
                            .foregroundStyle(.white)
                    }
                    if let preview {
                        Image(uiImage: preview)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                        Text("Изображение загружено. Сохрани его в Фото или установи обои через настройки iOS.")
                            .font(.footnote).foregroundStyle(.secondary)
                    } else {
                        EmptyState(symbol: "photo", title: "Нет предпросмотра", detail: "Выбери изображение из медиатеки.")
                    }
                    Text("iOS не предоставляет сторонним приложениям публичный API для бесшумной установки системных обоев. Noxis подготовит изображение для ручной установки.")
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding()
            }
            .navigationBarHidden(true)
            .onChange(of: pickerItem) { _, item in
                Task {
                    guard let data = try? await item?.loadTransferable(type: Data.self),
                          let image = UIImage(data: data) else { return }
                    preview = image
                    store.log("Wallpaper image selected")
                }
            }
        }
    }
}
