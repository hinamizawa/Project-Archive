# Project instructions

Apply the user-wide instructions in Project Archive. The repository contains the Godwin–Ennola, Nagell exceptional-unit and weighted-unit working drafts and their journal sources.

## Configuration and sources

- Use [README.md](README.md) for the source map and [Environment.md](Environment.md) for native PowerShell, MiKTeX and calculation commands.
- Use [PROJECT_KNOWLEDGE.md](PROJECT_KNOWLEDGE.md) for notation, hypotheses, proof dependencies, source editions and dated research status. The manuscript sources and inspected primary literature determine mathematical claims.
- Read [scripts/weighted-verification.md](scripts/weighted-verification.md) before interpreting or rerunning the weighted manuscript's exact checks.
- Start a local Codex chat at the repository root. Use `tools.local.json` for machine-specific executable paths and `.editorconfig` for editor settings.
- Use the native Windows commands in [Environment.md](Environment.md). Request approved outside-sandbox execution for each Magma, WolframScript or MiKTeX command on this PC. Python and PARI/GP can run inside the sandbox for workspace-local calculations.

## Editing and preservation

- Author in the three `Draft/*.tex` files listed in the README. Keep each paper and its appendices in one editable source and use `Draft/references.bib` as the shared working bibliography. Preserve the existing notation, macros, bibliography keys and authorial edits.
- Edit LaTeX and bibliography files directly. Keep Markdown and LaTeX prose paragraphs on one source line. Preserve the working manuscripts' 11-point `amsart`, left equation numbering, Latin Modern text, Euler mathematics, section-based theorem and equation numbering, and `alpha` bibliography style.
- Use verified theorem, lemma, proposition, equation or section locators in article citations. Record source editions and version-dependent locators in PROJECT_KNOWLEDGE.md. Give full, verified author names in bibliography entries. In the Nagell paper, distinguish the author of a cited proof from the mathematician credited with the result.
- Give each journal snapshot a directory under `Submission/` named after the corresponding draft. Use that same title-based name for the TeX file and PDF preview. Record the venue in the package README. Refresh a snapshot when asked, keeping its format, bibliography and author-supplied declarations. The author controls submission and external correspondence.
- Save hash-verified copies before substantial changes and keep temporary build output under `build/`. Use isolated builds for review and reserve `-UpdatePdf` for an authorized preview replacement. Record whether evidence concerns the working source, a journal snapshot or an earlier version.
- Compile edited manuscripts with the configured MiKTeX engine and report material warnings. Keep mathematical validation, bounded calculations and compilation or layout checks distinct. Preserve dated evidence and exact computation inputs.
- Keep the six builds and current verification programs usable with repository inputs and installed tools. Use Shared for optional literature lookup and read its own instructions before changing library records.
- Keep PDF previews, journal correspondence, local executable settings and dated working evidence out of the public repository.
