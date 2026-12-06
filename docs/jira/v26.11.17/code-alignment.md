# code-alignment — lsp-max v26.11.17

Standing: PASS

## Identity
- Path: `/Users/sac/lsp-max`
- Branch at generation: master
- HEAD: c07e44b179bddc4836f78019f0ccb69d0a21c654
- Tracked files: 1367
- Tracked docs markdown: 160

## Build manifests (tracked at the commit above)
- `Cargo.toml`
- `Justfile`
- `CLAUDE.md`
- `AGENTS.md`
- `README.md`

## Top-level layout (tracked file counts)
- `.`: 37
- `.antigravity`: 12
- `.autodx`: 1
- `.cargo`: 1
- `.chatmangpt`: 1
- `.claude`: 13
- `.ggen`: 1
- `.github`: 10
- `.sjira`: 1
- `artifacts`: 4
- `benches`: 1
- `crates`: 290
- `docs`: 194
- `examples`: 302
- `generated`: 3
- `lsp-max-macros`: 3
- `lsp-max-protocol`: 17
- `ocel`: 3
- `ontology`: 25
- `playground`: 4
- `python`: 2
- `queries`: 19
- `receipts`: 7
- `schema`: 2
- `scratch`: 25
- `scripts`: 32
- `src`: 174
- `stub`: 2
- `templates`: 24
- `tests`: 104
- `thesis`: 30
- `web`: 23

## Prior doc waves
- `docs/jira/v26.11.3`
- `docs/jira/v26.11.4`
- `docs/jira/v26.11.16`

## Falsifiers
- Any tracked path above absent at HEAD, or a count differing from `git ls-files`.
- HEAD sha not equal to or an ancestor of the live HEAD.

## Acceptance
```bash
python3 ~/zcode-cli/scripts/docs_v261117.py validate /Users/sac/lsp-max
```
Expected: exit 0 and `PASS`.

## See Also
- `~/zcode-cli/scripts/docs_v261117.py`
