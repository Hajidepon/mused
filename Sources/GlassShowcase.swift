import SwiftUI

// MARK: - Palette
//
// Warna dipakai untuk memberi konteks, bukan hiasan: mint = aksi utama,
// coral = peringatan, sky = informasi. Glass butuh konten berwarna di
// belakangnya supaya refraksinya terlihat.

enum GlassPalette {
    static let ink = Color(red: 0.05, green: 0.04, blue: 0.11)
    static let indigo = Color(red: 0.12, green: 0.15, blue: 0.46)
    static let violet = Color(red: 0.41, green: 0.19, blue: 0.71)
    static let teal = Color(red: 0.09, green: 0.40, blue: 0.46)
    static let mint = Color(red: 0.38, green: 0.93, blue: 0.80)
    static let coral = Color(red: 1.00, green: 0.52, blue: 0.44)
    static let sky = Color(red: 0.42, green: 0.70, blue: 1.00)
}

// MARK: - Glass helpers
//
// Semua pemakaian API Liquid Glass dibungkus di sini supaya file tampilan
// tidak perlu menyebut tipe `Glass` (iOS 26) di signature mana pun, dan
// fallback material selalu ada untuk iOS 18–25.

extension View {
    @ViewBuilder
    func glassCard(cornerRadius: CGFloat = 22) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            self.background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
        }
    }

    @ViewBuilder
    func glassCapsule(tint: Color? = nil, interactive: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            if let tint {
                self.glassEffect(.regular.tint(tint).interactive(), in: Capsule())
            } else if interactive {
                self.glassEffect(.regular.interactive(), in: Capsule())
            } else {
                self.glassEffect(in: Capsule())
            }
        } else {
            self.background(.ultraThinMaterial, in: Capsule())
        }
    }

    @ViewBuilder
    func glassID(_ id: String, in namespace: Namespace.ID) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffectID(id, in: namespace)
        } else {
            self
        }
    }

    @ViewBuilder
    func glassGroup(spacing: CGFloat, @ViewBuilder content: () -> some View) -> some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing, content: content)
        } else {
            content()
        }
    }
}

// MARK: - Background

/// Mesh gradient + dua blob blur yang bergerak lambat. Tanpa ini, kaca
/// tidak punya apa pun untuk direfraksi dan efeknya tidak terbaca.
struct AuroraBackground: View {
    @State private var drift = false

    var body: some View {
        ZStack {
            MeshGradient(
                width: 3,
                height: 3,
                points: [
                    [0.0, 0.0], [0.5, 0.0], [1.0, 0.0],
                    [0.0, 0.5], [0.5, 0.42], [1.0, 0.5],
                    [0.0, 1.0], [0.5, 1.0], [1.0, 1.0]
                ],
                colors: [
                    GlassPalette.ink, GlassPalette.indigo, GlassPalette.violet,
                    GlassPalette.indigo, GlassPalette.teal, GlassPalette.violet,
                    GlassPalette.ink, GlassPalette.teal, GlassPalette.indigo
                ]
            )

            Circle()
                .fill(GlassPalette.mint.opacity(0.55))
                .frame(width: 240, height: 240)
                .blur(radius: 80)
                .offset(x: drift ? 60 : -70, y: drift ? -180 : -60)

            Circle()
                .fill(GlassPalette.coral.opacity(0.50))
                .frame(width: 280, height: 280)
                .blur(radius: 90)
                .offset(x: drift ? 90 : 10, y: drift ? 260 : 160)

            Circle()
                .fill(GlassPalette.sky.opacity(0.35))
                .frame(width: 200, height: 200)
                .blur(radius: 70)
                .offset(x: drift ? -90 : 20, y: drift ? 340 : 420)
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 11).repeatForever(autoreverses: true), value: drift)
        .onAppear { drift = true }
        .accessibilityHidden(true)
    }
}

// MARK: - Model

private struct GlassChip: Identifiable {
    let id: String
    let title: String
    let icon: String
}

private struct GlassStat: Identifiable {
    let id: String
    let label: String
    let value: String
    let tint: Color
}

private struct DockItem: Identifiable {
    let id: String
    let title: String
    let icon: String
}

// MARK: - Showcase

struct GlassShowcaseView: View {
    @Namespace private var glassNamespace

    @State private var selectedChip = 0
    @State private var isExpanded = false
    @State private var intensity: Double = 0.62
    @State private var isLive = true
    @State private var selectedTab = 0
    @State private var status = "Siap"

    private let chips: [GlassChip] = [
        GlassChip(id: "akun", title: "Akun", icon: "person.2"),
        GlassChip(id: "sesi", title: "Sesi", icon: "key"),
        GlassChip(id: "audit", title: "Audit", icon: "checkmark.shield")
    ]

    private let stats: [GlassStat] = [
        GlassStat(id: "akun", label: "Akun", value: "3", tint: GlassPalette.mint),
        GlassStat(id: "aktif", label: "Sesi aktif", value: "2", tint: GlassPalette.sky),
        GlassStat(id: "kadaluarsa", label: "Kedaluwarsa", value: "1", tint: GlassPalette.coral)
    ]

    private let dock: [DockItem] = [
        DockItem(id: "akun", title: "Akun", icon: "person.2"),
        DockItem(id: "aktivitas", title: "Aktivitas", icon: "waveform.path.ecg"),
        DockItem(id: "setelan", title: "Setelan", icon: "slider.horizontal.3"),
        DockItem(id: "profil", title: "Profil", icon: "person.crop.circle")
    ]

    var body: some View {
        ZStack {
            AuroraBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    header
                    chipRow
                    morphCard
                    statCard
                    actionRow
                    footerNote
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { dockBar }
        .preferredColorScheme(.dark)
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Liquid Glass")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            Text("Permukaan kaca yang membiaskan konten di belakangnya. Ketuk untuk melihat morphing dan respons sentuh.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 24)
        .accessibilityElement(children: .combine)
    }

    // MARK: Chips

    private var chipRow: some View {
        glassGroup(spacing: 12) {
            HStack(spacing: 12) {
                ForEach(Array(chips.enumerated()), id: \.element.id) { index, chip in
                    chipButton(chip, index: index)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private func chipButton(_ chip: GlassChip, index: Int) -> some View {
        let isSelected = selectedChip == index

        return Button {
            withAnimation(.smooth(duration: 0.35)) { selectedChip = index }
            status = "Filter: \(chip.title)"
        } label: {
            Label(chip.title, systemImage: chip.icon)
                .font(.footnote.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .foregroundStyle(isSelected ? GlassPalette.ink : Color.white)
        }
        .buttonStyle(.plain)
        .glassCapsule(tint: isSelected ? GlassPalette.mint : nil, interactive: true)
        .glassID(isSelected ? "chip-active" : "chip-\(chip.id)", in: glassNamespace)
        .accessibilityLabel(chip.title)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    // MARK: Morphing card

    private var morphCard: some View {
        glassGroup(spacing: 18) {
            VStack(alignment: .leading, spacing: 0) {
                if isExpanded {
                    expandedCard
                } else {
                    compactCard
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .animation(.smooth(duration: 0.45), value: isExpanded)
    }

    private var compactCard: some View {
        Button {
            withAnimation(.smooth(duration: 0.45)) { isExpanded = true }
            status = "Kartu dibuka"
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "sparkles")
                    .font(.title3)
                    .foregroundStyle(GlassPalette.mint)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Kartu ringkas")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Ketuk untuk membuka")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.down")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .glassCard()
        .glassID("hero-card", in: glassNamespace)
    }

    private var expandedCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Kartu terbuka")
                    .font(.headline)
                    .foregroundStyle(.white)

                Spacer(minLength: 0)

                Button {
                    withAnimation(.smooth(duration: 0.45)) { isExpanded = false }
                    status = "Kartu ditutup"
                } label: {
                    Image(systemName: "xmark")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(8)
                }
                .buttonStyle(.plain)
                .glassCapsule(interactive: true)
                .accessibilityLabel("Tutup kartu")
            }

            Text("Satu ID kaca dipakai dua bentuk berbeda, jadi SwiftUI mem-morph permukaannya, bukan memudar antar dua view.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Intensitas")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                    Spacer(minLength: 0)
                    Text(intensity, format: .percent.precision(.fractionLength(0)))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.7))
                }

                Slider(value: $intensity, in: 0...1)
                    .tint(GlassPalette.mint)
                    .accessibilityLabel("Intensitas kaca")
            }

            Toggle(isOn: $isLive) {
                Text("Sinkron langsung")
                    .font(.subheadline)
                    .foregroundStyle(.white)
            }
            .tint(GlassPalette.mint)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
        .glassID("hero-card", in: glassNamespace)
    }

    // MARK: Stats

    private var statCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ringkasan")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.7))
                .textCase(.uppercase)

            ForEach(stats) { stat in
                HStack(spacing: 12) {
                    Circle()
                        .fill(stat.tint)
                        .frame(width: 8, height: 8)

                    Text(stat.label)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))

                    Spacer(minLength: 0)

                    Text(stat.value)
                        .font(.subheadline.monospacedDigit().weight(.semibold))
                        .foregroundStyle(.white)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
        .accessibilityElement(children: .combine)
    }

    // MARK: Actions

    private var actionRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            if #available(iOS 26.0, *) {
                HStack(spacing: 12) {
                    Button {
                        status = "Aksi utama dijalankan"
                    } label: {
                        Label("Jalankan", systemImage: "play.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.glassProminent)

                    Button {
                        status = "Dibagikan"
                    } label: {
                        Label("Bagikan", systemImage: "square.and.arrow.up")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.glass)
                }
            } else {
                HStack(spacing: 12) {
                    Button {
                        status = "Aksi utama dijalankan"
                    } label: {
                        Label("Jalankan", systemImage: "play.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(GlassPalette.mint)
                    .foregroundStyle(GlassPalette.ink)

                    Button {
                        status = "Dibagikan"
                    } label: {
                        Label("Bagikan", systemImage: "square.and.arrow.up")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                    .tint(.white)
                }
            }

            Text(status)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.65))
                .accessibilityLabel("Status: \(status)")
        }
    }

    private var footerNote: some View {
        Text("Di iOS 18–25 layar ini memakai fallback material, jadi tidak ada yang kosong saat dipasang di device lama.")
            .font(.caption)
            .foregroundStyle(.white.opacity(0.55))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 8)
    }

    // MARK: Dock

    private var dockBar: some View {
        glassGroup(spacing: 10) {
            HStack(spacing: 10) {
                ForEach(Array(dock.enumerated()), id: \.element.id) { index, item in
                    dockButton(item, index: index)
                }
            }
            .padding(10)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }

    private func dockButton(_ item: DockItem, index: Int) -> some View {
        let isSelected = selectedTab == index

        return Button {
            withAnimation(.smooth(duration: 0.3)) { selectedTab = index }
            status = "Tab: \(item.title)"
        } label: {
            VStack(spacing: 3) {
                Image(systemName: item.icon)
                    .font(.system(size: 17, weight: .semibold))
                Text(item.title)
                    .font(.system(size: 9, weight: .semibold))
            }
            .foregroundStyle(isSelected ? GlassPalette.ink : Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
        }
        .buttonStyle(.plain)
        .glassCapsule(tint: isSelected ? GlassPalette.mint : nil, interactive: true)
        .glassID(isSelected ? "dock-active" : "dock-\(item.id)", in: glassNamespace)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

#Preview {
    GlassShowcaseView()
}
