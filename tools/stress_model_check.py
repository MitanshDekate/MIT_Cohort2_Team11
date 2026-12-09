"""Checks the stress model's maths without Xcode.

This is a line-by-line Python copy of SeizureCare/ML/StressFeatures.swift and
SeizureCare/ML/StressModel.swift. If you change the Swift, change this too.
It does NOT test the HealthKit code (StressHealthReader.swift): that needs an iPhone.

Run:  python tools/stress_model_check.py
Needs only the Python standard library.
"""
import math
import random
from datetime import datetime, timedelta

# ---------------------------------------------------------------- StressMath


def mean(xs):
    return sum(xs) / len(xs) if xs else 0.0


def standard_deviation(xs):
    if len(xs) < 2:
        return 0.0
    m = mean(xs)
    return math.sqrt(sum((x - m) ** 2 for x in xs) / (len(xs) - 1))


def z_score(x, history, min_sd):
    return (x - mean(history)) / max(standard_deviation(history), min_sd)


def clamp(x, limit=3.0):
    return min(max(x, -limit), limit)


def sigmoid(z):
    return 1 / (1 + math.exp(-z))


def covered_hours(ranges):
    ranges = sorted((r for r in ranges if r[1] > r[0]), key=lambda r: r[0])
    total, current = 0.0, None
    for start, end in ranges:
        if current and start <= current[1]:
            current = (current[0], max(current[1], end))
        else:
            if current:
                total += (current[1] - current[0]).total_seconds()
            current = (start, end)
    if current:
        total += (current[1] - current[0]).total_seconds()
    return total / 3600

# ---------------------------------------------------------------- StressFeatures

NAMES = ["Heart rate above your normal", "Heart rate variability below your normal",
         "Less sleep than usual", "Resting heart rate above your normal"]


def features(recent_hr=(), hr_history=(), latest_hrv=None, hrv_history=(),
             rhr_today=None, rhr_history=(), sleep_last=None, sleep_history=()):
    values, available = [0.0] * 4, [False] * 4
    if len(recent_hr) >= 3 and len(hr_history) >= 30:
        values[0], available[0] = z_score(mean(recent_hr), hr_history, 2), True
    if latest_hrv is not None and len(hrv_history) >= 5:
        values[1], available[1] = -z_score(latest_hrv, hrv_history, 3), True
    if sleep_last is not None:
        usual = mean(sleep_history) if len(sleep_history) >= 3 else 7.5
        values[2], available[2] = usual - sleep_last, True
    if rhr_today is not None and len(rhr_history) >= 5:
        values[3], available[3] = z_score(rhr_today, rhr_history, 1.5), True
    return [clamp(v) for v in values], available

# ---------------------------------------------------------------- StressModel

PRIOR_W, PRIOR_B, LR, L2 = [0.7, 1.0, 0.5, 0.5], -1.0, 0.1, 0.05
TARGETS = {"Calm": 0.0, "Okay": 0.25, "Tense": 0.6, "Anxious": 0.85, "Overwhelmed": 1.0}


def level(p):
    return "Low" if p < 0.4 else "Moderate" if p < 0.7 else "High"


class Model:
    def __init__(self):
        self.w, self.b, self.n = list(PRIOR_W), PRIOR_B, 0

    def probability(self, x):
        return sigmoid(self.b + sum(w * v for w, v in zip(self.w, x)))

    def learn(self, x, target):
        error = min(max(target, 0), 1) - self.probability(x)
        for i in range(len(self.w)):
            self.w[i] += LR * (error * x[i] - L2 * (self.w[i] - PRIOR_W[i]))
        self.b += LR * (error - L2 * (self.b - PRIOR_B))
        self.n += 1

    def copy(self):
        m = Model()
        m.w, m.b, m.n = list(self.w), self.b, self.n
        return m

# ---------------------------------------------------------------- checks

checks = 0


def check(condition, message):
    global checks
    assert condition, message
    checks += 1


def close(a, b, tol=1e-6):
    return abs(a - b) <= tol


# Feature maths, worked by hand
hr_hist = [70.0, 74.0] * 15                     # mean 72, sd ~2.03
x, avail = features(recent_hr=[74, 75, 76], hr_history=hr_hist)
check(close(x[0], (75 - 72) / standard_deviation(hr_hist)), "heart rate z-score")
check(avail == [True, False, False, False], "only heart rate available")

x, _ = features(latest_hrv=30, hrv_history=[50, 60, 40, 50, 50])   # mean 50, sd ~7.07
check(close(x[1], (50 - 30) / standard_deviation([50, 60, 40, 50, 50])), "HRV drop is positive when HRV is low")
x, _ = features(latest_hrv=70, hrv_history=[50, 60, 40, 50, 50])
check(x[1] < 0, "HRV above normal lowers the score")

x, _ = features(sleep_last=5.0, sleep_history=[8, 8, 8])
check(close(x[2], 3.0), "3 hours short of an 8-hour usual")
x, _ = features(sleep_last=6.0, sleep_history=[8, 8])          # under 3 nights: compare with 7.5 h
check(close(x[2], 1.5), "falls back to 7.5 hours")

x, _ = features(rhr_today=60, rhr_history=[60, 60, 60, 60, 60])  # sd 0 -> min sd 1.5
check(close(x[3], 0.0), "steady resting HR gives 0")
x, _ = features(rhr_today=63, rhr_history=[60, 60, 60, 60, 60])
check(close(x[3], 2.0), "min SD stops a steady history from blowing up")

x, _ = features(sleep_last=0.0, sleep_history=[9, 9, 9])
check(x[2] == 3.0, "clamped to 3")

x, avail = features(recent_hr=[80, 80], hr_history=hr_hist, latest_hrv=30, hrv_history=[50] * 4)
check(avail == [False, False, False, False] and x == [0.0] * 4, "too little data means no feature")

# Overlapping sleep from iPhone and Watch counts once
t = datetime(2026, 12, 8, 23, 0)
check(close(covered_hours([(t, t + timedelta(hours=4)), (t + timedelta(hours=2), t + timedelta(hours=7))]), 7.0),
      "overlapping ranges merge")
check(close(covered_hours([(t, t + timedelta(hours=1)), (t + timedelta(hours=2), t + timedelta(hours=3))]), 2.0),
      "separate ranges add up")
check(covered_hours([]) == 0, "no sleep is 0 hours")

# Prior model behaviour
m = Model()
check(level(m.probability([0, 0, 0, 0])) == "Low", "all normal is Low")
check(close(m.probability([0, 0, 0, 0]), sigmoid(-1)), "all normal is about 27%")
check(level(m.probability([1, 2, 1, 1])) == "High", "clearly stressed signals are High")
check(level(m.probability([0, 1, 0, 0])) == "Moderate", "HRV 1 SD low alone is Moderate")
check(level(m.probability([-1, -1, -1, -1])) == "Low", "better than normal is Low")

# Missing features don't move their weight (only the small pull back to the prior)
m = Model()
m.learn([0, 2, 0, 0], 1.0)
check(m.w[0] == PRIOR_W[0] and m.w[2] == PRIOR_W[2] and m.w[1] > PRIOR_W[1], "only used features learn")

# Changing an answer for the same reading replaces it (StressEstimator.learn)
m = Model()
reading = [1, 1, 0, 0]
before = m.copy()
m.learn(reading, TARGETS["Overwhelmed"])
m = before.copy()                       # same reading, new answer
m.learn(reading, TARGETS["Calm"])
fresh = Model()
fresh.learn(reading, TARGETS["Calm"])
check(m.w == fresh.w and m.n == 1, "a changed answer replaces the old one")

# Does it personalise? A simulated person whose stress shows in heart rate, not in sleep.


def simulated_day(rng):
    stressed = rng.random() < 0.35
    s = 1.0 if stressed else 0.0
    x = [clamp(rng.gauss(1.6 * s, 1)),   # heart rate: strong sign for this person
         clamp(rng.gauss(0.5 * s, 1)),   # HRV: weak sign
         clamp(rng.gauss(0.0, 1)),       # sleep: no link at all
         clamp(rng.gauss(0.4 * s, 1))]   # resting heart rate: weak sign
    if rng.random() < 0.1:               # people sometimes answer "wrong"
        stressed = not stressed
    answer = rng.choice(["Tense", "Anxious", "Overwhelmed"] if stressed else ["Calm", "Okay"])
    return x, s, answer


def answer_loss(model, days):
    """Cross-entropy against the answers: what the model is trained to predict."""
    loss = 0.0
    for x, _, answer in days:
        p, t = min(max(model.probability(x), 1e-9), 1 - 1e-9), TARGETS[answer]
        loss -= t * math.log(p) + (1 - t) * math.log(1 - p)
    return loss / len(days)


def ranking(model, days):
    """Chance that a truly stressed moment scores higher than a calm one (AUC)."""
    stressed = [model.probability(x) for x, s, _ in days if s == 1.0]
    calm = [model.probability(x) for x, s, _ in days if s == 0.0]
    wins = sum((a > b) + 0.5 * (a == b) for a in stressed for b in calm)
    return wins / (len(stressed) * len(calm))


def best_fit(days, steps=300):
    """The best weights for this person, by batch gradient descent with no prior."""
    w, b = [0.0] * 4, 0.0
    for _ in range(steps):
        gw, gb = [0.0] * 4, 0.0
        for x, _, answer in days:
            error = TARGETS[answer] - sigmoid(b + sum(wi * xi for wi, xi in zip(w, x)))
            gw = [g + error * xi for g, xi in zip(gw, x)]
            gb += error
        w = [wi + 2 * g / len(days) for wi, g in zip(w, gw)]
        b += 2 * gb / len(days)
    return w


def distance(a, b):
    return math.sqrt(sum((x - y) ** 2 for x, y in zip(a, b)))


fit_rng = random.Random(100)
best = best_fit([simulated_day(fit_rng) for _ in range(4000)])
print("Best possible weights for this person:", [round(w, 2) for w in best])
print("Starting (prior) weights:             ", PRIOR_W)
print(f"\n{'seed':>4} {'check-ins':>9} {'answer loss':>11} {'ranking':>8} {'gap to best':>11}  weights")
for seed in range(5):
    rng = random.Random(seed)
    test_days = [simulated_day(rng) for _ in range(800)]
    model = Model()
    start = (answer_loss(model, test_days), ranking(model, test_days), distance(model.w, best))
    print(f"{seed:>4} {0:>9} {start[0]:11.3f} {start[1]:8.1%} {start[2]:11.2f}")
    for day in range(1, 121):
        x, _, answer = simulated_day(rng)
        model.learn(x, TARGETS[answer])
        if day in (30, 120):
            now = (answer_loss(model, test_days), ranking(model, test_days), distance(model.w, best))
            print(f"{seed:>4} {day:>9} {now[0]:11.3f} {now[1]:8.1%} {now[2]:11.2f}  "
                  f"{[round(w, 2) for w in model.w]}")
    check(now[0] < start[0], f"seed {seed}: predicts the answers better after learning")
    check(now[1] > start[1], f"seed {seed}: ranks stressed moments better after learning")
    check(now[2] < start[2], f"seed {seed}: weights move toward this person's best fit")
    check(model.w[2] < PRIOR_W[2], f"seed {seed}: sleep, which doesn't matter for this person, loses weight")

# Nonsense answers can't wreck it
rng = random.Random(42)
m = Model()
for _ in range(500):
    m.learn([clamp(rng.gauss(0, 2)) for _ in range(4)], rng.choice(list(TARGETS.values())))
check(all(abs(w) < 3 for w in m.w) and abs(m.b) < 3, "weights stay bounded with random answers")

print(f"\nAll {checks} checks passed.")
