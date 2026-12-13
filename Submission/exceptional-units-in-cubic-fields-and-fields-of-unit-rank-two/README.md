# Exceptional units in cubic fields and fields of unit rank two

Journal package for *Research in Number Theory*.

## Files for Editorial Manager

- Local compiled PDF `exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two.pdf`
- [Self-contained LaTeX manuscript](exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two.tex)
- Local cover letter `cover_letter.txt`

Upload the single `.tex` file as the editable source. It contains the complete bibliography and compiles with pdfLaTeX alone. Keep the local `.bib` and `.bst` files out of the upload. The journal also requests the compiled PDF. [Submission portal](https://www.editorialmanager.com/rntb/) · [Journal instructions](https://link.springer.com/journal/40993/submission-guidelines)

## Before submission

The journal gives an abstract range of 150–250 words. For this manuscript, retain the working abstract verbatim even if it is shorter than 150 words. If it exceeds 250 words, shorten it in the working draft before syncing this copy. [Working draft](../../Draft/exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two.tex) · [Journal instructions](https://link.springer.com/journal/40993/submission-guidelines)

The cover letter includes the DOI of the [arXiv preprint](https://doi.org/10.48550/arXiv.2612.01250).

## Updating the submission copy

Copy the abstract, main text, and citation commands verbatim from the working draft. Preserve the submission title page and the author's declarations. When citations change, update the corresponding `\bibitem` entries in the submission manuscript's `thebibliography` environment. Include full DOI links where available. [Working draft](../../Draft/exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two.tex) · [Reference guidelines](https://link.springer.com/journal/40993/submission-guidelines#Instructions%20for%20Authors_References)

To rebuild the submission PDF, run the following command from the repository root. [Build instructions](../../Environment.md#manuscript-builds)

```powershell
./scripts/build.ps1 -Source 'Submission/exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two/exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two.tex' -UpdatePdf
```
