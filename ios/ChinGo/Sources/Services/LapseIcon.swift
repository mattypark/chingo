import UIKit
import UserNotifications
import ChinGoEngine

/// The bear missing you, on the home screen and once in Notification Centre.
///
/// Three days, three faces: barely changed, unmistakable, and then the one with the ears fully
/// down that earns a notification. The steps are deliberately uneven — a ramp that moves the
/// same amount every day teaches you to stop noticing on day two.
///
/// **Checked on launch, because there is nowhere else to check it.** `setAlternateIconName`
/// only works with the app running, so this can be neither a push nor a background task —
/// Duolingo's version works the same way for the same reason. It means the icon catches up the
/// moment you come back, which sounds backwards and is the only honest version: the alert it
/// fires belongs on a screen you are looking at.
///
/// **The notification is the opposite — it is scheduled ahead.** A local notification does not
/// need the app running, so it is booked three days out on every launch and cancelled the next
/// time you open the app. That is what makes it arrive at somebody who has stopped opening it,
/// which is the entire population it is for.
///
/// **Opt-in, and off by default.** `setAlternateIconName` always shows a system alert no public
/// API can suppress, so an automatic swap fires "You have changed the icon for ChinGo" at
/// somebody in the middle of something else.
///
/// **It never scolds.** Sad is not the same as blaming, and coming back puts your own icon
/// straight back with nothing said about where you were.
@MainActor
enum LapseIcon {

    /// Which icon for how many days away. Day zero is your own choice.
    static let ramp = [1: "AppIcon-Missing1", 2: "AppIcon-Missing2", 3: "AppIcon-Missing3"]

    /// How long before the bear gives up and says something. Matches the last face.
    static let speaksAfterDays = 3

    private static let request = "chingo.bear.missing"

    /// Which icon should be on the home screen right now.
    ///
    /// Pure, so the three cases that matter can be reasoned about without a running app:
    /// opted out is always your own choice, a first launch is not an absence, and coming back
    /// restores what you picked rather than leaving the bear sad.
    static func wanted(
        lastActiveDay: Int,
        today: Int,
        chosen: String?,
        wantsLapseIcon: Bool
    ) -> String? {
        guard wantsLapseIcon else { return chosen }
        // Never opened before. A brand-new install has not lapsed, it has not started.
        guard lastActiveDay > 0 else { return chosen }

        let away = today - lastActiveDay
        guard away > 0 else { return chosen }
        // Past the last face it stays on the last face. There is no day-nine bear, and
        // inventing one would be a ramp with no end that eventually just reads as broken.
        return ramp[min(away, ramp.count)] ?? chosen
    }

    /// Reconcile the home-screen icon with how long it has been.
    ///
    /// Returns nothing and throws nothing on purpose: every branch is allowed to do nothing,
    /// and a failure to set an icon is not worth interrupting a launch over.
    static func reconcile(
        lastActiveDay: Int,
        today: Int,
        chosen: String?,
        wantsLapseIcon: Bool
    ) {
        guard UIApplication.shared.supportsAlternateIcons else { return }

        let target = wanted(
            lastActiveDay: lastActiveDay,
            today: today,
            chosen: chosen,
            wantsLapseIcon: wantsLapseIcon
        )
        guard target != UIApplication.shared.alternateIconName else { return }
        UIApplication.shared.setAlternateIconName(target)
    }

    /// Book the "he misses you" notification for three days out, replacing any already booked.
    ///
    /// Called on every launch, so the clock restarts every time you open the app and the thing
    /// only ever fires at somebody who genuinely stopped. Same identifier every time, which is
    /// what makes booking it again a reschedule rather than a pile.
    static func scheduleLonelyNote(wantsLapseIcon: Bool) async {
        let centre = UNUserNotificationCenter.current()
        centre.removePendingNotificationRequests(withIdentifiers: [request])

        // Rides on the same permission as the develop alerts rather than asking for its own.
        // A second prompt for "and also this kind" is how an app gets denied for both.
        guard wantsLapseIcon,
              await centre.notificationSettings().authorizationStatus == .authorized
        else { return }

        let note = UNMutableNotificationContent()
        // The bear talking, and pleased rather than wounded. "You haven't opened ChinGo in 3
        // days" is a scoreboard; this is somebody looking forward to seeing you.
        note.title = "Your bear is waiting"
        note.body = "It's been a few days. Go and meet somebody — he'd love to hear about it."
        note.sound = .default

        let when = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(speaksAfterDays) * 24 * 60 * 60,
            repeats: false
        )
        try? await centre.add(
            UNNotificationRequest(identifier: request, content: note, trigger: when)
        )
    }
}
