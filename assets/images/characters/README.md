# Pip asset provenance

`pip.png` is an original project-bound asset generated with the built-in image-generation tool, then converted from a flat chroma-key source to an alpha PNG with the Codex image skill's local background-removal helper. The generated source is retained as `pip_chroma_source.png` for provenance but is intentionally excluded from `pubspec.yaml`, so it is not bundled in the app.

Final generation prompt:

> Use case: stylized-concept. Asset type: original mobile-game mascot portrait used on home, tutorial, victory, and failure overlays. Create Pip, a tiny original floating seed creature with two leaf-shaped ears, a round warm cream seed body, tiny teal hands and feet, large kind dark eyes, and a small delighted smile. Pip must feel friendly to children and polished enough for a premium hybrid-casual puzzle game. Render one centered full-body character in a front three-quarter floating pose, polished soft 3D toy style with subtle clay texture, rounded proportions, soft studio key light, delicate rim highlight, warm cream/mint/teal/coral palette, and generous padding. Use a perfectly uniform `#ff00ff` chroma-key background. No cast shadow, floor, text, logo, watermark, copyrighted-character resemblance, harsh outlines, scary expression, extra limbs, or magenta within the character.

The original generated launcher master is stored at `assets/images/ui/app_icon_1024.png`. Its Android and iOS size variants are derived by `tool/generate_launcher_icons.py`.
