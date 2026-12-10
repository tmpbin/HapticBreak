import SwiftUI

// Generic UI atoms. The countdown ring is split into layers under UI/Ring/ (RingModel · RingAnimator · RingViews).

/// Primary action button (icon + text, stacked vertically). Monochrome and restrained by default; only
/// the primary action (`prominent`) carries the status accent color.
struct ActionButton: View {
    var title: String
    var symbol: String
    var prominent: Bool = false
    var accent: Color = .accentColor
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 15, weight: .medium))
                Text(title).font(.system(size: 11))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .foregroundStyle(prominent ? accent : Theme.neutralLabel)
            .background(prominent ? accent.opacity(0.12) : Theme.neutralFill)
            .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

/// Small interval-selection pill. Selected = single accent color, unselected = neutral, avoiding
/// multiple colors side by side.
struct Chip: View {
    var text: String
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 12, weight: selected ? .semibold : .regular))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5)
                .background(selected ? Color.accentColor : Theme.neutralFill)
                .foregroundStyle(selected ? Color.white : Theme.neutralLabel)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Small footer button. The glyphs stay small and quiet and the layout footprint stays exactly theirs;
/// the pointer target reaches past them — about `Theme.minHit` tall — and tints on hover so it reads as
/// clickable.
struct FooterButton: View {
    var title: String
    var symbol: String
    var action: () -> Void
    @State private var hovering = false

    /// Pointer target added around the glyphs. 11 pt text is a ~14 pt line, so 5 pt above and below make
    /// the target `Theme.minHit` tall.
    private static let reachX: CGFloat = 6
    private static let reachY: CGFloat = 5

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: symbol)
                Text(title)
            }
            .font(.system(size: 11))
            .padding(.horizontal, Self.reachX)
            .padding(.vertical, Self.reachY)
            .background(RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color.primary.opacity(hovering ? 0.07 : 0)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.secondary)
        .onHover { hovering = $0 }
        // The padding above *is* the target (a `contentShape` can't reach outside the button's own frame);
        // handing it back here keeps the layout the glyphs' own, so the panel's height and the glyph
        // positions are exactly what they were.
        .padding(.horizontal, -Self.reachX)
        .padding(.vertical, -Self.reachY)
    }
}

/// Number stepper with comfortable hit targets — what settings rows use instead of the system `Stepper`.
///
/// The system control's two arrows are only about 20×12 pt each at the regular control size, and AppKit
/// fixes that geometry (`controlSize` merely trades size for clumsiness). This draws a `− | +` capsule of
/// two real `Button`s instead — the system control's own 24 pt tall, so rows keep their rhythm, but each
/// half a 32×36 pt pointer target (the capsule plus a little reach above and below). It keeps what
/// matters from the system stepper: hold to repeat (`buttonRepeatBehavior`, macOS 14+), clamping at the
/// range ends, and a native stepper for assistive technology (`accessibilityRepresentation`). On macOS 13
/// — where custom buttons can't hold-to-repeat and the long ranges (0…60 min) would need dozens of
/// clicks — it falls back to the system `Stepper`.
///
/// The call shape mirrors `Stepper(_:value:in:step:)`; the number lives inside the `title` sentence.
struct NumberStepper: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int

    init(_ title: String, value: Binding<Int>, in range: ClosedRange<Int>, step: Int = 1) {
        self.title = title
        self._value = value
        self.range = range
        self.step = step
    }

    /// `value` moved one `step` in `direction` (−1 / +1), clamped to `range`.
    static func stepped(_ value: Int, direction: Int, step: Int, in range: ClosedRange<Int>) -> Int {
        min(max(value + direction * step, range.lowerBound), range.upperBound)
    }

    /// Whether a step in `direction` is still possible — a value at (or, from a stale preference, beyond)
    /// the end can only move back toward the range.
    static func canStep(_ value: Int, direction: Int, in range: ClosedRange<Int>) -> Bool {
        direction < 0 ? value > range.lowerBound : value < range.upperBound
    }

    var body: some View {
        if #available(macOS 14, *) {
            // A plain HStack rather than `LabeledContent`: that one top-aligns the sentence against a
            // control that has no text baseline, instead of centering it on the capsule.
            HStack(spacing: 12) {
                Text(title)
                Spacer(minLength: 0)
                capsule
            }
            // One native stepper for VoiceOver / Voice Control, not two unlabeled glyph buttons.
            .accessibilityRepresentation { Stepper(title, value: $value, in: range, step: step) }
        } else {
            Stepper(title, value: $value, in: range, step: step)
        }
    }

    @available(macOS 14, *)
    private var capsule: some View {
        HStack(spacing: 0) {
            segment("minus", direction: -1, side: .leading)
            Rectangle().fill(Color.primary.opacity(0.16)).frame(width: 1, height: 14)
            segment("plus", direction: 1, side: .trailing)
        }
        // Not `clipShape`: that would clip the buttons' pointer targets to the capsule as well.
        .background(Capsule().fill(Theme.controlFill))
        .fixedSize()
        .buttonRepeatBehavior(.enabled)
    }

    @available(macOS 14, *)
    private func segment(_ symbol: String, direction: Int, side: StepperSegmentStyle.Side) -> some View {
        Button {
            value = Self.stepped(value, direction: direction, step: step, in: range)
        } label: {
            Image(systemName: symbol).font(.system(size: 12, weight: .semibold))
        }
        .buttonStyle(StepperSegmentStyle(side: side))
        .disabled(!Self.canStep(value, direction: direction, in: range))
        // The reach is pointer target only; the layout stays the 24 pt capsule.
        .padding(.vertical, -StepperSegmentStyle.reach)
    }
}

/// One half of the stepper capsule: a glyph with a soft tint on hover / press — shaped to the capsule's
/// end, so it never pokes out — dimmed when disabled (range end, or the whole row switched off).
///
/// The geometry lives here. The visible half is 32×24 pt; `reach` more above and below is added to the
/// button's own frame as pointer target (a `contentShape` can't reach outside the frame it decorates),
/// and the caller hands it back to the layout with a negative padding.
@available(macOS 14, *)
private struct StepperSegmentStyle: ButtonStyle {
    enum Side { case leading, trailing }

    static let width: CGFloat = 32
    static let height: CGFloat = 24
    static let reach: CGFloat = 6
    let side: Side

    func makeBody(configuration: Configuration) -> some View { Segment(configuration: configuration, side: side) }

    private struct Segment: View {
        let configuration: Configuration
        let side: Side
        @Environment(\.isEnabled) private var isEnabled
        @State private var hovering = false

        private var tint: Double { !isEnabled ? 0 : configuration.isPressed ? 0.10 : hovering ? 0.05 : 0 }

        /// The half of the capsule this segment covers: round at its outer end only.
        private var shape: UnevenRoundedRectangle {
            let radius = StepperSegmentStyle.height / 2
            return side == .leading
                ? UnevenRoundedRectangle(topLeadingRadius: radius, bottomLeadingRadius: radius, style: .continuous)
                : UnevenRoundedRectangle(bottomTrailingRadius: radius, topTrailingRadius: radius, style: .continuous)
        }

        var body: some View {
            configuration.label
                .foregroundStyle(.primary)
                .frame(width: StepperSegmentStyle.width, height: StepperSegmentStyle.height)
                .background(shape.fill(Color.primary.opacity(tint)))
                .padding(.vertical, StepperSegmentStyle.reach)
                .contentShape(Rectangle())
                .opacity(isEnabled ? 1 : 0.3)
                .onHover { hovering = $0 }
        }
    }
}

/// Icon-only button padded up to `Theme.minHit` square, with a soft hover / press tint. Replaces
/// `.borderless` on bare SF Symbols, whose pointer target is just the 12–15 pt glyph. A label that sets
/// its own foreground style (e.g. a red trash can) keeps it; the default is the quiet secondary tone.
struct IconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Styled(configuration: configuration) }

    private struct Styled: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var isEnabled
        @State private var hovering = false

        var body: some View {
            configuration.label
                .foregroundStyle(.secondary)
                .frame(minWidth: Theme.minHit, minHeight: Theme.minHit)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color.primary.opacity(!isEnabled ? 0 : configuration.isPressed ? 0.12 : hovering ? 0.07 : 0)))
                .contentShape(Rectangle())
                .opacity(isEnabled ? 1 : 0.35)
                .onHover { hovering = $0 }
        }
    }
}

extension ButtonStyle where Self == IconButtonStyle {
    /// `.buttonStyle(.icon)` — see `IconButtonStyle`.
    static var icon: IconButtonStyle { IconButtonStyle() }
}

/// The system switch, with a roomier pointer target.
///
/// A grouped `Form` draws its switches at mini size — 36×16 pt — and only the switch itself reacts: the
/// label beside it is inert, so a form row is a 36×16 pt sliver in a 36 pt-tall, 400 pt-wide strip. This
/// wraps the *system* switch (same look, layout, animation, keyboard focus and VoiceOver semantics, pixel
/// for pixel) and lets a click anywhere on the label, the gap up to the switch, or within `reach` of it
/// flip it. The default reach covers a form row's own padding (≈ 10 pt a side), so the whole row is live.
///
/// The system switch keeps handling clicks on itself, so a direct click still flips it exactly once.
struct RowSwitchStyle: ToggleStyle {
    /// Pointer target added around the control, in points. Keep it below the gap to the neighbouring controls.
    var reach: CGFloat = 9

    func makeBody(configuration: Configuration) -> some View {
        Toggle(isOn: configuration.$isOn) { configuration.label }
            .toggleStyle(.switch)
            .contentShape(Rectangle().inset(by: -reach))
            .onTapGesture { configuration.isOn.toggle() }
    }
}

extension ToggleStyle where Self == RowSwitchStyle {
    /// `.toggleStyle(.rowSwitch)` — a form row's whole height is the target.
    static var rowSwitch: RowSwitchStyle { RowSwitchStyle() }
    /// `.toggleStyle(.rowSwitch(reach:))` — for switches that sit among other controls.
    static func rowSwitch(reach: CGFloat) -> RowSwitchStyle { RowSwitchStyle(reach: reach) }
}

/// Statistics card.
struct StatCard: View {
    var title: String
    var value: String
    var symbol: String
    var tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: symbol).font(.system(size: 16)).foregroundStyle(tint)
            Text(value).font(.system(size: 22, weight: .semibold, design: .rounded)).monospacedDigit()
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
