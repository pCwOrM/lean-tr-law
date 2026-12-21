# Reproducing All `lean-tr-law` Builds, Proofs, Audits & UI Tests

## Prerequisites
- **Lean 4:** `leanprover/lean4:v4.21.0` (managed via `elan`, pinned in `lean-toolchain`). Zero Mathlib dependency.
- **Python:** Python 3.11+ with `pytest` (and `playwright` for optional local browser E2E UI verification).

## Full Verification Sequence

```bash
# 1. Build the entire TrLaw library and executable evaluator (0 errors, 0 warnings)
lake build
lake build trlaw_eval

# 2. Verify all public theorems with #print axioms (506/506 unique public checks)
lake env lean TrLaw/Verify.lean

# 3. Run the deterministic audit gate:
#    - Zero sorry / admit / custom axiom / unsafe / native_decide / implemented_by
#    - 30/30 kernel-rejected negative controls (NegativeControls/NC01..NC30)
#    - 42/42 official source SHA-256 anchors (data/source_anchors.json -> docs/source_anchors.json)
#    - 387/387 Lean vs Python differential golden vectors (lake exe trlaw_eval)
#    - Updates docs/verified_metrics.json, docs/theorem_catalog.json, docs/golden_vectors_report.json
python tools/lean_audit.py

# 3b. Optional: Rebuild Lexifina CC0-1.0 temporal & dual-source cross-audit artifacts
python tools/build_lexifina_temporal_audit.py

# 4. Run the Python & Browser E2E test suite
python -m pytest tests -v

# 5. Optional: Start the local Frontier System-2 Auto-Fallback HTTP API
python tools/system2_router.py --serve --host 127.0.0.1 --port 8590
```

On Windows PowerShell, all commands run identically.
