#!/usr/bin/env bash
# Install CUDD 3.0.0 and a pinned OpenSTA revision under ~/tools.
# Target: EndeavourOS / Arch Linux.
set -Eeuo pipefail

TOOLS_DIR="${TOOLS_DIR:-$HOME/tools}"
CUDD_SRC="$TOOLS_DIR/cudd"
CUDD_PREFIX="$TOOLS_DIR/cudd-install"
OPENSTA_SRC="$TOOLS_DIR/OpenSTA"
OPENSTA_BUILD="$OPENSTA_SRC/build"

CUDD_TAG="cudd-3.0.0"
OPENSTA_COMMIT="e360333b21cbbf1a8b73c979a232271932617d4a"

log() { printf '\n==> %s\n' "$*"; }
die() { printf '\nERRORE: %s\n' "$*" >&2; exit 1; }

require_cmd() {
    command -v "$1" >/dev/null 2>&1 ||
        die "Comando '$1' non trovato. Installa i prerequisiti indicati nel README."
}

for cmd in git cmake make gcc g++ autoreconf automake aclocal \
           libtoolize flex bison swig tclsh; do
    require_cmd "$cmd"
done

[[ -f /usr/include/eigen3/Eigen/Core ]] ||
    die "Eigen3 non trovato. Installa il pacchetto 'eigen'."

mkdir -p "$TOOLS_DIR"

check_clean_repo() {
    local dir="$1"
    if [[ -d "$dir/.git" ]] &&
       [[ -n "$(git -C "$dir" status --porcelain)" ]]; then
        die "$dir contiene modifiche locali. Metti al sicuro le modifiche prima di continuare."
    fi
}

log "Preparazione sorgenti CUDD"
if [[ ! -d "$CUDD_SRC/.git" ]]; then
    [[ ! -e "$CUDD_SRC" ]] || die "$CUDD_SRC esiste ma non è un repository Git."
    git clone https://github.com/cuddorg/cudd.git "$CUDD_SRC"
fi
check_clean_repo "$CUDD_SRC"
git -C "$CUDD_SRC" fetch --tags
git -C "$CUDD_SRC" checkout --detach "$CUDD_TAG"

log "Rigenerazione Autotools e compilazione CUDD"
(
    cd "$CUDD_SRC"
    autoreconf -fi
    ./configure --prefix="$CUDD_PREFIX"
    make -j"$(nproc)"
    make install
)

[[ -f "$CUDD_PREFIX/include/cudd.h" ]] || die "Header CUDD non trovato."
[[ -f "$CUDD_PREFIX/lib/libcudd.a" ]] || die "Libreria libcudd.a non trovata."

log "Preparazione sorgenti OpenSTA"
if [[ ! -d "$OPENSTA_SRC/.git" ]]; then
    [[ ! -e "$OPENSTA_SRC" ]] || die "$OPENSTA_SRC esiste ma non è un repository Git."
    git clone https://github.com/The-OpenROAD-Project/OpenSTA.git "$OPENSTA_SRC"
fi
check_clean_repo "$OPENSTA_SRC"
git -C "$OPENSTA_SRC" fetch origin
git -C "$OPENSTA_SRC" checkout --detach "$OPENSTA_COMMIT"

log "Configurazione OpenSTA con CUDD locale"
cmake -S "$OPENSTA_SRC" -B "$OPENSTA_BUILD" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCUDD_DIR="$CUDD_PREFIX" \
    -DCUDD_LIB="$CUDD_PREFIX/lib/libcudd.a" \
    -DCUDD_HEADER="$CUDD_PREFIX/include/cudd.h" \
    -DCMAKE_PREFIX_PATH="/usr"

log "Compilazione OpenSTA"
cmake --build "$OPENSTA_BUILD" --parallel "$(nproc)"

[[ -x "$OPENSTA_BUILD/sta" ]] || die "Eseguibile sta non trovato dopo la build."

log "Installazione completata"
printf 'CUDD:    %s\n' "$CUDD_PREFIX"
printf 'OpenSTA: %s\n' "$OPENSTA_BUILD/sta"
printf '\nAvvio: %q\n' "$OPENSTA_BUILD/sta"
printf 'PATH: export PATH="%s:$PATH"\n' "$OPENSTA_BUILD"
