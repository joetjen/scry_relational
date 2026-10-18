# Changelog

## [Unreleased]

### Changed

- Licensed under the Apache License 2.0 (`Apache-2.0`); it was MIT.

### Added

- Initial project scaffold: `mix.exs` (app `:scry_relational`, `{:scry_core, path: "../scry_core"}` a real, unscoped dependency until `scry_core` is published to Hex), `.credo.exs`/`.formatter.exs`/`.tool-versions`, `AGENTS.md`/`CLAUDE.md`.
- `Scry.Relational.parse/1` -- a direct, permanent delegation to `Scry.Core.parse/1`. `relational` is a degenerate kind ("`relational` and `olap` are core-only kinds today -- no grammar-contributing variant"), confirmed against `scry_core` itself, which already hardcodes `@degenerate_kinds ["relational", "olap"]` in its own `Scry.Core.TypeCheck` -- `type Foo: relational` type-checks correctly with zero code from this package. What this package adds instead: the canonical dependency name a relational application declares (`{:scry_relational, "~> 0.1"}`), and a `<Kind>.parse/1` entry point matching every other `scry_<kind>` package's own convention, so relational code reads the same way graph/time-series/document code does. No `Scry.Relational.Executor`/`.Actions`/`.Grammar` module exists -- there is nothing for any of them to do; use `Scry.Core.Executor.run/3,4` directly. `test/scry/relational_test.exs` (a `StreamData` property test asserting `parse/1 == Scry.Core.parse/1` for any input, plus concrete examples).
