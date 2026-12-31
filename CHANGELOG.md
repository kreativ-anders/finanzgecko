# Changelog

## v1.13.0 - 2026-12-31

- 🔖 Version 1.13.0+28 (30e463e)
- ⬆️ Import Material widgets from material_ui instead of the SDK (#36) (32f79f1)
- 🍱 Add the new FinanzGecko logo to app, icons and website (#23) (297169f)
- ⬆️ Update fl_chart, http and provider, hold window_manager (#32) (bf294b3)
- Bump flutter_local_notifications from 22.3.3 to 23.2.0 (#29) (ec4d0d1)
- Bump flutter_secure_storage from 10.3.4 to 11.2.0 (#30) (7928ee3)
- Bump the github-actions group with 4 updates (#27) (14eba5f)
- 🩹 Fix rechtzeitig scan findings (#26) (b346479)
- 👷 Add weekly rechtzeitig scan (#25) (867f703)
- 🔒 Show names in Linux notifications as written (#22) (ff3726b)
- 🔒 Pin wingetcreate to a release and check its SHA-256 (#21) (9f47236)
- 📝 Clarify manual entry, source licence and backups on the website (0711922)
- 💚 Pin winget installer to x64/machine in wingetcreate update (fe55151)
- 📝 Changelog für v1.12.0 (72dfd5c)


## v1.12.0 - 2026-10-31

- 🔖 Version 1.12.0+27 (add007c)
- 💄 Make mobile site header sticky with swipeable nav (b34131a)
- 📝 Document website header scroll behavior (d5daf1c)
- ✅ Add headless website screenshot generator (1883337)
- ✨ Add theme toggle to the website (30e61a7)
- 📌 Refresh dependencies and drop Cupertino icons (a497f1e)
- ✨ Persist Dashboard view settings in data file (4ecba95)
- 💄 Keep Konto cards equally tall without a previous month (92c2fb2)
- 🚸 Add shared AccountLabel for Konto identity (17493a7)
- 🔒️ Publish security.txt on GitHub Pages (fb39ea8)
- 📝 Changelog für v1.11.1 (6897ecb)


## v1.11.1 - 2026-10-03

- 🔖 Version 1.11.1+26 (12d07ca)
- 👷 Prefer diskutil image for macOS DMG builds (de393dd)
- 🔒️ Harden backup/import and release workflow (3021ff3)
- 🔖 Refactor release and winget packaging (55da44a)
- 🔍️ Add Seobility verification file (9136295)
- 🐛 Parse macOS sandbox paths with posix semantics (e840d7a)
- 📌 Re-render the winget manifest snapshot for 1.11.0 (f45e749)
- 🐛 Derive winget ReleaseDate from the release, not today (486ae19)
- ✅ Add import test for invalid backup envelope (4316ee3)
- 📝 Prune old reset/import snapshot backups (78c6e90)
- ♿️ Simplify foreign-data warning screen (f82992c)
- 🦖 Separate macOS App Store data file path (50dfd1d)
- 📝 Changelog für v1.11.0 (bb64e9e)


## v1.11.0 - 2026-08-31

- 🔖 Version 1.11.0+24 (3304887)
- 🚸 Add in-field arithmetic, Enter-to-submit, list ordering (28b85e3)
- 📝 Changelog für v1.10.2 (2637c02)


## v1.10.2 - 2026-08-30

- 🔖 Version 1.10.2+23 (12cf04b)
- 🐛 Fix App Store pkg file permission validation (58d4c1a)
- 🧑‍💻 Fix MAS build: entitlements, env file, checks (468748e)
- 📝 Changelog für v1.10.1 (7213df9)


## v1.10.1 - 2026-08-30

- 🔖 Version 1.10.1+22 (340b242)
- 🚸 Fix macOS file manager actions in Settings (4d83f10)
- 🔒️ Harden Mac App Store channel behavior (2bab7bb)
- 📝 Changelog für v1.10.0 (2fd6e1c)


## v1.10.0 - 2026-08-30

- 🔖 Version 1.10.0+20 (fd3ed5b)
- Feature/native implementations (#17) (768f754)
- 👷 Bundle VC++ runtime DLLs with the Windows installer (b2d23d1)
- 📌 Regenerate pubspec.lock dependencies (c9fa296)
- 📝 Add bilingual privacy policy pages and checks (59ffb8d)
- 🧑‍💻 Translate AI specs and Gherkin docs to English (490434c)
- 🧑‍💻 Relax winget failures and English release text (3d8a163)
- 🧐 Export CSV as 4 domain-specific tables (c75e5f0)
- 📝 Changelog für v1.9.0 (4f76156)


## v1.9.0 - 2026-08-16

- 🔖 Version 1.9.0+19 (3aa2b0d)
- ⬆️  Raise macOS minimum to 12 and document policy (ee28df9)
- 🐛 Add missing Flutter and typed_data imports (9e550e2)
- 🦖 Harden update/download paths and sync docs (9375728)
- 🚧 Tighten ROADMAP copy (c0070f5)
- 👷 Add winget packaging and release automation (b5de4db)
- 📝 Changelog für v1.8.0 (9c0dba7)


## v1.8.0 - 2026-08-14

- 🔖 Version 1.8.0+18 (7665434)
- 🚧 Update roadmap for sandboxed macOS release (d0b1408)
- 🔖 Add docs consistency guard and App Store copy (41ac1a9)
- 👷 Sign copied macOS app bundle for DMG build (ca933fc)
- 📝 Clarify updater and signing limitations (7c20d29)
- 🤖 Add AI tool repo pointers (f021497)
- 👷 Add macOS sandbox migration and MAS build (5ab944d)
- 📝 Clarify update behavior in README (c6d31d6)
- 📝 Changelog für v1.7.0 (e409761)


## v1.7.0 - 2026-08-12

- 🔖 Version 1.7.0+17 (2ff5399)
- 🔖 Update signed-build docs and a11y contrast (56c001b)
- 🔒️ Add in-app verified download for updates (e1753d8)
- 🩺 Add SHA256 checksums to releases (a5855d0)
- 🚧 Update roadmap for checksums (4a2cc2f)
- 🚧 Clarify signed-release roadmap (4667c1a)
- 🚧 Mark macOS signing & notarization complete (7f59509)
- 🚸 Add backup hint on download page, fix macOS desc (ee10ab6)
- 🔐 Wire up macOS signing in release job (8132ad4)
- 💄 Refine corporate design docs (391c056)
- 👷 Extract macOS DMG build script (5739da1)
- 📝 Extract corporate design into its own spec (b4be53b)
- 🚧 Update ROADMAP: macOS signing & notarization steps (b0298f0)
- 👷 Switch macOS releases to DMG (dc80dc7)
- 🔍️ Improve site SEO and harden rate cache (3602a8f)
- ♿️ Harden rate checks and doc contrast (1c86363)
- 🦖 Clarify backup reminder wording (ce4f601)
- 💄 Move notifications above security (4f48a38)
- 🔒️ Add encrypted backup and key identity (b7ddde1)
- 🐛 Improve rate lookup error diagnostics (2fea876)
- 💄 Add mobile breakpoint rules for all sections (b887b5c)
- 🔒️ Gate exchange-rate lookups by consent (d6f77c7)
- 🚸 Focus account entries from dashboard cards (01cd901)
- 🐛 Fix WCAG contrast for website borders on light theme (bc8a401)
- 📝 Document splash timing contract #11 (81735a9)
- 🐛 Update Pirsch Analytics code across all pages (5072bb2)
- 📝 Changelog für v1.6.1 (e2f738a)


## v1.6.1 - 2026-08-05

- 🔖 Version 1.6.1+16 (a29a25c)
- 🚸 Add 404 page and client-side asset resolution on download page (f871a97)
- 📈 Move site to finanzgecko.app (2a7986d)
- Create CNAME (7f55cab)
- feat: add Pirsch analytics to website (22412e3)
- Initial plan (cf914b4)
- 💬 Add second testimonial, activate Stripe link (21a73d1)
- 📝 Changelog für v1.6.0 (d26061d)


## v1.6.0 - 2026-08-01

- 🔖 Version 1.6.0+15 (39c9a10)
- 📝 Add Haushaltsbuch FAQ to homepage (c60c9c0)
- 💬 Harmonize German UI labels in views (34256bd)
- 💄 Add light/dark screenshot pairs for docs website (4414593)
- 🔍️ Improve docs SEO and UI accessibility (a2f1ab8)
- 💬 Add testimonial section and GitHub star badge (0e8e0da)
- 📝 Changelog für v1.5.3 (311b600)


## v1.5.3 - 2026-07-24

- 🔖 Version 1.5.3+14 (622c7a3)
- 💳 Add Stripe thank-you page and support CTA (96e7490)
- 💄 Refine hero tag groups on landing page (3de26ce)
- 📝 Clarify desktop-only platform rationale (0ceddf3)
- 🔒️ Harden CSV export against formula injection (12cb212)
- 💚 Fix macOS RunnerTests bundle identifier (69ee36d)
- 📝 Changelog für v1.5.2 (c3ffdb5)


## v1.5.2 - 2026-07-22

- 🔖 Version 1.5.2+13 (074577a)
- 📝 Expand known banks and sync docs/FAQ (9a92226)
- 📝 Document AI spec-first development workflow (610d08a)
- 📝 Changelog für v1.5.1 (4c5df60)


## v1.5.1 - 2026-07-20

- 🔖 Version 1.5.1+12 (064056d)
- 💚 fix CI build (d980619)
- 📝 Changelog für v1.5.0 (eda50e0)


## v1.5.0 - 2026-07-20

- 🔖 Version 1.5.0+11 (570f98c)
- ♿️ Improve WCAG contrast for UI text colors (9353190)
- 📝 Add FAQ: no automatic bank import (2b4ad3e)
- 💄 Show AlertDialog for available updates (691d47f)
- 📦️ Add manual GitHub update check in settings (471b49f)
- 📝 Changelog für v1.4.0 (89121a9)


## v1.4.0 - 2026-07-20

- 🔖 Version 1.4.0+10 (53ad083)
- 💄 Add light/dark/system theme + smarter backup reminder (5aa7344)
- 📝 Translate docs to English and clarify upgrades (d666803)
- 📝 Clarify website naming and release docs (167855b)
- 📝 Split developer docs out of README (0e758a4)
- 📝 Changelog für v1.3.3 (7396c54)


## v1.3.3 - 2026-07-20

- 🔖 Version 1.3.3+9 (4c336ce)
- 📝 Add LICENSE, download page, alias release assets (0f2e441)
- 🐛 Version release artifact names in CI (5d9feb5)
- 📝 Changelog für v1.3.2 (a167893)


## v1.3.2 - 2026-07-19

- 🔖 Version 1.3.2+8 (70be6e0)
- 🐛 Document Windows taskbar icon fix (fc9fdc9)
- 📝 Changelog für v1.3.1 (b5d8e86)


## v1.3.1 - 2026-07-19

- 🔖 Version 1.3.1+7 (250c22b)
- 🐛 Build Windows ICO in custom icon pipeline (1c758f4)
- 📝 Changelog für v1.3.0 (296dc44)


## v1.3.0 - 2026-07-19

- 🔖 Version 1.3.0+6 (fea3328)
- 📝 Revamp docs with screenshots and OG metadata (97acb4b)
- ✈️ Add diagnostics help section in settings (f28e8b3)
- ✏️ Clarify platform-specific update workflow (5c5c907)
- 📝 Changelog für v1.2.1 (e6da36c)


## v1.2.1 - 2026-07-19

- 🔖 Version 1.2.1+5 (6d8a07c)
- 🐛 Limit Windows installer to German (3797580)
- 📝 Changelog für v1.2.0 (ef69319)


## v1.2.0 - 2026-07-19

- 🔖 Version 1.2.0+4 (928bdf1)
- 👷 Pakete statt rohe Bundles als Release-Artefakte (5620039)
- ✅ Add v1 backup fixture for compatibility tests (6922c6c)
- 🔒️ Guard schema versions during startup load (6808fdd)

