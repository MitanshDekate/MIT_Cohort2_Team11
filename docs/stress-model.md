# Stress model

On-device machine learning that estimates how stressed someone is right now from Apple Health data, and personalises itself from their own "How are you feeling?" answers.

It is an estimate, not a diagnosis. Don't show it as medical advice.

## Files

| File | What it does |
| --- | --- |
| `SeizureCare/ML/StressFeatures.swift` | Turns raw Health readings into 4 numbers (features). Pure Swift, no HealthKit. |
| `SeizureCare/ML/StressModel.swift` | The model: logistic regression with online learning. Pure Swift. |
| `SeizureCare/ML/StressHealthReader.swift` | Reads heart rate, HRV, resting heart rate and sleep from HealthKit. |
| `SeizureCare/ML/StressEstimator.swift` | `ObservableObject` the views use: connect, refresh, learn from check-ins. |
| `SeizureCare/Views/Stress/StressEstimateSection.swift` | The "Right now" section at the top of the Stress tab. |
| `tools/stress_model_check.py` | Python copy of the maths with 41 checks and a learning simulation. |

## How it works

**1. Features.** Each one compares you with your own normal, not with other people. Each is clamped to -3...3. Positive means the stressed direction, and 0 means normal or no data.

| # | Feature | Compared with |
| --- | --- | --- |
| 1 | Heart rate while sitting still, last hour | Same time of day over the past 14 days (z-score) |
| 2 | Heart rate variability (SDNN), newest reading in the last 8 h, sign flipped | Past 30 days (z-score) |
| 3 | Hours asleep last night | Your usual (hours short) |
| 4 | Resting heart rate today | Past 30 days (z-score) |

It only uses heart rate readings that the watch tagged as taken while sitting still (`HKMetadataKeyHeartRateMotionContext = sedentary`), so exercise doesn't look like stress.

**2. Model.** It uses logistic regression:

```
P(stressed) = sigmoid(bias + 0.7·HR + 1.0·HRV + 0.5·sleep + 0.5·restingHR)
```

- The starting weights are set by hand to follow the direction stress research reports. **They are not fitted to any dataset.**
- With everything at your normal, the score is about 27% (Low).
- The levels are Low below 0.4, Moderate from 0.4 to 0.7, and High from 0.7. They are set high so the app doesn't over-alarm people.
- `StressEstimate.mainReason` names the feature that pushed the score up most, for example "Less sleep than usual".
- `hasEnoughData` is false with fewer than 2 features. Show "not enough data" instead of a level.

**3. Learning.** Each stress check-in answer becomes a target: Calm 0, Okay 0.25, Tense 0.6, Anxious 0.85, Overwhelmed 1. The model then takes one gradient-descent step on the log-loss. Three rules keep it stable:

- L2 regularisation pulls the weights back toward the starting weights, so a few odd answers can't wreck the model.
- It only learns from a stress answer that is new. Re-saving the sheet, or the sample answer the app starts with, doesn't count.
- It takes a fresh reading first if the last one is over 30 minutes old, and only learns when there is a reading from the last 2 hours.
- Changing the answer for the same reading replaces the old answer instead of counting twice.

The learned model is saved in `UserDefaults` under the key `stressModel.v1`.

## Setup in Xcode

1. Add the `SeizureCare/ML` folder to the **SeizureCare** app target, not the widget.
2. Go to the app target, then **Signing & Capabilities**, then **+ Capability**, and add **HealthKit**.
3. On the app target's **Info** tab, add `NSHealthShareUsageDescription` ("Privacy - Health Share Usage Description"). For example: "SeizureCare reads heart rate, heart rate variability and sleep to estimate your stress level."
4. Use a real iPhone paired with an Apple Watch. The simulator has no heart data.

## Where it shows up in the app

- **Stress tab, "Right now" section** (`StressEstimateSection.swift`):
  1. It first shows **Connect Apple Health** with a short explanation. iOS asks for permission only when the person taps it, not as soon as the tab opens.
  2. After that it shows "Low/Moderate/High stress", the main reason, how many of the 4 signals it used, and how many check-ins it has learned from.
  3. If there's too little data, it shows "Not enough data yet" with what to do.
  4. It takes a new reading each time the tab opens, and on pull to refresh.
- **Today tab, "How are you feeling?" sheet** (`SelfCheckInCard.swift`): saving a new stress answer teaches the model.
- **`SeizureCareApp.swift`** creates one `StressEstimator` for the whole app, and the `MainTabView` preview gets its own.
- **Safety:** if the Info.plist usage text is missing, the section shows a setup message instead of crashing the app. If the HealthKit capability is missing, the error from iOS is shown instead.
- The **Today ring** still uses the check-in answer, not the model.

## Testing

```
python tools/stress_model_check.py
```

This checks the feature maths, the overlap of iPhone and Watch sleep, the levels, the learning rules, and that random answers can't make the weights blow up. It also simulates a person whose stress shows in heart rate but not sleep, with 10% wrong answers. Over 5 runs and 120 check-ins:

- the weights move toward that person's best possible fit (gap 1.08 → 0.21 to 0.53);
- the sleep weight drops;
- ranking of truly stressed moments improves from 79–83% to 83–89% (AUC).

After only 30 check-ins, ranking can dip slightly on some runs before it improves.

## Limits, said plainly

- **Not compiled yet.** The Swift was written on Windows, where the compiler is blocked. Expect to fix small build errors in Xcode.
- **The HealthKit reader and the screens are untested.** Only the maths has been checked, through the Python copy.
- **The starting weights are hand-set**, and the model has only been tested on simulated data, never on real people.
- It needs an Apple Watch worn most of the day and at night. Without enough data, it says so instead of guessing.
- Heart rate and HRV also change with illness, caffeine, alcohol and medication, including anti-seizure drugs. A high score can have causes other than stress.
