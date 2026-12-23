# QuietByte Office: product names (decided 2026-12-21 by Faisal)

| Part | Name | Launcher | Generic name |
|---|---|---|---|
| Documents | **QuietByte Write** | quietbyte-write.desktop | Word Processor |
| Spreadsheets | **QuietByte Ledger** | quietbyte-ledger.desktop | Spreadsheet |
| Presentations | **QuietByte Deck** | quietbyte-deck.desktop | Presentation |
| PDF | **QuietByte Proof** | quietbyte-proof.desktop | PDF Editor |
| Mail | **QuietByte Post** (powered by Graphite Mail) | quietbyte-post.desktop | Email Client |

## Rules

- One app underneath, five launchers (the LibreOffice model). Separate windows or tabs per launcher: still to decide.
- Our own names and icons go on the launchers and on our own screens only. The ONLYOFFICE logos,
  notices and About credits inside the editors stay untouched (AGPL v3 section 7 additional terms).
  No marks of any other company.
- Graphite Mail stays a standalone app under its own name. Post is the suite's mail app on the same engine,
  and its About screen says "powered by Graphite Mail".
- Before the first public release: a quick trademark check of all five names in the office-software class.

## Icons

One family: same shape and style, one colour per app, one simple symbol each
(Write: pen, Ledger: grid, Deck: easel or stacked slides, Proof: page with a tick, Post: envelope).
Style reference: the Ferry icon in quietbytehq/ferry.

## Icons (added 2026-12-21)
Chosen set: rounded-square tiles, white symbols. Source SVGs in packaging/icons/scalable/.
Write blue (page + pen nib), Ledger green (grid), Deck light orange (slide + bar chart),
Proof red (page + tick), Post yellow (envelope). Installed to hicolor/scalable/apps.
PNG sizes and Windows .ico are generated at packaging time (TODO).

## Suite icon (added 2026-12-23)
QuietByte Office: a fan of five cards in the app colours (blue, green, orange, red, yellow) on a light tile,
with "QuietByte OFFICE" in Inter SemiBold converted to outlines (no font needed). At 64 px and below the plain
fan without text is used (packaging/icons/suite/quietbyte-office-small.svg). Files in packaging/icons/suite/.
Used by the QuietByte Office launcher (start screen). Inter is SIL Open Font License 1.1.
