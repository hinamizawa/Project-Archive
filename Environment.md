# Environment and commands

Use native PowerShell 7 from the repository root. Run scripts with `pwsh -NoProfile` in automation. The build script uses MiKTeX pdfLaTeX and BibTeX with shell escape and automatic package installation disabled. Install the required MiKTeX packages before building.

## Local executable configuration

The optional, Git-ignored `tools.local.json` contains executable paths for this PC. The build and Magma runner also discover tools without this file. Use the configured paths in PowerShell when a program has multiple installations or is absent from PATH.

| Setting | Use |
| --- | --- |
| `texBin` | MiKTeX directory containing `pdflatex.exe` and `bibtex.exe`. The builder tries `-TexBin`, this setting, executables on PATH, then standard MiKTeX locations. |
| `magma` | Magma executable. The weighted runner tries `-Magma`, this setting, then `magma.exe` on PATH. |
| `python` | Native interpreter for the standard-library weighted twist check and optional arithmetic work with Python libraries. |
| `pdfinfo`, `pdftoppm` | Poppler tools for page counts and rendering. |
| `pari`, `wolframScript` | Native PARI/GP and WolframScript executables. Use the explicit PARI path or `gp.exe` because `gp` is a PowerShell alias. |

## Codex execution on this PC

Open the repository root to load the project instructions. The repository uses the permission settings supplied by the active session. Trusted project configuration can supply defaults within the applicable managed policy. [Project instructions](AGENTS.md) · [Codex configuration precedence](https://learn.chatgpt.com/docs/config-file/config-basic#configuration-precedence)

Use approved outside-sandbox execution for individual Magma, WolframScript and MiKTeX commands. Their native launches succeeded on 13 December 2026. Restricted launches encountered a Windows DLL loader error for Magma, a user-configuration access error for WolframScript and a setup or registry access error for MiKTeX. Python and PARI/GP succeeded for workspace-local calculations in the sandbox. An exit code alone can miss a startup failure. Check the expected output and inspect the tool log. [Windows sandbox documentation](https://learn.chatgpt.com/docs/windows/windows-sandbox) · [Codex approvals](https://learn.chatgpt.com/docs/agent-approvals-security)

| Tool | Verified version on this PC |
| --- | --- |
| Magma | V2.20-9 |
| PARI/GP | 2.17.4 |
| WolframScript and Wolfram kernel | 1.14.0 and 15.0.0 |
| Native CPython | 3.15.1 with python-flint 0.9.0 (FLINT 3.6.0), SymPy 1.14.0, NumPy 2.5.2 and mpmath 1.3.0 |
| MSYS2 UCRT64 mathematical libraries | FLINT 3.6.0, GMP 6.3.0 and MPFR 4.2.2, as reported by `pkg-config` |
| MiKTeX | 26.5 with pdfTeX 4.27 and BibTeX 4.2 |
| Poppler | 26.07.0 for `pdfinfo` and `pdftoppm` |

## Manuscript builds

Run the named targets from the project root. A bare `./scripts/build.ps1` selects `weighted`.

~~~powershell
./scripts/build.ps1 -Manuscript affine
./scripts/build.ps1 -Manuscript nagell
./scripts/build.ps1 -Manuscript weighted
~~~

The builder writes timestamped runs and records the inputs, tool versions, warnings and hashes in `build-record.json`. A named working draft uses `build/<article-name>/`, where `<article-name>` is its TeX filename without the extension. Use `-Source` for a journal or archived TeX file. These builds use `build/manuscript/<article-name>/` by default. Supply `-OutputDirectory` to choose a separate root below `build/`, or `-UpdatePdf` to replace the PDF beside the source.

### Minimizing-unit manuscript build

The `affine` working draft uses the shared BibTeX database. The journal copy contains an embedded numbered bibliography.

~~~powershell
./scripts/build.ps1 -Source 'Submission/the-conjectures-of-godwin-and-ennola-on-units-in-totally-real-cubic-fields/the-conjectures-of-godwin-and-ennola-on-units-in-totally-real-cubic-fields.tex'
~~~

### Nagell exceptional-unit manuscript build

The `nagell` working draft uses the shared BibTeX database. The journal copy contains its own bibliography in the TeX file.

~~~powershell
./scripts/build.ps1 -Source 'Submission/exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two/exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two.tex'
~~~

### Functiones et Approximatio submission build

Use the bibliography beside the journal TeX. The journal copy uses BibTeX `plain`.

~~~powershell
./scripts/build.ps1 -Source 'Submission/weighted-unit-equations-and-doubly-twisted-thue-equations/weighted-unit-equations-and-doubly-twisted-thue-equations.tex'
~~~

## Rendering and mathematical checks

Use `pdfinfo` for page counts and `pdftoppm` for rendered-page checks. Review the build record for unresolved citations or references, duplicate labels, missing characters and box warnings.

The Magma and Python checks use the current weighted draft. Their guide lists the entry points, inputs, completion checks and mathematical coverage. [Weighted verification guide](scripts/weighted-verification.md)

In local copies of dated evidence, `recorded-workspace` and `recorded-repository` stand for the paths and URLs used in those runs. The recovery archive holds the original bytes for checks that depend on their exact contents.
