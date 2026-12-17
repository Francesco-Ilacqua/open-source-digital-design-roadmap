Ambiente OpenROAD e Physical Design -- Installazione e configurazione
Progetto: open-source-digital-design-roadmap
Sistema host: EndeavourOS (Arch Linux)
Data della documentazione: 16 dicembre 2026

Questo documento riepiloga l'ambiente installato e configurato per
svolgere lo Stage 7 -- Physical Design with OpenROAD. Distingue ciò che
è installato sull'host da ciò che viene eseguito nel container Ubuntu.
1. Architettura dell'ambiente
La configurazione separa gli strumenti già disponibili su EndeavourOS
dagli strumenti OpenROAD che richiedono un ambiente Ubuntu compatibile.
  Componente              Posizione / ambiente                              Ruolo
  OSS CAD Suite           Host: ~/tools/oss-cad-suite                     Yosys e strumenti
RTL/sintesi

  PDK Nangate45           Host:                                             Librerie e viste
~/pdk/NanGate45-Synopsys-Enablement/NanGate45   tecnologiche

  OpenROAD-flow-scripts   Host: ~/tools/OpenROAD-flow-scripts             Flow di riferimento e
(ORFS)                                                                    piattaforma Nangate45

  Podman                  Host: /usr/bin/podman                           Esecuzione del
container

  OpenROAD                Container openroad-ubuntu                       Floorplanning,
placement, CTS, routing
e report
KLayout Python API      Container: /opt/klayout-venv                    Merge DEF + GDS e
generazione GDSII
Il container usa Ubuntu 24.04 per eseguire il pacchetto OpenROAD
precompilato per Ubuntu 24.04. I file del progetto, ORFS e il PDK host
sono montati nel container: non vengono mantenute copie indipendenti di
questi dati.
2. Installazioni sull'host EndeavourOS
2.1 Podman
Podman è stato installato dai repository di Arch Linux:
sudo pacman -S podman
Verifica eseguita:
podman run hello-world
Il test è terminato correttamente.
2.2 OSS CAD Suite
OSS CAD Suite è installato in:
~/tools/oss-cad-suite
Per attivare gli strumenti nella shell corrente:
source ~/tools/oss-cad-suite/environment
La sintesi del design register_bank viene eseguita sull'host con
Yosys, usando il Liberty Nangate45. Esempio, dalla directory
a.openroad_introduction:
source ~/tools/oss-cad-suite/environment
yosys -s scripts/synth.ys 2>&1 | tee reports/synthesis.log
2.3 PDK Nangate45
Il PDK è presente sull'host in:
/home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45
Viste utilizzate nel progetto:
- Liberty: lib/NangateOpenCellLibrary_typical.lib
- LEF tecnologico: lef/NangateOpenCellLibrary.tech.lef
- LEF celle standard: lef/NangateOpenCellLibrary.macro.mod.lef
- Modelli RC: directory qrc/
Il PDK host non è stato copiato sopra la piattaforma Nangate45 inclusa
in ORFS. Si utilizzano le viste della piattaforma ORFS per il flow
OpenROAD, mantenendo il PDK host disponibile per la sintesi Yosys.
2.4 OpenROAD-flow-scripts
Repository clonato in:
~/tools/OpenROAD-flow-scripts
La piattaforma Nangate45 usata dal flow si trova in:
~/tools/OpenROAD-flow-scripts/flow/platforms/nangate45
Contiene, tra gli altri:
- config.mk
- lef/
- lib/
- gds/
- FreePDK45.lyt
- setRC.tcl
- fastroute.tcl
- tapcell.tcl
- global_connect.tcl
La configurazione config.mk definisce i file tecnologici e le viste
usate dal flow, tra cui GDS_FILES e KLAYOUT_TECH_FILE.
3. Immagine container Ubuntu 24.04
3.1 Pacchetto OpenROAD
È stato scaricato il pacchetto Debian precompilato:
/home/fx/Scaricati/openroad_26Q2-1164-g08f67ee5ec_amd64-ubuntu-24.04.deb
Il pacchetto non è stato eseguito direttamente su EndeavourOS a causa
delle dipendenze binarie non disponibili nell'ambiente host. È stato
quindi installato in un container Ubuntu 24.04.

L'immagine container configurata si chiama:
openroad-ubuntu:configured
Durante la preparazione sono state installate le dipendenze:
ca-certificates
libqt5charts5
libyaml-cpp0.8
python3.12
tcl-tclreadline
Poi è stato installato il pacchetto OpenROAD:
apt-get install -y /tmp/openroad.deb
Versione verificata:
OpenROAD 26Q2-1164-g08f67ee5ec
OpenROAD è stato verificato anche con openroad -exit; la build riporta
il supporto +GPU +GUI +Python.
3.2 Container persistente
Il container persistente si chiama openroad-ubuntu, con hostname
openroad.

È stato creato con:
podman run -d \
  --name openroad-ubuntu \
  --hostname openroad \
  -v /home/fx/tools/OpenROAD-flow-scripts:/opt/OpenROAD-flow-scripts:Z \
  -v /home/fx/Projects/verilog_1/open-source-digital-design-roadmap:/workspace/roadmap:Z \
  -v /home/fx/pdk/NanGate45-Synopsys-Enablement/NanGate45:/opt/pdk/Nangate45:Z \
  openroad-ubuntu:configured \
  sleep infinity
I mount hanno questo significato:
  Host                                                        Container                      Contenuto
  ~/tools/OpenROAD-flow-scripts                             /opt/OpenROAD-flow-scripts   ORFS e piattaforme

  ~/Projects/verilog_1/open-source-digital-design-roadmap   /workspace/roadmap           Repository della
roadmap
~/pdk/NanGate45-Synopsys-Enablement/NanGate45             /opt/pdk/Nangate45           PDK host
Il suffisso :Z configura l'etichettatura SELinux privata del mount per
Podman.

Comandi utili:
# Avviare il container se è fermo
podman start openroad-ubuntu

# Controllare lo stato
podman ps -a

# Versione OpenROAD
podman exec openroad-ubuntu openroad -version

# Aprire una shell nel container
podman exec -it openroad-ubuntu bash
Il container in passato è terminato con exit code 137 dopo un periodo di
inattività; è stato riavviato con podman start. I file del repository
restano sull'host grazie ai bind mount.
4. KLayout e modulo Python pya
KLayout serve nel passaggio finale di stream-out: lo script ORFS
def2stream.py usa la sua API Python per importare il DEF, unire i GDS
delle celle e scrivere il GDS finale.
4.1 Pacchetto KLayout
Nel container Ubuntu è stato installato KLayout dai repository Ubuntu
24.04:
podman exec -u 0 openroad-ubuntu \
  bash -c 'apt-get update && apt-get install -y klayout'
Versione verificata:
KLayout 0.28.16
Il comando python3 -c "import pya" con il Python di sistema non ha
funzionato: il pacchetto KLayout installato tramite apt non espone
necessariamente pya al Python di sistema. Per questo test non si deve
usare /usr/bin/python3.
4.2 Virtual environment dedicato
È stato creato un ambiente virtuale isolato nel container:
podman exec -u 0 openroad-ubuntu bash -c '
apt-get install -y python3-venv
python3 -m venv /opt/klayout-venv
/opt/klayout-venv/bin/pip install --upgrade pip
/opt/klayout-venv/bin/pip install klayout
'
Verifica riuscita:
podman exec openroad-ubuntu /opt/klayout-venv/bin/python -c '
import pya
print("pya loaded:", pya.__file__)
print("KLayout Python API ready")
'
Output verificato:
pya loaded: /opt/klayout-venv/lib/python3.12/site-packages/pya/__init__.py
KLayout Python API ready
Interprete da usare per def2stream.py:
/opt/klayout-venv/bin/python
Non usare il Python di sistema per questo script.
5. Esecuzione degli strumenti nel container
Per eseguire OpenROAD su uno script Tcl del progetto:
podman exec \
  -w /workspace/roadmap/7.physical_design_openroad/a.openroad_introduction \
  openroad-ubuntu \
  openroad -exit scripts/NOME_SCRIPT.tcl
Per ottenere log sul filesystem host, si può redirigere l'output dalla
shell host:
podman exec \
  -w /workspace/roadmap/7.physical_design_openroad/a.openroad_introduction \
  openroad-ubuntu \
  openroad -exit scripts/NOME_SCRIPT.tcl \
  2>&1 | tee reports/NOME_SCRIPT.log
Per una sessione interattiva OpenROAD:
podman exec -it \
  -w /workspace/roadmap/7.physical_design_openroad/a.openroad_introduction \
  openroad-ubuntu \
  openroad -no_init
L'opzione -no_init apre l'interprete senza eseguire la normale
inizializzazione automatica; -it mantiene il terminale interattivo.
Non aggiungere -exit se si vuole restare al prompt Tcl.
6. Design e directory dello Stage 7
Il design usato per gli esercizi è register_bank, un banco di quattro
registri da 8 bit:
- 32 bit complessivi di stato;
- reset sincrono attivo alto;
- write enable;
- indirizzo a 2 bit;
- ingresso dati a 8 bit;
- uscita dati combinatoria a 8 bit.
La struttura dello Stage 7 è:
7.physical_design_openroad/
├── a.openroad_introduction/
├── b.floorplanning/
├── c.placement/
├── d.clock_tree_synthesis/
├── e.routing/
└── f.final_reports_and_gds/
Nella directory a.openroad_introduction/ sono presenti le aree:
constraints/
lib/
netlist/
reports/
results/
rtl/
scripts/
Il flusso già eseguito nella directory A comprende:
1. sintesi Yosys e mapping su Nangate45;
2. caricamento e linking del netlist in OpenROAD;
3. floorplanning e assegnazione dei pin;
4. global e detailed placement;
5. clock tree synthesis;
6. riparazione delle violazioni hold;
7. global routing;
8. detailed routing;
9. preparazione dei report finali e stream-out GDSII.
7. Stato verificato del flow fisico
I risultati seguenti sono quelli osservati durante l'esecuzione degli
esercizi, non una dichiarazione di sign-off industriale.
7.1 Sintesi e linking
Il netlist mappato è stato caricato e collegato correttamente in
OpenROAD. Il report iniziale riportava:
- 173 istanze;
- 32 istanze sequenziali;
- area totale celle: circa 274.25 µm².
7.2 Floorplanning e placement
Il floorplan ha prodotto:
- die: circa 40.235 × 40.235 µm;
- core: circa 30.02 × 29.40 µm;
- area core: circa 882.588 µm²;
- utilizzo effettivo iniziale: circa 31.1%.
Il placement dettagliato è terminato senza errori di legalizzazione. Il
target di densità richiesto era 0.30; OpenROAD ha segnalato una densità
minima fattibile di circa 0.34.
7.3 CTS e hold repair
La CTS ha rilevato 32 sink di clock e creato:
- 5 clock buffer;
- 5 clock net;
- topologia H-tree a profondità 2;
- skew di setup riportato di circa 0.10 ns.
Dopo CTS è stata rilevata una violazione hold. È stata eseguita la
riparazione con repair_timing -hold e successiva legalizzazione.

La verifica post-riparazione ha riportato:
- worst hold slack: circa +0.01 ns;
- setup slack: circa +8.45 ns.
Questi valori sono riferiti alle condizioni e alle stime parassite usate
nell'esercizio.
7.4 Routing
Il global routing è terminato correttamente e ha prodotto il file guide.

Il detailed routing è terminato con:
Number of violations = 0
Complete detail routing
Il report DRC del detailed routing non conteneva violazioni. La
lunghezza totale dei wire riportata era circa 1924 µm, distribuita
principalmente su metal2 e metal3. Il controllo antenna ha riportato
zero net violations e zero pin violations. Il controllo placement non ha
segnalato errori.
8. Stream-out GDSII: stato e avvertenze
La piattaforma ORFS Nangate45 fornisce:
/opt/OpenROAD-flow-scripts/flow/platforms/nangate45/gds/NangateOpenCellLibrary.gds
/opt/OpenROAD-flow-scripts/flow/platforms/nangate45/FreePDK45.lyt
Il DEF instradato usato come input è:
results/register_bank_detailed_routed.def
Lo script ORFS utilizzato è:
/opt/OpenROAD-flow-scripts/flow/util/def2stream.py
Il comando di stream-out eseguito è:
podman exec openroad-ubuntu bash -c '
cd /workspace/roadmap/7.physical_design_openroad/a.openroad_introduction

export GDS_ALLOW_EMPTY="fakeram.*"

/opt/klayout-venv/bin/python \
  /opt/OpenROAD-flow-scripts/flow/util/def2stream.py \
  --design-name register_bank \
  --in-def results/register_bank_detailed_routed.def \
  --in-files /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/gds/NangateOpenCellLibrary.gds \
  --out-file results/register_bank.gds \
  --tech-file /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/FreePDK45.lyt
'
Lo script ha riportato:
[INFO] All LEF cells have matching GDS/OAS cells
[INFO] No orphan cells in the final layout
Sono però comparsi warning durante la lettura del DEF:
Warning: Invalid via name: via2_5
Warning: Invalid via name: via1_4
Le via via1_4 e via2_5 sono effettivamente presenti nel LEF
tecnologico Nangate45:
VIA via1_4 DEFAULT
END via1_4

VIA via2_5 DEFAULT
END via2_5
Nel DEF instradato sono usate, per esempio, in connessioni
NEW metal2 ... via2_5 e NEW metal1 ... via1_4.

Conclusione sul GDS: il merge delle celle standard è riuscito, ma i
warning sulle via non sono ancora stati risolti. La presenza delle
definizioni nel LEF non dimostra da sola che KLayout abbia importato
correttamente le geometrie delle via dal DEF. Il file GDS generato non
deve quindi essere considerato ancora validato. Prima di dichiarare
concluso lo stream-out occorre indagare la lettura delle via,
controllare la geometria risultante e verificare il file con gli
strumenti KLayout.
9. Comandi rapidi di manutenzione
# Stato container
podman ps -a

# Riavvio container
podman start openroad-ubuntu

# Versione OpenROAD
podman exec openroad-ubuntu openroad -version

# Versione KLayout
podman exec openroad-ubuntu klayout -v

# Verifica API Python KLayout
podman exec openroad-ubuntu /opt/klayout-venv/bin/python -c \
  'import pya; print(pya.__file__)'

# Aprire una shell Ubuntu nel container
podman exec -it openroad-ubuntu bash

# Elencare le immagini Podman
podman images
10. Note di riproducibilità
- Il container dipende dall'immagine locale
  openroad-ubuntu:configured e dai mount host elencati sopra.
- Il repository ORFS è montato dall'host: aggiornamenti o modifiche
  sul filesystem host sono visibili nel container.
- Il PDK host è montato in /opt/pdk/Nangate45, ma il flow OpenROAD
  descritto usa la piattaforma ORFS in
  /opt/OpenROAD-flow-scripts/flow/platforms/nangate45.
- L'ambiente virtuale KLayout è nel filesystem interno del container,
  non in un bind mount. Se si elimina e ricrea il container da zero,
  occorre ricreare /opt/klayout-venv e reinstallare klayout.
- I file di progetto e i risultati nella directory della roadmap sono
  persistenti sull'host grazie al bind mount.
- I risultati sono didattici e dipendono da versioni, vincoli SDC,
  libreria e stime RC adottate. Non equivalgono a una verifica
  sign-off di produzione.
Stato complessivo: ambiente host/container configurato; flow fisico
fino al detailed routing eseguito; generazione GDS avviata, ma
validazione delle via ancora aperta.