# Driving the app without a phone, a friend, or three days

`simctl` can launch a screen but it cannot tap, hold, drag, walk down a street or wait a week.
Almost every interesting state in this app is behind one of those, so almost every interesting
state has a launch flag. This is the whole list.

All of it is `#if DEBUG` and gated on an argument, so none of it exists in a shipped build and
none of it runs on a normal debug launch either.

```bash
xcrun simctl launch <device> com.matthewpark.chingo -seedDemo -accent 5 -walk 130
```

Flags compose. `scripts/` has no wrapper for this on purpose — the argument list *is* the
interface, and hiding it behind a script is how you end up with a script nobody can extend.

## Filling the app with something to look at

| Flag | What it does |
|---|---|
| `-seedDemo` | Four friends, five people standing nearby, memories on the map, photos on two of them. Everything else assumes this. |
| `-accent <0-7>` | Forces the player's colour. Eight accents × every screen is not something anybody taps through by hand. |
| `-streak live\|lapsed\|none\|repaired` | Which streak the seeded history produces. `lapsed` is the only state where the repair button exists; `repaired` proves a stored freeze reaches the counter through the real store. |

## Landing on a screen

| Flag | What it does |
|---|---|
| `-open globe\|catch\|album\|profile\|streak\|edit\|bears` | Opens that surface directly. `edit` is the profile editor, two taps in; `bears` is the 3D lab. |
| `-onboardStep name\|age\|look\|permissions\|friends\|done` | Starts first run on that screen. |
| `-resetOnboarding` | Clears the completion stamp so first run happens again without deleting the store. |

## Making something happen

| Flag | What it does |
|---|---|
| `-answer <text>` | Types the name on the onboarding name step. |
| `-age <number>` | Types the age. Separate from `-answer` because one flag typed itself into every question it reached. |
| `-autoSubmit` | Presses the question's own primary button a beat later — the only way to see the answer rise, which is a *submit* beat. |
| `-walk <degrees>` | Pretends you are walking on that bearing. The simulator never moves, so without this the walk cycle, the bear's facing and everything downstream of "am I moving" can only be seen outdoors. |
| `-doze` | Sends the bear straight to sleep instead of waiting five minutes. |
| `-tour globe\|reveal\|rail\|hug` | Drives a whole interaction so it can be filmed. `hug` fakes a finger; `rail` steps focus down the nearby list; `reveal` taps a bear; `globe` opens the globe and leaves again. |

## Forcing the sky

| Flag | What it does |
|---|---|
| `-skyAltitude <degrees>` | Pins the sun's height. The whole twilight ramp happens in about twenty minutes a day, so nine tenths of the palette is otherwise unobservable. `-5` is dusk, `2` is sunset, `70` is midday. |
| `-skyAzimuth <degrees>` | Pins its direction. Forcing the height alone leaves the sun wherever it really is, which at most hours is behind you and off screen. |

## What still has no flag

Honest list, so nobody hunts for one that does not exist:

- **Catching somebody.** Needs the camera, and the simulator has none worth using. `-open catch`
  reaches the sheet; the photo has to come from the library.
- **The three-day sad icon ramp and its notification.** Both are real elapsed time. The rule is
  pure and unit-tested in `ChinGoEngineTests/AppIconTests.swift`; the faces themselves can be
  looked at with `./assets/bear3d/make.sh` and `icons.py`.
- **Anything two phones would tell you** — presence, the globe filling with real friends, a
  catch from the other side. That is the backend session's half.

## Looking at the bear without the app at all

```bash
./assets/bear3d/make.sh          # build the model, export USDZ, render a turnaround
Blender --background bear.blend --python watch.py -- walk <out>   # a clip, frame by frame
Blender --background bear.blend --python icons.py -- <out>        # the three sad faces
```

Six seconds a round, against five minutes for build-install-launch-screenshot. Proportions and
poses are argued with here, never in the app.

## The one thing worth knowing about the loop

Record video rather than taking stills. Every animation in this app is timed, and a still of a
transition tells you it exists and nothing about whether it is right:

```bash
xcrun simctl io <device> recordVideo --codec h264 -f take.mp4 &
# ... launch, wait ...
ffmpeg -ss 4.3 -t 1.4 -i take.mp4 -vf "fps=12,scale=250:-1,tile=6x3" -frames:v 1 sheet.png
```

A contact sheet of a second and a half is how every motion bug in this app has been found —
including two where the thing was *drawn correctly* and pointing exactly backwards.
