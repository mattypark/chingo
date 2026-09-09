import SwiftUI
import ChinGoDesign

/// The Zs drifting off a sleeping bear.
///
/// Uppercase. Bagel is a very heavy face and its lowercase z closes up into a blob at this
/// size — the letter has to survive being 17 points tall on top of a moving map.
///
/// Three, staggered, on a loop — the same reasoning as `RadarPulse`'s three rings: one is
/// something you wait for, and a crowd is weather. They rise, drift sideways and grow as they
/// go, which is the whole vocabulary of a comic-strip snore and reads instantly at any size.
///
/// Bagel, because a "z" here is a sound effect rather than a word — exactly the "short shout"
/// `DESIGN.md` keeps the display face for.
struct SleepZs: View {
    var tint: Color

    /// Seconds for one z to travel. Slow: a fast z reads as steam.
    private static let period: Double = 3.4
    private static let count = 3

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: Motion.reduceMotion)) { timeline in
            let now = timeline.date.timeIntervalSinceReferenceDate

            ZStack {
                ForEach(0..<Self.count, id: \.self) { index in
                    // Every value pulled out before it reaches a modifier. Inline, the type
                    // checker gives up on the arithmetic inside `.font` and `.offset` and the
                    // whole file fails to build with no error anybody can act on.
                    let phase: Double = travel(at: now, index: index)
                    let size: CGFloat = 17 + phase * 13
                    let fade: Double = phase < 0.12 ? phase / 0.12 : max(0, 1 - phase) * 0.9
                    let drift: CGFloat = CGFloat(sin(phase * 3.4)) * 9 + 6
                    let rise: CGFloat = CGFloat(-phase) * 44

                    Text("Z")
                        .font(.custom(Typeface.bagel, size: size))
                        .foregroundStyle(tint)
                        // Gone well before the top. A z still solid at the end of its travel
                        // reads as a thing that stopped, not as a sound going away.
                        .opacity(fade)
                        .offset(x: drift, y: rise)
                        .rotationEffect(.degrees(phase * 14))
                }
            }
            .allowsHitTesting(false)
        }
    }

    /// How far along one z is, 0 to 1. Reduced motion parks them: a frozen snore is still a
    /// legible "asleep", where a frozen mid-flight z is a rendering fault.
    private func travel(at now: Double, index: Int) -> Double {
        guard !Motion.reduceMotion else { return index == 0 ? 0.4 : 1 }
        let offset = Double(index) / Double(Self.count) * Self.period
        return ((now + offset).truncatingRemainder(dividingBy: Self.period)) / Self.period
    }
}
