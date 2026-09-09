import SwiftUI
import ChinGoDesign

/// The bear climbing out of the bar to hug your finger.
///
/// **Not the 3D model, on purpose.** This is the one moment the flat drawing is better: a hug
/// is a squash-and-stretch gag, and squash-and-stretch is a 2D language. A rigged model doing
/// it needs the whole body deformed by hand for every beat, and the reward for that work is an
/// effect that reads *less* like the drawing everybody already knows.
///
/// **And it is not a frame sequence either.** Finch's interactions look smooth because of
/// timing and overshoot, not because somebody drew a hundred frames — springs run at whatever
/// the display refreshes at, so this is already 120Hz on a ProMotion phone and costs one
/// sprite. Authoring frames would fix the motion at the rate it was drawn.
///
/// The beats: it grows out of the bar, travels to the finger, squeezes, and hearts come off it.
/// Let go and it drops home.
struct BearHug: View {
    @Environment(\.accent) private var accent

    /// Where the finger is, in global coordinates. Nil means there is no hug happening.
    var at: CGPoint?
    /// Where it came from, so it has somewhere to go back to.
    var home: CGPoint

    /// Bumped each time a hug begins, to restart the hearts.
    var hugs: Int

    /// How hard the squeeze is right now, 0 to 1 — the hold, not a clip. See `MascotOrb`: a
    /// character that looks like it has agency and then plays a canned animation regardless of
    /// what your finger is doing is judged worse than a plain graphic.
    var squeeze: Double

    private static let size: CGFloat = 88

    var body: some View {
        GeometryReader { _ in
            if let at {
                ZStack {
                    Hearts(tint: accent.signal, trigger: hugs)
                        .offset(y: -Self.size * 0.42)

                    bear
                }
                .position(at)
                .transition(.identity)
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }

    private var bear: some View {
        Group {
            if let art = BearIcons.all[BearIcons.name(accent: accent.id, phase: nil)] {
                Image(uiImage: art).resizable().scaledToFit()
            } else {
                Image("Mascot").resizable().scaledToFit()
            }
        }
        .frame(width: Self.size, height: Self.size)
        // Squash on the vertical and stretch on the horizontal by the same amount, so the bear
        // keeps its volume while it squeezes. Growing in one axis without giving in the other
        // is a balloon inflating, which is the tell that separates a hug from a scale.
        .scaleEffect(x: 1 + squeeze * 0.16, y: 1 - squeeze * 0.13, anchor: .bottom)
        // A slight lean into it, and a lift. Arms are not drawn moving because the sprite has
        // none to move -- the whole body does the hugging, which is what a round character
        // this size reads as anyway.
        .rotationEffect(.degrees(-7 - squeeze * 9), anchor: .bottom)
        .offset(y: -squeeze * 6)
        .shadow(color: Ink.text.opacity(0.20), radius: 0, x: 5, y: 5)
    }
}

/// Hearts coming off a hug.
///
/// Four, on staggered loops, drifting up and apart. One heart is a notification; a handful is
/// somebody being pleased to see you.
private struct Hearts: View {
    var tint: Color
    var trigger: Int

    private static let count = 4
    private static let period: Double = 1.5

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60, paused: Motion.reduceMotion)) { timeline in
            let now = timeline.date.timeIntervalSinceReferenceDate

            ZStack {
                ForEach(0..<Self.count, id: \.self) { index in
                    let phase: Double = travel(at: now, index: index)
                    let lean: CGFloat = index.isMultiple(of: 2) ? -1 : 1
                    let drift: CGFloat = lean * CGFloat(phase) * 34
                    let rise: CGFloat = CGFloat(-phase) * 62
                    let fade: Double = phase < 0.15 ? phase / 0.15 : max(0, 1 - phase)
                    let size: CGFloat = 11 + CGFloat(phase) * 7

                    Image(systemName: "heart.fill")
                        .font(.system(size: size))
                        .foregroundStyle(tint)
                        .opacity(fade)
                        .offset(x: drift, y: rise)
                        .rotationEffect(.degrees(Double(lean) * phase * 22))
                }
            }
        }
    }

    private func travel(at now: Double, index: Int) -> Double {
        guard !Motion.reduceMotion else { return 0.5 }
        let offset = Double(index) / Double(Self.count) * Self.period
        return ((now + offset).truncatingRemainder(dividingBy: Self.period)) / Self.period
    }
}
