# Mobile brand assets and attribution

## Approved source

The mobile identity follows the Helping Hands brand kit introduced in the
merged [PR #212](https://github.com/Bola-j/Helping-Hands/pull/212), commit
`434348aad7f700145cd03d1bc90f863ddc7a1f4d`. The design gate issue #209 is
closed, and Bola approved the brand-alignment review in
[PR #213](https://github.com/Bola-j/Helping-Hands/pull/213). The project owner
also confirmed approval of #209 and #212 directly to the mobile contributor.

The canonical kit is [`docs/references/helping-hands-brand-kit/brand-identity.md`](../../docs/references/helping-hands-brand-kit/brand-identity.md), the source for the mark, palette, type roles,
English brand name, and identity guardrails. This app keeps the product
beneficiary-only and uses the mark in its Welcome, launcher, and launch-screen
surfaces.

## Custom identity assets

- `assets/brand/helping-hands-mark.png` is the approved standalone mark from
  the brand kit's `assets/helping-hands-mark.png`.
- `assets/brand/helping-hands-mark.svg` and
  `assets/brand/helping-hands-logo.svg` are the corresponding source wrappers
  from the same kit. Their embedded PNG reference is retained as supplied;
  Flutter UI uses the PNG asset directly.
- `assets/icons/helping-hands.svg` is the older Phase 1 Figma glyph. It is no
  longer loaded as the product brand mark; it remains in the asset folder to
  preserve existing project material.
- Android and iOS launcher images are rasterized from the approved mark on the
  kit's cream background, preserving its proportions and colors.

The brand kit does not publish a separate open-source license for its custom
logo or mark, and the repository has no general license granting reuse outside
this project. Bola's approval authorizes use in this Helping Hands project;
this note does not grant or claim broader reuse rights.

## Font licenses

- Manrope is included under the SIL Open Font License 1.1; see
  `assets/fonts/Manrope-OFL.txt` and the
  [upstream Google Fonts license](https://github.com/google/fonts/blob/main/ofl/manrope/OFL.txt).
- DM Sans is included under the SIL Open Font License 1.1; see
  `assets/fonts/DM-Sans-OFL.txt` and the
  [upstream DM Fonts project](https://github.com/googlefonts/dm-fonts).
- Noto Sans Arabic is retained under its existing SIL Open Font License 1.1
  notice at `assets/fonts/NotoSansArabic-OFL.txt`.

## Interface tokens

`lib/core/theme/app_colors.dart` centralizes the approved color tokens.
Primary controls and links use the approved darker persimmon state (`#A9432D`)
with white or cream surfaces because standard persimmon (`#C8563B`) yields
4.26:1 against white, below the 4.5:1 normal-text target. Ink on cream yields
13.58:1, muted text on cream 4.58:1, darker persimmon on white 5.86:1, and
danger text on white 6.32:1. Ochre and sage are decorative or status accents
and must be paired with text or icons, not used alone to communicate status.
