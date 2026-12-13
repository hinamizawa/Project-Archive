# The conjectures of Godwin and Ennola on units in totally real cubic fields

Journal package for *Research in Number Theory*.

The submission includes the final wording and notation changes from the [working draft](../../Draft/the-conjectures-of-godwin-and-ennola-on-units-in-totally-real-cubic-fields.tex) as of 8 December 2026. The local `cover_letter.txt` explains how minimizing units differing by one connect the two conjectures. It also describes the role of Louboutin's bounds and the earlier work of Choi and Kim in this journal. The files are prepared locally for the author's review.

## Manuscript upload

For the LaTeX-only workflow, upload the single [TeX manuscript](the-conjectures-of-godwin-and-ennola-on-units-in-totally-real-cubic-fields.tex) in Editorial Manager. The full numbered bibliography and all DOI links are embedded in this file. The system can compile the source and present the generated submission PDF for approval. [Editorial Manager](https://www.editorialmanager.com/rntb/) · [Springer Nature LaTeX author support](https://www.springernature.com/la/authors/campaigns/latex-author-support)

The journal's public text-formatting instructions also request a compiled PDF. Use the local `the-conjectures-of-godwin-and-ennola-on-units-in-totally-real-cubic-fields.pdf` for review and attach it if the live submission form asks for it. The logged-in attachment options were unavailable for verification. [Research in Number Theory submission guidelines](https://link.springer.com/journal/40993/submission-guidelines)

## Preparation

The title, abstract, keywords, classifications and complete mathematical body match the working draft. The submission retains the title-page contact details, funding and competing-interest declarations, data availability statement and AI disclosure. The contents fit on the first page. [Journal requirements](https://link.springer.com/journal/40993/submission-guidelines)

The single-file manuscript compiled in three pdfLaTeX passes to 30 pages. Corollary 1.5 and its introduction appear together on page 4. Tables 1 and 2 are on page 9. The final example and declarations end on page 29, followed by the references on page 30. All 17 DOI links in the PDF match the embedded references and the shared bibliography. See the [local verification record](../../build/2026-12-08-final-edits/verification.md).

To rebuild the submission PDF from the repository root, run the following command with the configured MiKTeX installation. The build takes the single TeX file as its input. [Project build instructions](../../Environment.md#minimizing-unit-manuscript-build)

~~~powershell
./scripts/build.ps1 -Source 'Submission/the-conjectures-of-godwin-and-ennola-on-units-in-totally-real-cubic-fields/the-conjectures-of-godwin-and-ennola-on-units-in-totally-real-cubic-fields.tex' -UpdatePdf
~~~
