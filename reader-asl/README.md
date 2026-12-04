# PTO Reader ASL

This directory contains non-normative Reader Pseudocode for the PTO
instruction set. The owning ASL and its embedded documentation remain the
source of architectural meaning. Reader pages are explanatory and are not
ASLRef inputs.

Start with the [delivery report](STAGE_4.md), the
[shared primitive registry](SHARED_PRIMITIVES.md), and the
[inventory](inventory.tsv). Pages are grouped under [Scalar](scalar/),
[Block](block/), and [Tile](tile/).

The inventory records the historical authoring baseline, not a claim that
all subsequent reconciliation used that revision. Stage reports and chapter
reviews preserve the observations and validation results made at their stated
revisions and digests. Those historical executions are not evidence that a
later public revision was executed; consult the current revision and its own
validation evidence for that purpose. Page metadata and the status table
identify the corresponding public formal source revisions. These source
references do not transfer historical test results to rewritten commits.

The original Stage 3 chapter files are byte-preserved. The lineage TSV files
record their identities and per-page body hashes. Body lineage excludes only
the mechanically audited `baseline_commit` and `reconciliation_commit`
lines. Current changes are tracked
under `review/delta/`; a PENDING record is an author candidate and cannot
produce final Stage 4 status. After the formal predecessor lands, rebind every
`reconciliation_commit` to that stable landed commit, obtain independent
delta review, and rerun the unmodified gates.

    python3 reader-asl/rebind_reconciliation.py --commit <landed-40-hex-sha> --write
    python3 reader-asl/review_lineage.py --check
    python3 reader-asl/check_stage3.py --require-review
    python3 reader-asl/check_stage4_status.py --write
