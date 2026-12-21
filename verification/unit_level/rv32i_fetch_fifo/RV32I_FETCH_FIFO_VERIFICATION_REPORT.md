# RV32I Fetch FIFO Verification Report

## 1. Module Overview

- **Module:** `rv32i_fetch_fifo`
- **RTL:** `RTL/rv32i_fetch_fifo.v`
- **Testbench top:** `Fifo_tb_top`
- **Verification methodology:** SystemVerilog class-based testbench
- **Simulator:** QuestaSim
- **Random seed:** 42
- **Random transactions:** 2,000
- **DUT modifications:** None

The verification environment uses a transaction generator, driver, monitor, independent instruction-stream scoreboard, functional coverage collector, and bound SystemVerilog assertions.

## 2. Verification Objectives

The testbench verifies:

- FIFO input readiness and buffering behavior.
- Instruction ordering and output address correctness.
- Correct handling of compressed (16-bit) and standard (32-bit) instructions.
- Aligned and unaligned instruction fetches.
- Stored-data and input-bypass output paths.
- Output stalls and handshakes.
- FIFO filling and draining.
- Clear operations and recovery after clear.
- Correct behavior during directed and randomized stimulus.

## 3. Regression Results

### 3.1 Baseline Regression

Command:

```bash
python3 scripts/run_sim.py --clean --seed 42
```

**Result: PASS**

### 3.2 Coverage-Enabled Regression

Command:

```bash
python3 scripts/run_sim.py --clean --seed 42 --cov
```

**Result: PASS**

Both regressions completed successfully using the same seed and transaction count.

### 3.3 Simulation Statistics

| Metric | Result |
|---|---:|
| Directed transactions | 669 |
| Random transactions | 2,000 |
| Generated transactions | 2,669 |
| Driver transactions | 2,669 |
| Monitor samples | 2,675 |
| Scoreboard samples | 2,675 |
| Scoreboard passes | 2,675 |
| Scoreboard failures | 0 |
| Instructions checked | 1,312 |
| Compressed instructions | 464 |
| Clear operations | 104 |

The monitor and scoreboard also process six post-generation idle/drain samples.

**Scoreboard result: TEST PASSED**

No instruction address, validity, or instruction-data mismatches were reported.

## 4. Functional Coverage

The Questa functional coverage report recorded:

**24/24 bins covered — 100%**

| Coverpoint / Cross | Covered bins | Coverage |
|---|---:|---:|
| Clear | 2/2 | 100% |
| Input handshake states | 4/4 | 100% |
| Output handshake states | 3/3 | 100% |
| Instruction types | 4/4 | 100% |
| Stored / bypass paths | 2/2 | 100% |
| Ready transitions | 2/2 | 100% |
| Instruction type × storage path | 7/7 | 100% |
| **Total** | **24/24** | **100%** |

### 4.1 Instruction-Type Coverage

| Instruction type | Hits |
|---|---:|
| Aligned 32-bit | 391 |
| Aligned 16-bit | 232 |
| Unaligned 32-bit | 457 |
| Unaligned 16-bit | 232 |

### 4.2 Output-Path Coverage

| Output path | Hits |
|---|---:|
| Bypass | 436 |
| Stored | 876 |

The cross coverage exercised all seven legal instruction-type and storage-path combinations. The unaligned 16-bit bypass combination was explicitly excluded by the coverage model.

## 5. Assertion Results

The bound assertion module reported:

**7/7 assertions covered, zero failures.**

| Assertion | Description | Failures |
|---|---|---:|
| `a_ready` | Input-ready behavior | 0 |
| `a_ordered` | FIFO valid-bit ordering | 0 |
| `a_no_overflow` | Overflow protection | 0 |
| `a_clear` | Clear behavior | 0 |
| `a_hold` | Output stability during stalls | 0 |
| `a_halfword` | Halfword-aligned output address | 0 |
| `a_no_x` | Known output values when valid | 0 |

### 5.1 Assertion Cover Directives

All three cover directives were exercised:

| Cover directive | Hits |
|---|---:|
| `c_full` | 236 |
| `c_bypass` | 219 |
| `c_unaligned` | 457 |

No assertion failures were reported.

## 6. DUT Code Coverage

The following values are from the DUT instance `/Fifo_tb_top/dut`, not the testbench compilation unit.

| Coverage metric | Hits | Total | Coverage |
|---|---:|---:|---:|
| Statement | 80 | 80 | 100% |
| Branch | 32 | 32 | 100% |
| Condition | 2 | 2 | 100% |
| Expression | 9 | 9 | 100% |
| Toggle | 268 | 402 | 66.66% |

### 6.1 Toggle Coverage Analysis

The uncovered toggle bins were reported for:

- `addr_next[0-1]`
- `addr_next[16-31]`
- `i[0-31]`
- `out_addr_o[0]`
- `out_addr_o[16-31]`

The observed gaps are consistent with the current stimulus and implementation:

- Address bit 0 remains zero because fetch addresses are halfword-aligned.
- Upper address bits are not varied by the selected target-address range.
- The loop index `i` is a procedural variable rather than a functional datapath signal.

These bins are documented as toggle-coverage limitations. They do not indicate a demonstrated functional failure. The available coverage report does not establish that every uncovered bit is structurally constant.

**Toggle coverage is therefore reported as 66.66%, not 100%.**

## 7. Testbench Coverage Notes

The separate testbench compilation unit `/rv32i_fetch_fifo_v_unit` reports 82% branch coverage and 36.36% condition coverage.

These figures include generator,
