# Reproducing All `lean-tr-law` Builds, Proofs, and Audits

## Prerequisites
- **Lean 4:** `leanprover/lean4:v4.21.0` (managed via `elan`, pinned in `lean-toolchain`). Zero Mathlib dependency.
- **Python:** Python 3.11+ with `pytest`.

## Full Verification Sequence

```bash
# 1. Build the entire TrLaw library and executable evaluator (0 errors, 0 warnings)
lake build
lake build trlaw_eval

# 2. Verify representative theorems with #print axioms
lake env lean TrLaw/Verify.lean

# 3. Run the deterministic audit gate:
#    - Zero sorry / admit / custom axiom / unsafe / native_decide / implemented_by
#    - 12/12 kernel-rejected negative controls (NegativeControls/NC*.lean)
#    - 18+ official source SHA-256 anchors (data/source_anchors.json)
#    - 52/52 Lean vs Python differential golden vectors (lake exe trlaw_eval)
#    - Updates docs/verified_metrics.json and docs/golden_vectors_report.json
python tools/lean_audit.py

# 4. Run the Python test suite
python -m pytest tests -v
```

On Windows PowerShell, all four commands run identically.
