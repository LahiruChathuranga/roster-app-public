import SwiftUI

/// Wraps a Date so it can drive `.sheet(item:)`. Using `.sheet(item:)`
/// instead of `.sheet(isPresented:)` + a separately-set optional avoids a
/// known SwiftUI race where the sheet can present a frame before the
/// optional updates, rendering blank on its first appearance.
struct IdentifiableDate: Identifiable {
    let date: Date
    var id: Date { date }
}

/// A soft rounded card with a gentle shadow, used throughout the app.
struct CardBackground: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .fill(Theme.card)
                    .shadow(color: Theme.blushDeep.opacity(0.12), radius: 14, x: 0, y: 8)
            )
    }
}

extension View {
    func cardBackground(padding: CGFloat = 16) -> some View {
        modifier(CardBackground(padding: padding))
    }
}

/// Round icon button used for month navigation chevrons.
struct CircleIconButton: View {
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Theme.blushDeep)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Theme.blush.opacity(0.15)))
        }
    }
}

/// Shows the shift's icon, or — for custom shifts with no icon — its code
/// as a small monogram. Used anywhere a shift needs a compact glyph.
@ViewBuilder
func shiftGlyph(_ shift: ShiftType, size: CGFloat, weight: Font.Weight = .bold) -> some View {
    if let icon = shift.icon {
        Image(systemName: icon)
            .font(.system(size: size, weight: weight))
    } else {
        Text(shift.code.prefix(3).uppercased())
            .font(.rounded(size * 0.85, weight: .heavy))
    }
}

/// A small colored capsule with icon + code, used for the shift legend.
struct ShiftChip: View {
    let shift: ShiftType

    var body: some View {
        HStack(spacing: 4) {
            shiftGlyph(shift, size: 10)
            Text(shift.code)
                .font(.rounded(11, weight: .bold))
        }
        .foregroundColor(shift.color)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .background(Capsule().fill(shift.color.opacity(0.15)))
    }
}

struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.rounded(13, weight: .bold))
            .foregroundColor(Theme.textSecondary)
            .textCase(.uppercase)
            .tracking(0.5)
    }
}

/// Gradient pill button used for primary actions (Add Photo / Add Document).
struct GirlishButtonStyle: ButtonStyle {
    let colors: [Color]
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule().fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}
