# RV32I CS Registers — Verification Report

## 1. Overview

**DUT:** `rv32i_cs_registers`
**RTL:** `RTL/rv32i_cs_registers.v`
**Testbench:** `SV_tb/`
**Simulation framework:** QuestaSim
**Runner:** `scripts/run_sim.py`
**Verification status:** PASS
**RTL modifications:** None

The verification covers machine-mode CSR functionality, exception and interrupt state handling, return-from-trap behavior, and performance-counter control and operation.

Two configurations were tested:

- Default configuration: `N_PERF_CNT=2`
- Extended configuration: `N_PERF_CNT=11`

Both configurations used seed 42 and 2,000 randomized transactions in addition to the directed sequences.

## 2. DUT Functionality Reviewed

The RTL review covered:

- Machine CSRs: `mstatus`, `mtvec`, `mepc`, `mcause`, and `mhartid`.
- CSR operations: WRITE, SET, CLEAR, and NONE.
- Exception state saving, including MIE/MPIE handling and cause capture.
- `mret` restoration behavior.
- Performance-counter event selection and counting.
- Performance-counter enable and mode registers.
- Counter read/write behavior, saturation, and wrapping.
- Implemented and unimplemented performance-counter address handling.

The default configuration implements two performance-counter event slots. The extended configuration enables all eleven supported slots.

## 3. Testbench Architecture Reviewed

The existing SystemVerilog environment was inspected:

- `Csr_Assertions.sv`
- `Csr_Coverage.sv`
- `Csr_Driver.sv`
- `Csr_Env.sv`
- `Csr_Generator.sv`
- `Csr_interface.sv`
- `Csr_Monitor.sv`
- `Csr_Scoreboard.sv`
- `Csr_tb_cfg.svh`
- `Csr_tb_top.sv`
- `Csr_Transaction.sv`

The generator includes directed CSR accesses, exception-save sequences, `mret`, performance-counter configuration, event generation, counter reads and writes, and randomized transactions.

The monitor samples DUT activity and forwards transactions to the scoreboard and functional coverage collector.

## 4. Simulation Configuration and Results

### 4.1 Default configuration — two performance counters

Command:

```bash
python3 scripts/run_sim.py --clean --seed 42
```

Configuration:

- `N_PERF_CNT=2`
- Seed: 42
- Randomized transactions: 2,000

Results:

| Item | Result |
|---|---:|
| Compilation | PASS |
| Total monitored samples | 2,391 |
| Scoreboard passes | 2,391 |
| Scoreboard failures | 0 |
| CSR reads | 1,749 |
| Functional covergroup | 100% |
| Overall test result | PASS |

The testbench reported `TEST PASSED`.

### 4.2 Coverage-enabled default configuration

Command:

```bash
python3 scripts/run_sim.py --clean --seed 42 --cov
```

Results:

- Compilation successful.
- Simulation passed.
- Scoreboard: 2,391 pass, 0 fail.
- CSR reads: 1,749.
- Functional covergroup: 100%.
- Assertion failures: 0.
- All four cover directives covered.

### 4.3 Extended configuration — eleven performance counters

Command:

```bash
python3 scripts/run_sim.py --clean --seed 42 --cov --ncnt 11
```

Configuration:

- `N_PERF_CNT=11`
- Seed: 42
- Randomized transactions: 2,000

Results:

| Item | Result |
|---|---:|
| Compilation | PASS |
| Total monitored samples | 2,436 |
| Scoreboard passes | 2,436 |
| Scoreboard failures | 0 |
| CSR reads | 1,790 |
| Functional covergroup | 100% |
| Overall test result | PASS |

The testbench reported `TEST PASSED`.

## 5. Assertion Results

The assertion suite contains nine assertions.

| Assertion | Failures | Passes |
|---|---:|---:|
| `a_save_mie` | 0 | 1 |
| `a_save_mpie` | 0 | 1 |
| `a_save_cause` | 0 | 1 |
| `a_save_if_pc` | 0 | 1 |
| `a_save_id_pc` | 0 | 1 |
| `a_mret` | 0 | 1 |
| `a_mtvec_ro` | 0 | 1 |
| `a_no_x_read` | 0 | 1 |
| `a_mstatus_mpp` | 0 | 1 |

**Assertion coverage:** 9/9 (100%)
**Assertion failures:** 0

The four cover directives also achieved 100% coverage:

- `c_save`
- `c_mret`
- `c_sat`
- `c_csrrc`

## 6. Functional Coverage

The functional coverage collector contains seven coverpoints/crosses:

- `cp_addr`
- `cp_op`
- `cp_exc`
- `cp_mie`
- `cp_sat`
- `x_addr_op`
- `x_exc_mie`

For the eleven-counter configuration:

| Item | Result |
|---|---:|
| Covergroups | 1 |
| Coverpoints/crosses | 7 |
| Functional coverage bins | 121 |
| Covered bins | 121 |
| Missing bins | 0 |
| Functional coverage | 100% |

The functional coverage report is generated at:

```text
sim/coverage.txt
sim/covhtmlreport/index.html
```

## 7. DUT RTL Code Coverage

The following metrics are taken from the Questa coverage report for the actual DUT instance:

```text
/Csr_tb_top/dut
```

They are not testbench class coverage figures.

### 7.1 Coverage comparison

| Coverage metric | N_PERF_CNT=2 | N_PERF_CNT=11 |
|---|---:|---:|
| Branch | 92.42% (61/66) | 92.42% (61/66) |
| Condition | 100% (11/11) | 100% (11/11) |
| Expression | 100% (10/10) | 100% (10/10) |
| Statement | 100% (95/95) | 100% (94/94) |
| Toggle | 80.05% (546/682) | 80.82% (624/772) |

### 7.2 Branch coverage

Five branch bins remain uncovered in both configurations.

The default two-counter report identifies uncovered branch activity at RTL lines:

- 107
- 126
- 241
- 257
- 266

These bins should be reviewed against the corresponding RTL branches before deciding whether additional stimulus is appropriate. No changes were made solely to increase branch coverage.

### 7.3 Toggle coverage

Toggle coverage increased from 80.05% to 80.82% when all eleven performance-counter slots were enabled.

The eleven-counter report records:

- Total toggle bins: 772
- Covered toggle bins: 624
- Uncovered toggle bins: 148

Some signals have no observed transitions, including entries in `PCCR_in`, `PCCR_inc`, `PCCR_inc_q`, `perf_events`, `pi`, and `ri`. These are recorded as coverage observations; their significance requires RTL-level review.

## 8. Testbench Limitations and Observations

1. **Scoreboard self-resynchronization:** The scoreboard can update its expected reference values using DUT read data after certain read mismatches. This behavior can mask subsequent errors in the affected state and weakens the independence of later comparisons. A passing scoreboard result should therefore not be interpreted as complete proof of correctness.

2. **Default performance-counter configuration:** The default regression enables only two performance-counter slots. The additional eleven-counter regression provides broader configuration coverage.

3. **Uncovered branch bins:** Five branch bins remain uncovered. Their reachability and relevance should be assessed against the RTL.

4. **Toggle coverage:** Toggle coverage is below 100%. Some reported signals do not transition during the tested sequences.

5. **Assertion scope:** The existing assertions cover selected CSR state transitions and read behavior. They do not constitute exhaustive formal verification of the DUT.

6. **Compilation warning:** The default regression produced a Questa `
