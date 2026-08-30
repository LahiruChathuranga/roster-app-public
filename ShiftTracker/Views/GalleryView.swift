import SwiftUI
import PhotosUI

struct GalleryView: View {
    @EnvironmentObject var galleryStore: GalleryStore
    @State private var selectedDate = Date()
    @State private var photoPickerItem: PhotosPickerItem?
    @State private var showingDocumentPicker = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                VStack(spacing: 16) {
                    header
                    controlsCard
                    if galleryStore.groupedByDate().isEmpty {
                        emptyState
                    } else {
                        gridList
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .navigationBarHidden(true)
            .onChange(of: photoPickerItem) { newItem in
                guard let newItem = newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                        galleryStore.addPhoto(data: data, for: selectedDate)
                    }
                    photoPickerItem = nil
                }
            }
            .sheet(isPresented: $showingDocumentPicker) {
                DocumentPicker { url in
                    galleryStore.addDocument(from: url, for: selectedDate)
                }
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Gallery")
                .font(.rounded(28, weight: .heavy))
                .foregroundColor(Theme.textPrimary)
            Spacer()
        }
        .padding(.top, 8)
    }

    private var controlsCard: some View {
        VStack(spacing: 12) {
            DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.compact)
                .tint(Theme.blushDeep)

            HStack(spacing: 10) {
                PhotosPicker(selection: $photoPickerItem, matching: .images) {
                    Label("Add Photo", systemImage: "photo.badge.plus")
                        .font(.rounded(13, weight: .bold))
                }
                .buttonStyle(GirlishButtonStyle(colors: [Theme.blush, Theme.blushDeep]))

                Button {
                    showingDocumentPicker = true
                } label: {
                    Label("Add Document", systemImage: "doc.badge.plus")
                        .font(.rounded(13, weight: .bold))
                }
                .buttonStyle(GirlishButtonStyle(colors: [Theme.lavender, Theme.lavenderDeep]))

                Spacer()
            }
        }
        .cardBackground()
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "heart.text.square.fill")
                .font(.system(size: 46))
                .foregroundColor(Theme.blush)
            Text("No memories yet")
                .font(.rounded(17, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            Text("Pick a date above and add a photo\nor document to get started 💕")
                .font(.rounded(13))
                .multilineTextAlignment(.center)
                .foregroundColor(Theme.textSecondary)
            Spacer()
        }
    }

    private var gridList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                ForEach(galleryStore.groupedByDate(), id: \.date) { group in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(displayDate(group.date))
                            .font(.rounded(13, weight: .bold))
                            .foregroundColor(Theme.textSecondary)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 10)], spacing: 10) {
                            ForEach(group.items) { item in
                                AttachmentTile(attachment: item)
                            }
                        }
                    }
                }
            }
            .padding(.bottom, 24)
        }
    }

    private func displayDate(_ key: String) -> String {
        guard let d = GalleryStore.dateFormatter.date(from: key) else { return key }
        let f = DateFormatter()
        f.dateFormat = "EEEE, d MMMM"
        return f.string(from: d)
    }
}

struct AttachmentTile: View {
    let attachment: Attachment
    @EnvironmentObject var galleryStore: GalleryStore
    @State private var isPreviewing = false

    var body: some View {
        Button {
            isPreviewing = true
        } label: {
            thumbnail
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: Theme.blushDeep.opacity(0.12), radius: 6, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                galleryStore.delete(attachment)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .fullScreenCover(isPresented: $isPreviewing) {
            QuickLookPreview(url: galleryStore.fileURL(for: attachment)) {
                isPreviewing = false
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var thumbnail: some View {
        if attachment.kind == .photo,
           let uiImage = UIImage(contentsOfFile: galleryStore.fileURL(for: attachment).path) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 100, height: 100)
        } else {
            ZStack {
                LinearGradient(
                    colors: [Theme.lavender.opacity(0.3), Theme.blush.opacity(0.3)],
                    startPoint: .top, endPoint: .bottom
                )
                Image(systemName: "doc.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Theme.lavenderDeep)
            }
        }
    }
}
