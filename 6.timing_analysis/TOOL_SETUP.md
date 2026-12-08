# Installazione locale di CUDD e OpenSTA su EndeavourOS / Arch Linux

Questa guida documenta l'installazione locale degli strumenti usati nello Stage 6
(Timing Analysis). Le installazioni vengono mantenute sotto `~/tools`, senza
installare CUDD o OpenSTA in `/usr/local`.

## 1. Componenti

| Componente | Versione / revisione | Destinazione |
|---|---|---|
| CUDD | 3.0.0 (`cudd-3.0.0`) | `~/tools/cudd-install` |
| OpenSTA | 3.2.0, commit `e360333b21cbbf1a8b73c979a232271932617d4a` | `~/tools/OpenSTA/build` |
| Eigen | pacchetto di sistema | `/usr/include/eigen3` |
| Tcl | 8.6.x | `/usr` |
| SWIG | 4.x | `/usr/bin/swig` |
| CMake | 4.x | `/usr/bin/cmake` |

La revisione OpenSTA è fissata al commit verificato durante l'installazione,
così le installazioni future non dipendono da cambiamenti del branch `master`.

## 2. Prerequisiti

Su EndeavourOS / Arch Linux:

```bash
sudo pacman -S --needed \
  base-devel git cmake eigen tcl swig flex bison zlib \
  autoconf automake libtool
```

OpenSTA può compilare i test se GoogleTest è disponibile. Nel sistema usato
durante questa installazione CMake ha trovato GTest automaticamente. Se la
configurazione segnala che manca e si desidera compilare i test, installare
il pacchetto `gtest`.

Verificare i comandi:

```bash
for tool in git cmake make gcc g++ autoreconf automake aclocal \
            libtoolize flex bison swig tclsh; do
    printf '%-12s' "$tool"
    command -v "$tool" || echo "NON TROVATO"
done

test -f /usr/include/eigen3/Eigen/Core && echo "Eigen: OK"
```

## 3. Installazione automatizzata

Dalla directory che contiene questo documento:

```bash
bash scripts/install_timing_tools.sh
```

Lo script clona CUDD e OpenSTA in `~/tools` se non sono già presenti,
rigenera i file Autotools di CUDD, compila e installa CUDD in
`~/tools/cudd-install`, configura OpenSTA usando esplicitamente CUDD locale
e compila OpenSTA in `~/tools/OpenSTA/build`.

Lo script non esegue `pacman` e non richiede `sudo`: installare prima i
prerequisiti della sezione 2. La compilazione può richiedere diversi minuti.

> Non eseguire lo script mentre è già in corso un'altra compilazione di CUDD
> o OpenSTA nelle stesse directory.

## 4. Percorsi

```text
~/tools/
├── cudd/                  # sorgenti CUDD
├── cudd-install/
│   ├── include/cudd.h
│   └── lib/libcudd.a
└── OpenSTA/
    ├── build/
    │   └── sta            # eseguibile OpenSTA
    └── ...
```

La libreria Nangate45 degli esercizi rimane separata:

```text
/home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45/lib/NangateOpenCellLibrary_typical.lib
```

## 5. Verifica

Dopo la compilazione:

```bash
test -x ~/tools/OpenSTA/build/sta && echo "OpenSTA executable: OK"
ls -lh ~/tools/cudd-install/lib/libcudd.a
ls -lh ~/tools/cudd-install/include/cudd.h
~/tools/OpenSTA/build/sta -version
```

Se `sta -version` non è supportato dalla build, avviare `~/tools/OpenSTA/build/sta`,
verificare che compaia il prompt Tcl (`%`) e uscire con `exit`.

## 6. Avvio di OpenSTA

Per usare `sta` nella shell corrente:

```bash
export PATH="$HOME/tools/OpenSTA/build:$PATH"
sta
```

Per rendere permanente il percorso in Zsh, aggiungere una sola volta a `~/.zshrc`:

```bash
export PATH="$HOME/tools/OpenSTA/build:$PATH"
```

Poi eseguire `source ~/.zshrc`.

## 7. Configurazione CMake usata

```bash
cmake -S ~/tools/OpenSTA -B ~/tools/OpenSTA/build \
  -DCMAKE_BUILD_TYPE=Release \
  -DCUDD_DIR="$HOME/tools/cudd-install" \
  -DCUDD_LIB="$HOME/tools/cudd-install/lib/libcudd.a" \
  -DCUDD_HEADER="$HOME/tools/cudd-install/include/cudd.h" \
  -DCMAKE_PREFIX_PATH="/usr"
```

Compilazione:

```bash
cmake --build ~/tools/OpenSTA/build --parallel "$(nproc)"
```

## 8. Troubleshooting

### `aclocal-1.14: command not found` durante la build di CUDD

Il Makefile originale può riferirsi a una vecchia versione di Automake.
Rigenerare i file con gli strumenti installati:

```bash
cd ~/tools/cudd
autoreconf -fi
./configure --prefix="$HOME/tools/cudd-install"
make -j"$(nproc)"
make install
```

Warning relativi a Doxygen, `pdflatex`, `makeindex` o alla macro obsoleta
`AC_TRY_RUN` non hanno impedito la compilazione nella configurazione verificata.

### CMake seleziona CUDD di sistema

Specificare esplicitamente `CUDD_LIB` e `CUDD_HEADER`. Verificare:

```bash
grep -E '^(CUDD_DIR|CUDD_LIB|CUDD_HEADER):' \
  ~/tools/OpenSTA/build/CMakeCache.txt
```

I percorsi devono puntare a `~/tools/cudd-install`.

---

Questo documento descrive l'installazione degli strumenti. Per gli esercizi
STA serviranno inoltre RTL, vincoli SDC e una libreria Liberty.
