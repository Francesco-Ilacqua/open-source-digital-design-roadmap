# Stage 7 – Physical Design with OpenROAD

## Obiettivo

Questa fase introduce il Physical Design di un circuito digitale, partendo da una netlist sintetizzata e arrivando al layout fisico finale in formato GDSII.

Il flusso utilizza:

- **Yosys** per la sintesi RTL e il mapping tecnologico.
- **OpenROAD** per floorplanning, placement, Clock Tree Synthesis, routing e verifiche fisiche.
- **Nangate45** come standard-cell library e tecnologia di riferimento.
- **KLayout** per la conversione e la verifica del GDSII.
- **Podman** per eseguire OpenROAD in un container Ubuntu 24.04.

Il progetto è suddiviso in sei esercizi:

| Directory | Argomento |
|---|---|
| `a.openroad_introduction/` | Introduzione e caricamento del design |
| `b.floorplanning/` | Floorplanning |
| `c.placement/` | Standard-cell placement |
| `d.clock_tree_synthesis/` | Clock Tree Synthesis e timing repair |
| `e.routing/` | Global e detailed routing |
| `f.final_reports_and_gds/` | Report finali e GDSII |

Gli esercizi sono stati sviluppati nella directory `a.openroad_introduction`, mantenendo gli artefatti e gli script del flusso in un'unica area di lavoro.

---

## 1. Design RTL

Il circuito utilizzato è un register bank con quattro registri da otto bit.

Caratteristiche:

- 4 registri × 8 bit.
- 32 bit complessivi di stato.
- Reset sincrono attivo alto.
- Write enable.
- Indirizzamento a 2 bit.
- Ingresso dati a 8 bit.
- Uscita dati a 8 bit.
- Lettura combinazionale.

### Interfaccia

| Segnale | Direzione | Larghezza | Funzione |
|---|---|---:|---|
| `clk` | Input | 1 | Clock |
| `rst` | Input | 1 | Reset sincrono |
| `en` | Input | 1 | Write enable |
| `addr` | Input | 2 | Indirizzo registro |
| `data_in` | Input | 8 | Dati in ingresso |
| `data_out` | Output | 8 | Dati in uscita |

Il design è stato sintetizzato utilizzando la Nangate45 standard-cell library.

---

## 2. Ambiente software

### Host

Sistema operativo: EndeavourOS (Arch Linux).

Strumenti installati sull'host:

- Podman.
- OSS CAD Suite.
- Yosys.
- OpenSTA.
- OpenROAD Flow Scripts.

OSS CAD Suite viene attivata con:

```bash
source ~/tools/oss-cad-suite/environment
```

### Container OpenROAD

OpenROAD viene eseguito in un container Podman basato su Ubuntu 24.04.

Immagine:

```text
openroad-ubuntu:configured
```

Container persistente:

```text
openroad-ubuntu
```

Versione OpenROAD:

```text
26Q2-1164-g08f67ee5ec
```

Per avviare il container:

```bash
podman start openroad-ubuntu
```

Per verificare la versione:

```bash
podman exec openroad-ubuntu openroad -version
```

### OpenROAD Flow Scripts

Repository:

```text
~/tools/OpenROAD-flow-scripts
```

La piattaforma Nangate45 utilizzata dal flusso si trova in:

```text
flow/platforms/nangate45/
```

### Nangate45 PDK

Il PDK installato sull'host si trova in:

```text
~/pdk/NanGate45-Synopsys-Enablement/NanGate45
```

La piattaforma OpenROAD Flow Scripts contiene inoltre i file necessari per il Physical Design, inclusi LEF, Liberty, GDS, regole RC e configurazioni di routing.

Sono stati utilizzati i file della piattaforma ORFS senza sovrascriverli con quelli del PDK host.

### KLayout

KLayout è stato installato nel container per la gestione del GDSII.

Versione:

```text
KLayout 0.28.16
```

Per utilizzare l'API Python `pya` è stato creato un ambiente virtuale:

```text
/opt/klayout-venv
```

L'interprete da utilizzare è:

```bash
/opt/klayout-venv/bin/python
```

---

## 3. A – OpenROAD Introduction

### Obiettivo

Caricare la netlist sintetizzata e verificare che OpenROAD possa interpretare correttamente il design utilizzando la Nangate45 library.

### Sintesi con Yosys

Script:

```text
scripts/synth.ys
```

Operazioni principali:

1. Lettura del codice SystemVerilog.
2. Verifica della gerarchia.
3. Sintesi logica.
4. Mapping dei flip-flop.
5. Technology mapping con ABC.
6. Generazione della netlist mapped.
7. Generazione delle statistiche.

Esecuzione:

```bash
source ~/tools/oss-cad-suite/environment

yosys -s scripts/synth.ys \
  2>&1 | tee reports/synthesis.log
```

Risultati:

| Metrica | Risultato |
|---|---:|
| Celle | 173 |
| Area totale | 274.246 µm² |
| Flip-flop | 32 |
| Area sequenziale | 144.704 µm² |
| Percentuale area sequenziale | 52.76% |

La netlist contiene le seguenti celle principali:

| Cella | Quantità |
|---|---:|
| `AOI21_X1` | 16 |
| `DFF_X1` | 32 |
| `INV_X1` | 44 |
| `MUX2_X1` | 8 |
| `NAND2_X1` | 24 |
| `NAND3_X1` | 1 |
| `NOR3_X1` | 1 |
| `NOR4_X1` | 3 |
| `OAI21_X1` | 32 |
| `OAI22_X1` | 8 |
| `OR2_X1` | 4 |

### Caricamento in OpenROAD

Script:

```text
scripts/load_design.tcl
```

Operazioni:

- Lettura LEF tecnologico.
- Lettura LEF delle celle.
- Lettura Liberty.
- Importazione della netlist.
- Collegamento della gerarchia.
- Report dell'utilizzo delle celle.
- Salvataggio del database ODB.

Risultato: design caricato e collegato correttamente.

Artefatti:

```text
netlist/register_bank_mapped.v
reports/openroad_cell_usage.rpt
results/register_bank_linked.odb
```

---

## 4. B – Floorplanning

### Obiettivo

Definire l'area fisica del chip, la core area e la disposizione iniziale delle interfacce.

Parametri utilizzati:

| Parametro | Valore |
|---|---:|
| Target utilization | 30% |
| Aspect ratio | 1.0 |
| Core spacing | 5 µm |
| Placement site | FreePDK45 standard site |

Risultati:

| Metrica | Risultato |
|---|---:|
| Die area | 40.235 × 40.235 µm |
| Core area | 882.588 µm² |
| Core utilization effettiva | 31.1% |
| Instance area iniziale | 274.246 µm² |
| Placement rows | 21 |
| I/O pins | 21 |

I pin sono stati assegnati utilizzando:

- `metal3` per i pin orizzontali.
- `metal2` per i pin verticali.

Artefatti:

```text
results/register_bank_floorplan.def
results/register_bank_floorplan.odb
reports/floorplan.log
```

---

## 5. C – Placement

### Obiettivo

Determinare la posizione fisica delle standard cells all'interno della core area.

Sono stati eseguiti:

1. Global placement.
2. Detailed placement.
3. Placement legality check.
4. Stima dei parassiti.

È stata caricata la configurazione RC della piattaforma Nangate45 tramite:

```tcl
source "$platform/setRC.tcl"
```

Il global placement è stato configurato con densità target 0.30.

OpenROAD ha segnalato una minimum feasible density di 0.34 e ha adattato il posizionamento a tale limite.

Risultati:

| Metrica | Risultato |
|---|---:|
| Celle piazzate | 173 |
| Placement failures | 0 |
| Diamond move success | 173 |
| Diamond move failure | 0 |
| Displacement medio | 1.0 µm |
| Displacement massimo | 2.5 µm |
| HPWL iniziale | 1252.5 µm |
| HPWL dopo legalization | 1415.7 µm |

La verifica `check_placement` è stata completata senza errori.

Artefatti:

```text
results/register_bank_placed.def
results/register_bank_placed.odb
reports/placement.log
```

---

## 6. D – Clock Tree Synthesis

### Obiettivo

Costruire una rete di distribuzione del clock, collegando i sink del circuito attraverso buffer dedicati.

### Timing constraints

File:

```text
constraints/register_bank.sdc
```

Vincoli principali:

| Vincolo | Valore |
|---|---:|
| Clock period | 10 ns |
| Clock frequency | 100 MHz |
| Clock uncertainty | 0.1 ns |
| Clock transition | 0.1 ns |
| Input delay max | 1 ns |
| Output delay max | 1 ns |
| Output load | 5 fF |

### Clock Tree Synthesis

La CTS è stata configurata utilizzando `CLKBUF_X3`.

Risultati:

| Metrica | Risultato |
|---|---:|
| Clock roots | 1 |
| Clock sinks | 32 |
| Clock buffers inseriti | 5 |
| Clock subnet | 5 |
| Buffer utilizzato | `CLKBUF_X3` |
| Clock topology | H-tree |
| Clock tree depth | 2 |
| Reported setup skew | 0.10 ns |

### Hold timing repair

Dopo la CTS è stata rilevata una violazione hold.

È stata utilizzata:

```tcl
repair_timing -hold
```

OpenROAD ha inserito buffer di ritardo per aumentare il ritardo dei percorsi troppo brevi.

Dopo la riparazione:

- I percorsi hold riportati risultano MET.
- Il worst hold slack è non negativo.
- La verifica interattiva ha riportato un worst hold slack di circa +0.01 ns.
- Il report mostra alcuni valori arrotondati a 0.00 ns.

### Setup timing dopo la riparazione

| Metrica | Risultato |
|---|---:|
| Worst setup slack | +7.66 ns |
| Stato | MET |

Il valore di +7.66 ns è il peggiore riportato nel report completo `setup_after_repair.rpt`.

Artefatti:

```text
results/register_bank_cts.def
results/register_bank_cts.odb
results/register_bank_hold_repaired.def
results/register_bank_hold_repaired.odb

reports/cts_report.rpt
reports/hold_before_repair.rpt
reports/hold_after_repair.rpt
reports/setup_after_repair.rpt
```

---

## 7. E – Routing

### Obiettivo

Realizzare i collegamenti fisici tra le celle e verificare che il layout instradato rispetti le regole della tecnologia.

### Global routing

Sono stati configurati:

- Signal routing: `metal2`–`metal10`.
- Clock routing: `metal4`–`metal10`.

Sono state applicate le regolazioni di capacità previste dalla piattaforma Nangate45:

- 0.5 per `metal2`–`metal3`.
- 0.25 per `metal4`–`metal10`.

Il global routing è stato completato correttamente.

Artefatti:

```text
results/register_bank_global_route.guide
results/register_bank_global_routed.def
results/register_bank_global_routed.odb
```

### Detailed routing

Il detailed routing è stato eseguito partendo dal database globalmente instradato.

Durante il processo, OpenROAD ha ridotto progressivamente le violazioni DRC fino a raggiungere zero.

Risultati finali:

| Metrica | Risultato |
|---|---:|
| Total wire length | 1924 µm |
| Total vias | 1375 |
| DRC violations | 0 |

Distribuzione della lunghezza dei wire:

| Layer | Wire length |
|---|---:|
| metal2 | 796 µm |
| metal3 | 984 µm |
| metal4 | 44 µm |
| metal5 | 98 µm |
| Altri layer | 0 µm |

Sono state inoltre eseguite:

- Verifica delle antenne: zero net violations e zero pin violations.
- Placement check: completato senza errori riportati.

Artefatti:

```text
results/register_bank_detailed_routed.def
results/register_bank_detailed_routed.odb

reports/detailed_route.log
reports/detailed_route_drc.rpt
```

Il report DRC finale è vuoto, coerentemente con il risultato di zero violazioni.

---

## 8. F – Final Reports and GDSII

### Obiettivo

Convertire il layout instradato in formato GDSII e verificarne la geometria.

Database di partenza:

```text
results/register_bank_detailed_routed.odb
```

DEF utilizzato:

```text
results/register_bank_detailed_routed.def
```

Libreria GDS Nangate45:

```text
flow/platforms/nangate45/gds/NangateOpenCellLibrary.gds
```

Technology file KLayout:

```text
flow/platforms/nangate45/FreePDK45.lyt
```

### Stream-out

È stato utilizzato lo script ORFS:

```text
flow/util/def2stream.py
```

È stata creata una copia adattata alla piattaforma Nangate45:

```text
scripts/tools/def2stream_nangate45.py
```

La modifica principale riguarda i percorsi LEF:

```python
layout_options.lefdef_config.lef_files = [
    platform + "/lef/NangateOpenCellLibrary.tech.lef",
    platform + "/lef/NangateOpenCellLibrary.macro.mod.lef"
]
```

È stato inoltre impostato il DBU del reader a:

```python
layout_options.lefdef_config.dbu = 0.0001
```

Questa configurazione permette a KLayout di convertire correttamente le coordinate DEF nel database unit utilizzato dal GDS.

### Nota sulle unità DBU

Il DEF utilizza:

```text
UNITS DISTANCE MICRONS 2000
```

Quindi:

```text
1 DBU = 0.0005 µm
```

Il GDS Nangate45 utilizza:

```text
1 DBU = 0.0001 µm
```

KLayout segnala una differenza tra le unità del DEF e il DBU del reader. Il warning è atteso in questa configurazione: le coordinate vengono convertite durante l'importazione.

La verifica geometrica conferma che il layout mantiene le dimensioni fisiche previste.

### GDSII verification

File generato:

```text
results/register_bank.gds
```

Risultati della verifica:

| Metrica | Risultato |
|---|---:|
| DBU | 0.0001 µm |
| Top cell | `register_bank` |
| Total cells | 19 |
| Top-level instances | 1641 |
| Bounding box | 40.235 × 40.235 µm |
| Geometry check | PASS |

Controlli aggiuntivi:

- Tutte le celle LEF hanno una corrispondenza GDS/OAS.
- Nessuna cella orfana.
- Importazione del GDS completata.
- Dimensioni fisiche coerenti con il die area del DEF.

Il file GDSII è stato quindi generato e verificato geometricamente.

---

## 9. Risultati complessivi

| Fase | Risultato |
|---|---|
| RTL synthesis | 173 celle, 274.246 µm² |
| Floorplanning | Die 40.235 × 40.235 µm |
| Placement | 173 celle, zero placement failures |
| CTS | 5 clock buffers, 32 sinks |
| Hold repair | Tutti i percorsi riportati MET |
| Setup timing | Worst slack +7.66 ns |
| Global routing | Completato |
| Detailed routing | 1924 µm, 1375 vias |
| DRC | 0 violazioni |
| Antenna check | 0 net e pin violations |
| GDSII | Geometria verificata |

### Interpretazione

Il progetto è stato portato dalla netlist sintetizzata a un layout fisico completamente instradato.

La CTS ha creato una rete di distribuzione del clock per tutti i 32 flip-flop.

La riparazione hold ha eliminato le violazioni rilevate dopo la CTS, mantenendo positivi i margini di setup.

Il detailed routing è terminato senza violazioni DRC e il file GDSII è stato generato con dimensioni fisiche coerenti con il floorplan.

I risultati sono relativi a un esercizio didattico con la Nangate45 library e non costituiscono una validazione per la fabbricazione di un chip reale.

---

## 10. Strumenti e concetti appresi

Con questa fase sono stati introdotti i principali concetti di Physical Design:

- Standard-cell library e technology files.
- LEF, Liberty, DEF, ODB e GDSII.
- Core area, die area e utilization.
- Standard-cell placement e legalization.
- Clock Tree Synthesis.
- Clock skew e clock distribution.
- Setup e hold timing.
- Timing repair e buffer insertion.
- Global routing e detailed routing.
- Routing layers e vias.
- DRC e antenna checks.
- Stream-out e verifica geometrica GDSII.

### Ruolo degli strumenti

| Strumento | Ruolo |
|---|---|
| Yosys | Sintesi RTL |
| ABC | Ottimizzazione e technology mapping |
| OpenROAD | Physical Design |
| Nangate45 | Standard-cell library e tecnologia |
| KLayout | GDSII e layout inspection |
| Podman | Ambiente di esecuzione isolato |

---

## 11. Conclusione

La Stage 7 completa il percorso dal design RTL alla realizzazione del layout fisico.

Il flusso ha attraversato tutte le fasi fondamentali:

```text
SystemVerilog RTL
       |
       v
Yosys Synthesis
       |
       v
Technology Mapping
       |
       v
Floorplanning
       |
       v
Placement
       |
       v
Clock Tree Synthesis
       |
       v
Hold Timing Repair
       |
       v
Global Routing
       |
       v
Detailed Routing
       |
       v
GDSII Stream-out
       |
       v
Geometry Verification
```

**Risultato finale:** `register_bank.gds` generato e verificato geometricamente, con routing completato senza violazioni DRC.

La Stage 7 – Physical Design with OpenROAD è completata.
