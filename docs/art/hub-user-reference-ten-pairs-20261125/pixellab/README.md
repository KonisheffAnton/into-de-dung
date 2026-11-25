# PixelLab concepts

Ten single-screen PixelLab Pro proposals were generated from the exact prompts
in `../briefs.json`. Each request included the one user-provided reference
`../reference/user-original.png` (SHA-256
`bd29a730fddf4dbbcbdeb8eede45fa3c6159e07a38caa282a1fdefb26ab61262`) with its
briefed usage description. The provider returned ten unique jobs and PNGs at
688×384; recorded usage is 25 generations each, 250 total. Sanitized request and
job receipts are in `receipts/`; `receipts/manifest.json` records hashes and
validation evidence. Raw provider payloads and Base64 requests remain in the
ignored `test_reports/hub-user-reference-ten-pairs-20261125/pixel-raw/` folder.

## Visual review

All ten results are complete hub expedition screens rather than a 2×2 collage.
The four navigation tabs, squad area, supplies/inventory areas, expedition goal,
and “В путь” action are recognizable. The four-hero presentation matches the
historical reference mockup intentionally; it is not a statement about the
current runtime roster. The palettes and frame treatments vary, while several
backgrounds also shift to forests, snow, caves, ruins, or desert.

- R01, R02, R04, R05, R06, and R07 keep the reference-like left-side cards and
  right-side goal panel. Their small Russian labels are mostly recognizable,
  though fine text and some icon details are imperfect at 688×384.
- R03 uses a snowy expedition scene and retains the main panels and labels.
- R05 changes the lower-left “Инвентарь (кратко)” heading to “Материалы
  (кратко)”.
- R08 adds a detached portrait above the four squad cards, creating an extra
  apparent party slot.
- R09 uses a swamp/ruin backdrop; key navigation and expedition controls remain
  visible.
- R10 moves the squad and supplies/inventory into a bottom strip. This is a
  stronger layout deviation from the reference, while all four navigation tabs
  and the expedition panel remain visible.

Across the set, small descriptive text and some tiny icons are not dependable
for production use. These are visual proposals only; no runtime assets or
screens were changed.
