import SwiftUI
import ChinGoDesign

/// The wedge on the ground showing which way you are facing.
///
/// Lifted from Bump, and from every map app that has one, because it answers a question the
/// map cannot: the bear tells you *where* you are and this tells you which way you are pointed.
/// Matthew's own words on noticing it work — "I'm pointing north and it detects that I'm
/// actually pointing north" — are the whole argument for having it.
///
/// **It is the second soft thing allowed on this map, and it is allowed for the first one's
/// reason.** `DESIGN.md` bans translucent fills and soft edges by name, and `SkyBand` is the
/// standing exception because it is not printed on the world — it *is* the world. A heading
/// cone is the same kind of object: it is a beam falling on the ground, and a beam with a 3pt
/// ink outline and a hard drop shadow would be a printed arrow, which is a different and much
/// worse thing. Nothing else gets this.
///
/// **It lies on the ground, not on the screen.** The map is raked, so a wedge drawn upright
/// would stand in front of the bear like a card. It is squashed vertically by the same ratio
/// the contact shadow uses, which is what puts it on the road.
struct HeadingCone: View {
    /// Which way, in screen degrees — zero points up the screen, the same convention the
    /// bear's own facing uses.
    var facing: Double
    /// The player's colour. Bump's is blue because Bump has one colour; this one is whichever
    /// the player chose, so the cone and the bear it comes out of agree.
    var tint: Color
    /// How far the beam reaches, in points.
    var reach: CGFloat

    /// How wide the beam opens. Narrow enough to mean a direction rather than a region — past
    /// about 60 degrees it stops reading as pointing and starts reading as lighting.
    private static let spread: Double = 46

    var body: some View {
        Wedge(spread: Self.spread)
            .fill(
                // Bright where it leaves the bear, gone by the end. A beam that stays solid to
                // its tip reads as a shape with an edge, which is the one thing this must not
                // have — it would become an arrow drawn on the road.
                LinearGradient(
                    colors: [tint.opacity(0.62), tint.opacity(0.22), tint.opacity(0)],
                    startPoint: .bottom,
                    endPoint: .top
                )
            )
            .frame(width: reach * 1.5, height: reach)
            // **Turn first, then flatten.** The order is the whole correctness of this.
            //
            // SwiftUI applies modifiers outward, so writing the squash first means the wedge
            // is flattened and *then* rotated — which spins an already-oval shape around the
            // screen and points it somewhere that is not where it was asked to point. The
            // bear turns in real 3D and was therefore right all along; the cone beside it was
            // off by a growing amount the further from straight-ahead it got, which reads as
            // the two disagreeing about which way you are facing.
            //
            // Rotating in ground space and squashing afterwards is what a projection actually
            // is, and it makes the cone land under the bear's nose at every angle.
            .rotationEffect(.degrees(facing), anchor: .bottom)
            .scaleEffect(y: 0.42, anchor: .bottom)
            .allowsHitTesting(false)
    }
}

/// A triangle opening upward from the bottom-centre, with a rounded far edge.
private struct Wedge: Shape {
    /// Total opening angle, in degrees.
    var spread: Double

    func path(in rect: CGRect) -> Path {
        let apex = CGPoint(x: rect.midX, y: rect.maxY)
        let half = (spread / 2) * .pi / 180
        let reach = rect.height

        // Swept as an explicit polyline rather than with `addArc`.
        //
        // `addArc`'s `clockwise` flag is expressed in SwiftUI's flipped coordinate space,
        // where y grows downward — so the sense of it is the opposite of the one anybody
        // reasons with, and getting it wrong does not draw a broken shape. It draws the
        // *complement*: the long way round the circle, which is a wedge pointing exactly
        // backwards. All four test angles were reversed and every one of them still looked
        // like a perfectly good cone.
        //
        // Sixteen segments is smooth at any size this is drawn and leaves nothing to a flag.
        let steps = 16
        var path = Path()
        path.move(to: apex)
        for step in 0...steps {
            let angle = -.pi / 2 - half + (2 * half) * Double(step) / Double(steps)
            path.addLine(to: CGPoint(
                x: apex.x + CGFloat(cos(angle)) * reach,
                y: apex.y + CGFloat(sin(angle)) * reach
            ))
        }
        path.closeSubpath()
        return path
    }
}
