# LaTeX Workspace

A local, editor-independent alternative to Overleaf. Nix and devenv provision TeX Live, latexmk, Biber, BibTeX, latexindent and ChkTeX. The included English and Greek example demonstrates citations, cross-references, equations, a table and a TikZ figure.

## Quick start

Install Nix and devenv 2.4 or newer. The first provisioning may download several gigabytes and needs substantial disk space for the full TeX Live distribution. Linux and macOS use the same configuration where Nixpkgs supports the required packages. [Nix installation](https://nix.dev/install-nix.html) - [devenv setup](https://devenv.sh/getting-started/)

```bash
git clone <repository>
cd latex-workspace
devenv shell
build
```

Open `build/main.pdf` in your PDF viewer. For a one-shot build, run `devenv shell build` from the checkout. To invoke latexmk directly, run `latexmk main.tex` from the workspace root inside the shell.

| Command     | Behavior                                                                                  |
| ----------- | ----------------------------------------------------------------------------------------- |
| `build`     | Compile `main.tex` and resolve references and bibliographies.                             |
| `watch`     | Rebuild as dependencies change. Open the PDF separately and stop the watcher with Ctrl+C. |
| `clean`     | Let latexmk remove intermediate files while retaining the PDF.                            |
| `clean-all` | Let latexmk remove the PDF and its intermediate files.                                    |
| `format`    | Format project `.tex`, `.sty` and `.cls` sources in place.                                |
| `lint`      | Check those sources with ChkTeX.                                                          |
| `check`     | Verify tools, lint and compile without changing source files.                             |

Run any of these in the shell or with `devenv shell <command>`. ChkTeX diagnostics include file and line numbers. For a deliberate construct, put `% chktex <number>` on the affected line. Use `.chktexrc` for project-wide settings.

## VS Code

Install the recommended LaTeX Workshop and direnv extensions. With direnv installed and hooked into your shell, run:

```bash
direnv allow
code .
```

Without direnv, fully quit VS Code and run `devenv shell code .` so its extension host inherits the pinned tool paths. If LaTeX Workshop reports a missing executable or picks up a different installation, use this launch method and inspect its Output panel. [LaTeX Workshop setup](https://github.com/James-Yu/LaTeX-Workshop/wiki/Install)

The extension uses the root document and the workspace latexmk recipe on save. Run **LaTeX Workshop: View LaTeX PDF** for the embedded preview and **SyncTeX from cursor** for forward search. Ctrl+click in the preview for reverse search. Use **Format Document** to run latexindent and the **Problems** panel to see ChkTeX diagnostics. LaTeX and citation completion use LaTeX Workshop’s built-in support. Stop the terminal watcher while using build on save, or turn off auto-build locally while running the watcher.

## Project layout

- `main.tex` is the entry point. Sections live in `chapters/`, with included source files in `figures/` and `tables/`.
- `styles/preamble.tex` holds package imports, language and font settings. `references.bib` contains bibliography entries.
- `.latexmkrc`, `.latexindent.yaml` and `.chktexrc` configure the compiler, formatter and linter.
- `devenv.nix`, `devenv.yaml` and `devenv.lock` define and pin the shell. `.vscode/` and `.github/workflows/` hold shared editor and CI settings.
- Generated output belongs in `build/`. Source PDFs can be committed alongside other figures.

## Adapt the template

- **Compiler.** Change `$pdf_mode` in `.latexmkrc` from `1` (pdfLaTeX) to `4` (LuaLaTeX) or `5` (XeLaTeX). Run `clean-all` before rebuilding. All build entry points read this setting. The example uses TeX Live fonts for Greek.
- **Packages.** Add `\usepackage{...}` in the preamble. For a smaller environment, change `languages.texlive.base` to `pkgs.texliveSmall` and list missing package names in `languages.texlive.packages`. Run `devenv shell check` to verify the executable and package set. [devenv TeX Live options](https://devenv.sh/languages/texlive/)
- **Bibliography.** Add entries to `references.bib` and cite their keys with `\autocite{key}` or `\textcite{key}`. latexmk detects Biber from the biblatex configuration. When importing a BibTeX project, preserve its `\bibliographystyle` and `\bibliography` setup in place of biblatex.
- **Overleaf migration.** Download the project source, copy its TeX files, assets and bibliography, and place or rename its root document to `main.tex`. Merge any custom latexmk settings into `.latexmkrc`, choose the original engine, and run `devenv shell check`. Update any root comments in included files. For packages that rely on external programs, declare the programs in devenv and review their shell-escape requirements. Shell escape is disabled by default.
- **Dependency updates.** To update TeX Live and the other shell packages, change the Nixpkgs commit in `devenv.yaml` and run `devenv update nixpkgs`. Review the generated lock changes and run `devenv shell check` before committing. To upgrade the devenv module release, change its tag in `devenv.yaml`, run `devenv update devenv` and update your CLI to match. Remove the `devenv.latestVersion` override once the new tag reports its own version correctly.

## CI, offline use and troubleshooting

GitHub Actions runs `devenv shell check` on pull requests, pushes to the repository’s default branch, and manual dispatch. The job uses read-only public Nix caches and uploads `build/main.pdf` as the `latex-pdf` artifact after validation succeeds.

Dependabot checks the pinned GitHub Actions weekly once its configuration is on the default branch. Routine version updates require a release to be at least seven days old. Security updates are exempt from the cooldown. Update the Nixpkgs and devenv pins using the dependency update steps above.

The lock pins the development inputs. Once provisioned, the shell can be reused with `devenv --offline shell build` while the necessary store paths and cached input metadata are available. TeX packages are supplied by Nix at provisioning time. To fix the build timestamp, set `SOURCE_DATE_EPOCH` to a chosen Unix timestamp in the shell that runs the build and compile from a clean output directory. PDF bytes can still vary with engines, platforms and document metadata.

- **Compilation fails.** Start with the first file-and-line error and inspect `build/main.log`. For bibliography errors, check `build/main.blg` and confirm that the resource path and citation key match.
- **Stale output after switching engines.** Run `devenv shell clean-all` and build again.
- **Provisioning fails.** Check that the Nix daemon is running, the public caches are reachable and there is sufficient space. Check `devenv version` if an option is reported as unknown.
