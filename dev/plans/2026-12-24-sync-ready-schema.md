# Sync-ready schema (Phase 0 of #24) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every Konto, Kontostand, Vermögenswert and Fixposten gets a stable `syncId` and an `updatedAt`, and deletions leave a Tombstone, so a later device sync (#24, Phase 2) can merge two copies of the data. Nothing visible changes for users.

**Architecture:** Additive fields on the four models, a `tombstones` list on `AppSchema`, `currentSchemaVersion` 1 → 2. The existing forward-migration path in `AppStore.ensureInitialized()` (pre-migrate backup, then immediate persist) carries the migration: `fromJson` backfills missing values, the immediate persist makes the generated `syncId`s permanent. Pure helpers (UUID, validation, uniqueness, pruning) live in a new executable-spec module.

**Tech Stack:** Dart/Flutter, `dart:math` `Random.secure()` for UUID v4 (no new dependency), own Gherkin runner.

**Spec:** GitHub issue #24, section "4. Phase 0: Datenmodell bereit für den Abgleich".

## Global Constraints

- Local `int` ids, `AppState`, the views and the CSV export stay unchanged. Sync metadata is persistence-only.
- `syncId` = lowercase UUID v4 string, `^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$`.
- Tombstone entities: exactly `account`, `balance`, `asset`, `subscription`.
- `kTombstoneRetentionDays = 730` in `lib/constants.dart`.
- `currentSchemaVersion = 2`. Do NOT edit `test/fixtures/backup_v1.json`. Add `backup_v2.json` instead.
- All timestamps written by `AppStore` come from its injected `_clock()`, never `DateTime.now()` directly.
- Envelope `v` stays 1 (the change is inside the encrypted payload).
- Every mutation keeps the existing rollback-on-failed-persist pattern, now including tombstones.
- Comments: English, tagged or single line (`dev/ai/code-style.md`). `flutter analyze` and `flutter test` clean after every task.

## Review Focus

1. **A v1 file opened twice keeps the same `syncId`s.** If the migration persist is skipped, every launch generates new ids and a later sync duplicates everything. Test in Task 3.
2. **Correcting a Kontostand (upsert on an existing month) keeps its `syncId`.** `upsertBalance` builds a new `Balance`, so it is easy to drop. Test in Task 4.
3. **A hand-written backup with junk or duplicate `syncId`s** (`"abc"`, 10 000 chars, the same UUID twice) imports with valid, unique ids and does not abort. Tests in Task 1 (pure) and Task 5 (import).
4. **A failed persist during a delete** leaves neither the record missing nor a stray Tombstone. Test in Task 4.
5. **An old v1 backup still imports** and gets ids. Existing `backup_v1.json` golden test must stay green unchanged. Checked in Task 5.

---

### Task 1: Pure sync-metadata module + Tombstone model

**Files:**
- Create: `lib/data/sync_metadata.dart`
- Create: `lib/models/tombstone.dart`
- Modify: `lib/constants.dart` (add `kTombstoneRetentionDays`)
- Create: `gherkin/executable/sync_metadata.feature`
- Create: `test/bdd/sync_metadata_bdd_test.dart`
- Modify: `dev/ai/testing.md` (feature table row), `dev/ai/structure.md` (new files)

**Interfaces:**
- Produces:
  - `class Tombstone { final String entity; final String syncId; final DateTime deletedAt; Tombstone.fromJson(Map<String,dynamic>); Map<String,dynamic> toJson(); }` keys `entity`, `syncId`, `deletedAt` (ISO-8601).
  - `const Set<String> kSyncEntities = {'account','balance','asset','subscription'};`
  - `String newSyncId([Random? random])` (defaults to `Random.secure()`).
  - `bool isValidSyncId(Object? raw)`.
  - `String syncIdOrNew(Object? raw)` → `raw` if valid, else `newSyncId()`.
  - `List<Tombstone> parseTombstones(Object? raw)` → skips entries with unknown entity, invalid syncId, or unparseable `deletedAt`.
  - `List<Tombstone> pruneTombstones(List<Tombstone> t, DateTime now)` → drops those with `deletedAt` older than `kTombstoneRetentionDays`.
  - `List<String> uniqueSyncIds(List<String> ids)` → same length/order, every later duplicate replaced by `newSyncId()`.

- [ ] **Step 1: Write the feature** `gherkin/executable/sync_metadata.feature` (headers `# Source:`, `# Implementation: lib/data/sync_metadata.dart`, `# Executable:`; tags `@executable @persistence`) with scenarios:
  - A generated sync id is a valid UUID v4 (100 generated ids are valid and distinct).
  - `"abc"`, `""`, a 10 000-char string, an uppercase UUID and the number `42` are not valid sync ids.
  - A valid sync id is kept by `syncIdOrNew`; an invalid one is replaced by a valid one.
  - A Tombstone with entity `"konto"` / an invalid syncId / `deletedAt` `"gestern"` is skipped.
  - A Tombstone deleted 731 days before now is pruned; one deleted 729 days before now is kept.
  - Ids `[A, B, A]` become three distinct valid ids, the first two unchanged.
- [ ] **Step 2: Write `test/bdd/sync_metadata_bdd_test.dart`** with `// Gherkin:` header and one `s.step(...)` per step pattern.
- [ ] **Step 3: Run** `flutter test test/bdd/sync_metadata_bdd_test.dart` → FAIL (module missing).
- [ ] **Step 4: Implement** `lib/models/tombstone.dart`, `lib/data/sync_metadata.dart`, `kTombstoneRetentionDays = 730`. UUID v4: 16 random bytes, set `b[6] = (b[6] & 0x0f) | 0x40`, `b[8] = (b[8] & 0x3f) | 0x80`, hex with dashes 8-4-4-4-12.
- [ ] **Step 5: Run** the BDD test → PASS; `flutter test test/gherkin_sync_test.dart` → PASS (after adding the table row in `testing.md` and the files in `structure.md`).
- [ ] **Step 6: Commit** `✨ Add sync-id and Tombstone helpers for the sync-ready schema`

### Task 2: `syncId` and `updatedAt` on the four models

**Files:**
- Modify: `lib/models/account.dart`, `balance.dart`, `asset.dart`, `subscription.dart`
- Modify (constructor call sites): `lib/data/app_store.dart` (4 creations, temporary `newSyncId()` / `_clock()` values so it compiles; real semantics in Task 4), `test/csv_export_test.dart`, `test/bdd/import_validation_bdd_test.dart`, any other test the analyzer flags
- Test: `test/app_schema_test.dart`
- Modify: `dev/ai/state-and-models.md` (model table)

**Interfaces:**
- Consumes: `syncIdOrNew`, `newSyncId` (Task 1).
- Produces: on every model `final String syncId; final DateTime updatedAt;` as **required** constructor params; `copyWith(..., DateTime? updatedAt)` keeps `syncId` always. `fromJson`: `syncId: syncIdOrNew(json['syncId'])`, `updatedAt: tryParse(json['updatedAt']) ?? createdAt` (Balance: `?? enteredAt`). `toJson()` and `Account.toExportJson()` emit both.

- [ ] **Step 1: Write failing tests** in `test/app_schema_test.dart`:
  - `model without syncId gets a valid one and updatedAt = createdAt` (each of the four; Balance uses `enteredAt`).
  - `model with valid syncId and updatedAt round-trips through toJson/fromJson unchanged`.
  - `copyWith keeps syncId and takes the given updatedAt`.
  - `Account.toExportJson contains syncId and updatedAt but still no color`.
- [ ] **Step 2: Run** `flutter test test/app_schema_test.dart` → FAIL.
- [ ] **Step 3: Implement** the fields and fix all call sites until `flutter analyze` is clean.
- [ ] **Step 4: Run** `flutter test` → all PASS.
- [ ] **Step 5: Commit** `✨ Give every record a sync id and an update time`

### Task 3: Tombstones on `AppSchema`, schema version 2, migration and pruning on load

**Files:**
- Modify: `lib/data/app_schema.dart`, `lib/data/app_store.dart` (`ensureInitialized`)
- Test: `test/app_schema_test.dart`, `test/app_store_encryption_test.dart`
- Modify: `gherkin/data_security.feature`, `dev/ai/persistence.md`

**Interfaces:**
- Consumes: `Tombstone`, `parseTombstones`, `pruneTombstones`, `uniqueSyncIds` (Task 1).
- Produces: `AppSchema.tombstones` (`List<Tombstone>`, default `[]`), persisted top-level as `"tombstones"`, included in `toExportJson()`. `currentSchemaVersion = 2`. `fromDynamic` makes `syncId`s unique per list via `uniqueSyncIds` (rebuild affected records with `copyWith`-equivalent; add a private `withSyncId` helper per model if needed).

- [ ] **Step 1: Gherkin first.** In `gherkin/data_security.feature` add scenarios: "Eine Datei aus Schema 1 bekommt beim ersten Start dauerhafte Sync-IDs" (pre-migrate backup exists, ids identical after a second start) and "Gelöschte Einträge werden 2 Jahre als Tombstone gemerkt".
- [ ] **Step 2: Write failing tests:**
  - `app_schema_test`: `tombstones round-trip`, `invalid tombstones are skipped on parse`, `duplicate syncIds in a file are made unique`.
  - `app_store_encryption_test`: `a v1 data file migrates to v2 with stable syncIds across two starts` (write a v1 envelope, init store A, read ids, init store B on the same dir, ids equal, `pre-migrate-backup-*` exists, `schemaVersion` on disk is 2).
  - `app_store_encryption_test`: `tombstones older than kTombstoneRetentionDays are dropped on load` (inject `clock`).
  - Existing newer-version quarantine test still passes with `currentSchemaVersion + 1`.
- [ ] **Step 3: Run** both test files → FAIL.
- [ ] **Step 4: Implement.** Bump version; pruning runs in `ensureInitialized()` after `_data = validated` using `_clock()`, in memory only (written on the next persist; the load path stays byte-faithful). The existing `needsMigration` persist makes the backfilled ids permanent; no new migration code beyond that.
- [ ] **Step 5: Run** `flutter test` → all PASS.
- [ ] **Step 6: Docs.** `persistence.md`: new subsection "Sync metadata (schema 2)" (fields, why `int` ids stay, tombstone retention, why the version bump: an older build must quarantine instead of silently dropping sync metadata). Update the schema-guard paragraph's version references.
- [ ] **Step 7: Commit** `✨ Schema 2: Tombstones and migration to permanent sync ids`

### Task 4: `AppStore` mutations stamp `updatedAt`, keep `syncId`, record Tombstones

**Files:**
- Modify: `lib/data/app_store.dart` (add/update/archive/restore/upsert/delete for all four entities, `resetAll`)
- Test: `test/app_store_ops_test.dart`
- Modify: `gherkin/balances_entries.feature`, `gherkin/assets.feature`, `gherkin/subscriptions.feature` (one comment-level note each is not enough: add a scenario "Löschen merkt sich einen Tombstone" in assets and subscriptions, "Korrigieren behält die Sync-ID" in balances_entries)

**Interfaces:**
- Consumes: `newSyncId`, `Tombstone` (Task 1), model fields (Task 2), `AppSchema.tombstones` (Task 3).
- Produces: `List<Tombstone> get tombstones` on `AppStore` (read-only copy, for tests and Phase 2).

- [ ] **Step 1: Write failing tests** in `test/app_store_ops_test.dart` (store with injected `clock`):
  - `add* sets a new valid syncId and updatedAt = clock` (four entities).
  - `update*/archive/restore set updatedAt = clock and keep syncId`.
  - `upsertBalance on an existing month keeps syncId and bumps updatedAt`.
  - `updateBalance keeps syncId and bumps updatedAt`.
  - `deleteBalance/deleteAsset/deleteSubscription add one Tombstone with entity, syncId and deletedAt = clock`.
  - `delete of an unknown id adds no Tombstone`.
  - `failed persist on delete restores the record and removes the Tombstone` (no hook exists yet: init a disk-backed store in a temp dir, then `chmod 500` the dir so the temp-file write throws; `skip` on Windows; restore permissions in `tearDown`).
  - `resetAll clears tombstones`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Replace the temporary values from Task 2.
- [ ] **Step 4: Run** `flutter test` → all PASS.
- [ ] **Step 5: Commit** `✨ Track update times and deletions for later sync`

### Task 5: Import and export carry the sync metadata

**Files:**
- Modify: `lib/data/app_store.dart` (`importAllData`), `lib/data/import_validation.dart` only if needed
- Create: `test/fixtures/backup_v2.json`
- Test: `test/backup_hardening_test.dart`, `test/app_store_ops_test.dart`
- Modify: `gherkin/backup_restore.feature`, `dev/ai/persistence.md` (import paragraph), `templates/import-template.json` only if it documents every field (fields stay optional there)

**Interfaces:**
- Consumes: everything above.
- Produces: nothing new.

- [ ] **Step 1: Gherkin first** in `backup_restore.feature`: "Ein Backup ohne Sync-IDs (Schema 1) wird importiert und bekommt neue", "Ungültige oder doppelte Sync-IDs im Backup werden ersetzt, der Import läuft weiter", "Tombstones aus dem Backup werden übernommen".
- [ ] **Step 2: Write failing tests:**
  - `backup_hardening_test`: `the frozen v2 backup fixture loads with syncIds, updatedAt and tombstones intact` (new fixture, same data as v1 plus metadata and one tombstone). The v1 golden test stays **unchanged** and green.
  - `app_store_ops_test`: `export → import round-trip keeps every syncId, updatedAt and tombstone`.
  - `app_store_ops_test`: `import with syncId "abc" and a duplicated UUID yields valid unique ids for all records`.
  - `app_store_ops_test`: `import replaces tombstones and skips invalid ones`; failed persist restores the previous tombstones.
- [ ] **Step 3: Run** → FAIL.
- [ ] **Step 4: Implement.** In `importAllData`: `parseTombstones(imported['tombstones'])`, `uniqueSyncIds` per list after `dropInvalidImportEntries`, assign `data.tombstones`, add it to the rollback set.
- [ ] **Step 5: Run** `flutter analyze && flutter test` → clean, all PASS.
- [ ] **Step 6: Commit** `✨ Keep sync ids and Tombstones through backup and restore`

### Task 6: Final verification

- [ ] `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test` all clean.
- [ ] `grep -rn "DateTime.now()" lib/data/app_store.dart` shows no new occurrence from this branch.
- [ ] Docs check: `state-and-models.md`, `persistence.md`, `structure.md`, `testing.md` and the touched `.feature` files describe what the code does. Update issue #24 checklist (Phase 0 done on branch).
