# Font assets

Hexa Bloom bundles these SIL Open Font License 1.1 fonts:

- `NotoSans-Regular.ttf` and `NotoSans-Bold.ttf` for Latin, Greek, and Cyrillic text.
- `NotoSansArabic-Regular.ttf` and `NotoSansArabic-Bold.ttf` for Arabic text.
- `NotoSansDevanagari-Variable.ttf` for Hindi/Devanagari text.

The Devanagari variable font was obtained from the official Google Fonts repository:

`https://github.com/google/fonts/tree/main/ofl/notosansdevanagari`

The license text is stored in `OFL.txt`. Japanese, Korean, Simplified Chinese, and Traditional Chinese intentionally use each mobile platform's region-aware system fallback. Bundling all four full Noto CJK families would add substantial binary size; project-owned CJK subsets can replace the system fallback after copy is frozen.
