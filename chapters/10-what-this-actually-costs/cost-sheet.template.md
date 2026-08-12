<!-- chapters/10/cost-sheet.template.md - Chapter 10's deliverable. Five rows. Copy it into
     the vault and re-run it monthly; Chapter 12's calendar has a row for it.
     Every value is blank because every value is yours. The book prints its own sheet and
     says of it, "not a prediction for yours."
     Not business or financial advice. See DISCLAIMER.md at the repo root. -->
## Vault cost, month ___

SPEND
  loop runs         ___ × $____         = $____
  ad-hoc queries    ___ × $____         = $____
  monthly spend                          = $____

TIME
  review            ___ min      (Ch5, your settled cadence)
  escalation        ___ min      (budget it even when it is zero)
  maintenance load                       = ___ min

RECOVERED
  findings corrected by the loop          ___
  hand-correction time avoided  ___ × ___ min = ___ min
  net time                      ___ − ___     = ___ min/month

PAYBACK
  setup cost        ___ hours (Ch2-Ch8, one time)
  at ___ min/month → ___ × 60 / ___      = month ____

## Where each input comes from

| Input | Where |
|---|---|
| cost per run | `total_cost_usd` on a real run, Chapter 10 |
| runs per month | your schedule |
| review minutes | Chapter 5's changelog, at the cadence you actually keep |
| hand-correction minutes per finding | Chapter 4, timed on a clock |
| setup hours | Chapters 2 to 8, once |

The arithmetic is the only thing this template supplies. Every number in it is an
observation you make, and a payback month computed from somebody else's inputs is a
number about their vault.

## If it does not pay back

Write that down too, and name which of the three levers you pulled: fire interval, sweep
width, index size. When the findings the loop catches cost less to fix by hand than the
time you spend reviewing them, it has not earned its keep, and the honest response is not
to run it more.
