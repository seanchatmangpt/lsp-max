# lsp-max

[![Rust Quality][build-badge]][build-url]
[![License][license-badge]][license-url]
[![Pinned nightly][rust-badge]][rust-url]

[build-badge]: https://github.com/seanchatmangpt/lsp-max/actions/workflows/rust-quality.yml/badge.svg
[build-url]: https://github.com/seanchatmangpt/lsp-max/actions/workflows/rust-quality.yml
[license-badge]: https://img.shields.io/badge/license-MIT%2FApache--2.0-blue
[license-url]: #license
[rust-badge]: https://img.shields.io/badge/rust-nightly--2026--04--15-orange
[rust-url]: https://www.rust-lang.org

`lsp-max` is a law-state LSP runtime: a Rust workspace whose root crate (`Cargo.toml` `[package] description`)
targets "max LSP 3.18 coverage, process-mining conformance, receipt-chain admission". Every LSP call is treated
as a state-transition attempt; valid transitions produce cryptographic receipts, invalid ones emit ANDON refusal
diagnostics. It is not an IDE helper. It is an admission controller for machine agent workflows.

## What is this?

`lsp-max` is a law-state runtime projected through LSP. It enforces invariants, maintains receipt chains, and
gates state transitions through formal predicates.

**Core features:**

- **Law enforcement:** receipt chains bind state transitions to evidence.
- **Conformance vectors:** three-axis tracking separates admitted, refused, and unknown states.
- **Multi-server composition:** `crates/lsp-max-compositor` fans out to child LSP servers and merges their
  diagnostics with tier-stratified routing (`crates/lsp-max-compositor/src/fanout.rs`, `servers_for_uri`).
- **Process mining:** DFG fitness and Declare constraint validation over LSP event logs.
- **Specification-driven protocol:** `lsp-max-protocol` carries the capability vector and protocol types.
- **Agent integration:** the `Hook` trait (`src/runtime/mesh_types.rs`, `Hook::trigger`) consumes `HookEvent`
  variants (`lsp-max-protocol/src/hooks.rs`: `StateTransition`, `DiagnosticEmitted`, `ReceiptEmitted`,
  `PolicyStateChanged`, and three more) and returns `MeshAction` values; implementations live in
  `src/runtime/mesh_hooks.rs` (for example `OcelProcessHook`, `ReceiptRoutingHook`).
- **Automated gates:** `.github/workflows/rust-quality.yml` runs the repository audit, pinned-toolchain checks,
  formatting, clippy, workspace tests, and a publish dry-run on pushes to and pull requests against `master`.

## Workspace layout

The root `Cargo.toml` `[workspace] members` lists the following crates (descriptions from each manifest):

| Crate | Path | Role |
| --- | --- | --- |
| `lsp-max` | `.` | LSP server abstraction for Tower plus the law-state runtime (`src/`) |
| `lsp-max-protocol` | `lsp-max-protocol` | Capability vector, diagnostics, and protocol types |
| `lsp-max-macros` | `lsp-max-macros` | Internal procedural macros |
| `lsp-max-ast` | `crates/lsp-max-adapters/lsp-max-ast` | AST layer via tree-sitter |
| `lsp-max-lsif` | `crates/lsp-max-lsif` | LSIF export and conformance |
| `lsp-max-compositor` | `crates/lsp-max-compositor` | Multi-server fan-out and merge layer |
| `lsp-max-cli` | `crates/lsp-max-cli` | Actuation grammar CLI (also `lsp-coverage`, `lsp-max-specgen`, `lsp-max-mcp`, `v26-gate`) |
| `lsp-max-playground` | `crates/playground` | Playground and dogfooding harness |
| `ra-max` | `crates/ra-max` | Receipt-bound Rust semantic analysis vertical slice |
| `branchless-lsp` | `crates/branchless-lsp` | Branchless-lint LSP (syn AST advisory tier, DWARF/capstone court tier) |
| `examples/*` | `examples/` | 13 example crates (LSP servers plus adapters and scaffolds such as `gc005-wasm4pm-adapter` and `lsp-max-scaffold`), including `powl-lsp` |

Extension point: implement the `RulePackServer` trait (`src/rule_pack_server.rs`) with a TOML rule file instead of
reproducing LSP transport and routing boilerplate.

## Toolchain and runtime contract

The executable workspace authority is the pinned `nightly-2026-04-15` toolchain declared in `rust-toolchain.toml`.
The manifests declare Rust `1.87.0` (`[workspace.package] rust-version`) as the dependency-resolution floor, but
stable Rust is **unsupported** because `wasm4pm-compat` uses nightly language features.

Tokio is the only admitted runtime. The root crate's `[features]` are `default = ["runtime-tokio"]`,
`runtime-tokio`, `proposed`, and `refund-demo-hooks`; there is no `runtime-agnostic` feature. Runtime-independent
execution remains an explicit **UNSUPPORTED** architectural extension until the client, routing, transport,
watchdog, composition, and process-mining layers are abstracted away from Tokio.

## Quick start

Clone the repository, enter it, confirm the pinned toolchain with `rustup show`, then run `just test`
(the `Justfile` recipe for the full workspace test run over all targets):

```bash
git clone https://github.com/seanchatmangpt/lsp-max.git
cd lsp-max
rustup show
```

The workspace resolves published external crates and repository-local path dependencies only; no adjacent sibling
checkout or bootstrap script is required.

## Using lsp-max

**As a library** (workspace version `26.11.3`; the last crates.io publish recorded in `CHANGELOG.md` is `26.7.3`):

```toml
[dependencies]
lsp-max = "26.11.3"
```

**Run an included server example:** from the repository root, launch the `powl-lsp` package with
`cargo run -p powl-lsp -- start server`. `examples/powl-lsp` is a workspace member whose binary is `powl-lsp`;
its `start server` verb is the `#[verb("start", "server")]` handler in `examples/powl-lsp/src/main.rs`. See
`examples/` for the other reference servers.

**Compositor registry generation:** the compositor registry is projected from an ontology rather than hand-edited
lists. The sources are `crates/lsp-max-compositor/compositor.ttl` (ontology),
`crates/lsp-max-compositor/queries/registry_servers.rq` (query), and
`crates/lsp-max-compositor/registry_init.tera` (template). A Claude Code marketplace manifest for the compositor
lives at `crates/lsp-max-compositor/marketplace.json`.

## Verification

`.github/workflows/rust-quality.yml` runs the following on `master` (pushes and pull requests), all under
`nightly-2026-04-15`: `bash scripts/audit-repository.sh`, `fmt --all -- --check`, `check -p lsp-max --lib`
(with and without `--all-features`), `clippy --workspace --all-targets --all-features -- -D warnings`,
`test --workspace --all-targets`, and `publish -p lsp-max --dry-run --allow-dirty`. The `Justfile` wraps the same
work as `just audit`, `just dx` (fmt check, check, test, clippy), `just test`, `just clippy`, and
`just release-dry-run` (`cargo publish -p lsp-max --dry-run --allow-dirty`). `just dx-verify` also names
`scripts/doctor-strict.sh`, which is not present at HEAD. `just release-publish VERSION` refuses with exit 64 and
tells the operator to run the documented human release procedure (written up in `docs/how-to/release.md`) outside
agent and CI execution; a real publish is outside automated execution authority. Note that `docs/how-to/release.md`
(lines 179 and 642) still describes `release-publish` as a real per-crate `cargo publish`, so the two documents
disagree; the `Justfile` at HEAD is the refusal.

## Documentation

**Start here:** [`docs/README.md`](docs/README.md) (Diataxis layout)

- **[Tutorials](docs/tutorials/)** - build a complete agent loop (`docs/tutorials/getting-started.md`)
- **[How-to Guides](docs/how-to/)** - task-oriented recipes (`docs/how-to/index.md`, `docs/how-to/release.md`)
- **[Reference](docs/reference/)** - `reference.md`, `CONFIGURATION_REFERENCE.md`, `PERFORMANCE.md`,
  `CANCELLATION_SAFETY.md`, `TEST_INFRA.md`
- **[Explanation](docs/explanation/)** - architectural rationale (`docs/explanation/index.md`)
- **[Book](docs/book/)** - `01-architecture.md`, `02-compositor.md`

Additional governance and release material:

- [`CHANGELOG.md`](CHANGELOG.md) - CalVer (YY.M.D) history; current workspace version `26.11.3`
- [`docs/rfcs/README.md`](docs/rfcs/README.md)
- [`CONTRIBUTING.md`](CONTRIBUTING.md)
- [`SECURITY.md`](SECURITY.md)
- [`DEFINITION_OF_DONE.md`](DEFINITION_OF_DONE.md)
- [`THESIS.md`](THESIS.md), [`CHAIN-THEORY.md`](CHAIN-THEORY.md), [`ROADMAP.md`](ROADMAP.md)

## License

Licensed under either the Apache License, Version 2.0 (`LICENSE-APACHE`), or the MIT license (`LICENSE-MIT`) at
your option.

## Repository status

| Field | Value |
| --- | --- |
| As-of commit | `84472c0b90` (`84472c0`) |
| Branch | `master` (remote `https://github.com/seanchatmangpt/lsp-max`) |
| Primary language | Rust (`.rs`), 143931 lines in 671 files: `git ls-files '*.rs' \| xargs wc -l \| tail -1` |
| Active source lines | 143931 `.rs`; next: 3760 `.sh`, 3190 `.ttl`, 2844 `.toml`, 1604 `.ts`/`.tsx`, 867 `.py` (same command per extension) |
| Markdown files | 216 (`git ls-files '*.md' \| wc -l`) |
| Last commit | 2026-12-05 (`git log -1 --format=%cI`) |
| Status | active |
| Evidence | 2 commits in the 30 days before 2026-12-08 (`git log --since='30 days ago' --oneline \| wc -l`); HEAD is "chore: preserve in-flight work (sweep 2026-12-05)" |
