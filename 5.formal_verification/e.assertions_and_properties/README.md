Exercise E – Assertions and Properties (register_enable)
Obiettivo
L'obiettivo di questa attività è verificare formalmente con SymbiYosys (sby) e il solver Boolector (smtbmc) un registro sincrono con segnale di abilitazione (register_enable), analizzando tre proprietà fondamentali:

Reset sincrono: quando rst è attivo in un ciclo, nel ciclo successivo q deve valere 0.

Mantenimento dello stato con enable disabilitato: quando nel ciclo precedente rst era basso ed enable era basso, q deve mantenere il valore del ciclo precedente.

Raggiungibilità (cover): il registro deve poter raggiungere il valore logico 1.

Durante l'esecuzione sono stati individuati e risolti due problemi: un fallimento di asserzione durante il BMC (step 4) e un errore in fase prep su clock derivato (clk2fflogic / anyseq), seguiti da un fallimento di induzione temporale (UNKNOWN, rc=4) risolvibile allineando la logica temporale e le condizioni di validità.

Struttura del progetto
Plaintext
e.assertions_and_properties/
├── rtl/
│   └── register_enable.sv
├── formal/
│   └── register_enable_formal.sv
├── assertions.sby
└── README.md
Design RTL (register_enable.sv)
Il modulo implementa un flip-flop di tipo D sincrono su posedge clk con reset attivo alto ed enable:

Snippet di codice
module register_enable (
    input  logic clk,
    input  logic rst,
    input  logic enable,
    input  logic d,
    output logic q
);

    always_ff @(posedge clk) begin
        if (rst)
            q <= 1'b0;
        else if (enable)
            q <= d;
    end

endmodule
Comportamento atteso su posedge clk:

rst = 1: azzera q (1'b0).

rst = 0 ed enable = 1: carica d in q.

rst = 0 ed enable = 0: mantiene il valore corrente di q.

Problemi riscontrati e risoluzione
1. Fallimento di asserzione allo step 4 (DONE (FAIL, rc=2))
Nella configurazione iniziale, register_enable_formal.sv usava un clock generato su $global_clock (clk <= !clk) con multiclock on e aggiornava variabili manuali (past_rst, past_enable, past_q con assegnazioni non bloccanti <=) all'interno di always @(posedge clk).

In questo modo:

al primo ciclo (!past_valid), assume(rst) imponeva il reset, ma il campionamento di past_q <= q e l'ordine delle assegnazioni non bloccanti nello stesso posedge clk potevano disallineare il valore di confronto rispetto al ciclo precedente valido;

quando rst tornava basso con enable = 0, il confronto assert(q == past_q) falliva allo step 4 generando trace.vcd e trace_induct.vcd.

2. Errore in prep su clock derivato (DONE (ERROR, rc=16))
Tentando di modificare il testbench e il clock, yosys nella fase prep ha segnalato:

Plaintext
ERROR: derived signal \clk driven by $procdff$53 ($ff) from module register_enable_formal is used as clock, derived clocks are only supported with clk2fflogic.
Con multiclock on, un segnale pilotato da un flip-flop (clk <= !clk) non può essere usato direttamente come clock di un blocco sensibile a posedge clk senza clk2fflogic oppure senza modellare clk come ingresso simbolico (* anyseq *).

3. Induzione temporale non chiusa (DONE (UNKNOWN, rc=4))
Una volta sistemato il clock per far passare prep e il basecase, l'induzione (engine_0.induction) può fallire su uno stato arbitrario non vincolato se le proprietà su $past(...) non sono protette da $past(past_valid) o se la profondità (depth) e la gestione del clock non chiudono l'induzione.

Configurazione e testbench formale
File assertions.sby
Con (* anyseq *) logic clk; e multiclock on:

Ini, TOML
[options]
mode prove
depth 10
multiclock on

[engines]
smtbmc boolector

[script]
read -formal -sv register_enable.sv register_enable_formal.sv
prep -top register_enable_formal

[files]
rtl/register_enable.sv
formal/register_enable_formal.sv
(In alternativa, se si usa un singolo clock senza multiclock on, rimuovere multiclock on o impostare multiclock off e passare clk come porta del modulo formale.)

Testbench register_enable_formal.sv
Snippet di codice
module register_enable_formal;

    (* anyseq *) logic clk;
    (* anyseq *) logic rst;
    (* anyseq *) logic enable;
    (* anyseq *) logic d;

    logic q;
    logic past_valid = 1'b0;

    register_enable dut (
        .clk    (clk),
        .rst    (rst),
        .enable (enable),
        .d      (d),
        .q      (q)
    );

    always_ff @(posedge clk) begin
        past_valid <= 1'b1;

        if (!past_valid) begin
            assume(rst);
        end else if ($past(past_valid)) begin
            // Property 1: reset must clear the register on the next cycle
            if ($past(rst))
                assert(q == 1'b0);

            // Property 2: disabled register must hold its previous value
            if (!$past(rst) && !$past(enable))
                assert(q == $past(q));
        end

        // Property 3: register can reach logic 1
        cover(q == 1'b1);
    end

endmodule
Esecuzione e analisi delle trace
Per lanciare la verifica formale dalla cartella dell'esercizio:

Bash
sby -f assertions.sby
Per ispezionare i controesempi in caso di fallimento di basecase o induction:

Bash
gtkwave assertions/engine_0/trace.vcd
gtkwave assertions/engine_0/trace_induct.vcd
Concetti chiave appresi
Distinguere un bug nel design RTL da un problema di modellazione del clock o di campionamento nel testbench formale.

Comprendere perché in multiclock on un clock pilotato da flip-flop (clk <= !clk) richiede clk2fflogic o un ingresso simbolico (* anyseq *).

Usare $past(...) insieme a past_valid / $past(past_valid) per evitare confronti su campioni non validi.

Interpretare i codici di uscita di SymbiYosys: FAIL (rc=2) per violazione di asserzione, ERROR (rc=16) per errore di elaborazione/script, UNKNOWN (rc=4) quando il basecase passa ma l'induzione non si chiude alla profondità impostata.