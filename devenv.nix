{ pkgs, ... }:
{
  # Use a UTF-8 locale available to the pinned TeX tools on Linux and macOS.
  env.LC_ALL = "en_US.UTF-8";

  # The v2.4.0 tag still reports 2.3.1 in its latest-version file.
  devenv.latestVersion = "2.4.0";

  languages.texlive = {
    enable = true;
    base = pkgs.texliveFull;
    lsp.enable = false;
  };

  scripts = {
    build.exec = ''
      cd "$DEVENV_ROOT"
      exec latexmk main.tex
    '';
    watch.exec = ''
      cd "$DEVENV_ROOT"
      exec latexmk -pvc -view=none main.tex
    '';
    clean.exec = ''
      cd "$DEVENV_ROOT"
      exec latexmk -c main.tex
    '';
    clean-all.exec = ''
      cd "$DEVENV_ROOT"
      exec latexmk -C main.tex
    '';
    format.exec = ''
      cd "$DEVENV_ROOT"
      set -o pipefail
      # Keep formatter logs and backups outside the source tree.
      scratch=$(mktemp -d)
      trap 'rm -rf -- "$scratch"' EXIT
      find . -type d \( -name '.*' ! -name . -o -path ./build \) -prune -o \
        -type f \( -name '*.tex' -o -name '*.sty' -o -name '*.cls' \) -print0 |
        while IFS= read -r -d "" source; do
          latexindent -s -c "$scratch/" -l="$DEVENV_ROOT/.latexindent.yaml" -w "$source" || exit
        done
    '';
    lint.exec = ''
      cd "$DEVENV_ROOT"
      set -o pipefail
      find . -type d \( -name '.*' ! -name . -o -path ./build \) -prune -o \
        -type f \( -name '*.tex' -o -name '*.sty' -o -name '*.cls' \) -print0 |
        xargs -0 chktex -q -l .chktexrc -I0
    '';
    check.exec = ''
      set -e
      for tool in latexmk pdflatex xelatex lualatex bibtex biber latexindent chktex; do
        command -v "$tool" >/dev/null || { echo "Missing executable: $tool" >&2; exit 1; }
      done
      lint
      exec build
    '';
  };
}
