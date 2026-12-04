# Reader delta review · scalar-sys

Original chapter evidence remains byte-preserved in `reader-asl/review/stage3/scalar-sys.md`. The original body identity excludes only the page's audited `baseline_commit` and `reconciliation_commit` lines. This record describes the current author candidate and does not claim independent delta review while its status is PENDING. An independent reviewer must check the current owner/catalog mapping, inspect every changed, retired, or added entry, and confirm that lineage-only bodies remain valid after the owner migration before setting CONFIRMED. CONFIRMED binds the content review to the recorded formal candidate through the recorded exact-input equivalence. Stage 4 validates landed provenance separately.
The original chapter review records 35 reconciled SYS pages and one ACRE draft among 36 owners. Later branch-local work promoted the ACRE page while retaining the same Reader body apart from its baseline line. The current 34-owner SYS set also retires BC.IALL and BC.IVA and replaces the two FENCE names with DSB and ISB. ACRE's current-owner alignment and landed provenance remain part of this PENDING delta review.

<!-- Delta review status: CONFIRMED -->
<!-- Independent review formal candidate: 6f368b69b975210b11240e5cf64e4129509ffae1 -->
<!-- Independent review formal predecessor: ce00365a5e28d950fc78eec3be5431681e6855b0 -->
<!-- Formal input equivalence: .aslref-version=d0f23e38d92de4a3467d7cfe328d995e106a8e25 asl/=b043f5ebd7cf99de29a5a0598d52c59206e0b5be scripts/aslref=67fb84fa60b09165861aca41a9f309a9bc4de4f6 tests/asl/=d44e14b09576bf801344225afd33ffaf2c9eff6c spec/catalog/scalar-forms.json=b0c0f4348159043cec873fc15c2b5993ccc58ea5 spec/catalog/command-forms.json=12ae7bb40ca472daa58f2b91915f49989b279d00 spec/catalog/tile-operations.json=30d8d78664c9fdf63657814c19b50030cf10109d -->
<!-- Current mnemonics: ACRC ACRE ASSERT BSE BWE BWI BWT C.EBREAK C.SSRGET DC.CISW DC.CIVA DC.CSW DC.CVA DC.IALL DC.ISW DC.IVA DC.ZVA DSB EBREAK HL.SSRGET HL.SSRSET IC.IALL IC.IVA ISB LSRGET SETC.TGT SSRGET SSRSET SSRSWAP SYNC.CORE TLB.IA TLB.IALL TLB.IAV TLB.IV -->
<!-- Original body SHA256: 6782c66eb6b53e6a88acd4b6b8c642a457fe44356714d486ebf9f2f506f60490 -->
<!-- Current body SHA256: 5b608a88af0cca7be26a0da48222d16d3b27b3b99af63ce83342c4de29fc0342 -->
<!-- Unchanged bodies: ACRC ACRE ASSERT BSE BWE BWI BWT C.EBREAK C.SSRGET DC.CISW DC.CIVA DC.CSW DC.CVA DC.IALL DC.ISW DC.IVA DC.ZVA EBREAK HL.SSRGET HL.SSRSET IC.IALL IC.IVA LSRGET SETC.TGT SSRGET SSRSET SSRSWAP SYNC.CORE TLB.IA TLB.IALL TLB.IAV TLB.IV -->
<!-- Changed bodies:  -->
<!-- Retired mnemonics: BC.IALL BC.IVA FENCE.D FENCE.I -->
<!-- Added mnemonics: DSB ISB -->
