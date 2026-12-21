# RV32I IF Stage Verification Report

## 1. Overview

**DUT:** `rv32i_if_stage`
**Verification environment:** SystemVerilog testbench with QuestaSim
**Testbench top:** `If_tb_top`
**Regression seed:** 42
**Random transactions:** 2000
**Result:** PASS

The verification covers the instruction-fetch stage and its integrated submodules:

- `rv32i_if_stage`
- `rv32i_prefetch_buffer`
- `rv32i_fetch_fifo`
- `rv32i_compressed_decoder`

The testbench exercises instruction requests, memory grant and response timing, PC redirection, exception and debug PC selection, pipeline stalls, instruction clearing, compressed instruction decoding, and instruction delivery to the ID stage.

## 2. Testbench Architecture

The verification environment consists of:

- **If_Transaction:** Defines randomized transaction fields, constraints, and deterministic instruction-memory data generation.
- **If_Generator:** Generates randomized and directed instruction-fetch scenarios.
- **If_Driver:** Drives DUT inputs and models instruction-memory grant and response behavior.
- **If_Monitor:** Observes DUT activity and collects transactions.
- **If_Scoreboard:** Checks observed behavior against the reference model.
- **If_Coverage:** Collects functional coverage.
- **If_Assertions:** Contains SystemVerilog assertions for interface and pipeline behavior.
- **If_Env:** Connects and coordinates the verification components.
- **If_tb_top:** Instantiates the DUT and verification environment.

The simulation runner is `scripts/run_sim.py`.

## 3. Verification Execution

Baseline regression:

```bash
python3 scripts/run_sim.py --clean --seed 42
```

Coverage-enabled regression:

```bash
python3 scripts/run_sim.py --clean --seed 42 --cov
```

Both runs completed successfully.

The directed stimulus includes:
- PC redirection and exception-related scenarios.
- Pipeline halt and ID-stage stall scenarios.
- Compressed instruction decoding cases.
- Compressed shift, arithmetic, logical, jump, and illegal-instruction cases.
- Directed instruction-memory words to exercise decoder paths, including C.OR and illegal C.EBREAK.

## 4. Regression Results

Coverage-enabled regression summary:

| Metric | Result |
|---|---:|
| Generated transactions | 2571 |
| Driven transactions | 2571 |
| Monitored transactions | 2584 |
| Scoreboard transactions | 2584 |
| Memory grants | 1247 |
| Memory responses | 1247 |
| Scoreboard passes | 2584 |
| Scoreboard failures | 0 |
| Instructions checked | 1264 |
| Compressed instructions | 487 |
| PC-set events | 163 |

**Scoreboard result:** 2584/2584 passed.

The testbench reported:

```text
[SCB] TEST PASSED
[COV] coverage = 100.00 %
```

The 100% figure above represents the testbench functional coverage metric, not RTL code coverage.

## 5. Assertion Results

All nine assertions passed without failures.

| Assertion | Failures | Passes |
|---|---:|---:|
| a_req_low_halts | 0 | 1 |
| a_if_valid_cond | 0 | 1 |
| a_id_load | 0 | 1 |
| a_id_clear | 0 | 1 |
| a_id_hold | 0 | 1 |
| a_branch_on_set | 0 | 1 |
| a_imiss | 0 | 1 |
| a_busy | 0 | 1 |
| a_halfword_pc | 0 | 1 |
| **Total** | **0** | **9** |

All three cover directives were hit:

- `c_stall`
- `c_halt`
- `c_b2b`

**Assertion coverage:** 9/9 (100%)
**Directive coverage:** 3/3 (100%)

## 6. DUT RTL Code Coverage

### 6.1 IF Stage — `rv32i_if_stage`

Instance: `/If_tb_top/dut`

| Coverage metric | Covered | Total | Percentage |
|---|---:|---:|---:|
| Branches | 27 | 28 | 96.42% |
| Conditions | 2 | 3 | 66.66% |
| Expressions | 6 | 6 | 100% |
| Statements | 44 | 44 | 100% |
| Toggles | 556 | 610 | 91.14% |

**Uncovered items and observations:**

1. The default branch of the PC mux case statement at RTL line 75 was not exercised. All five defined PC mux selections were covered.
2. One condition term at line 119, `req_i == 0`, was not independently covered. The transaction constraint `!req_i -> halt_if_i` prevents `req_i` from being zero while `halt_if_i` is zero. Consequently, this condition term is masked by the stimulus constraint.
3. The remaining toggle misses include fixed/alignment-related address bits and unobserved offset-FSM state transitions.

All executable statements and expressions were covered.

### 6.2 Compressed Decoder — `rv32i_compressed_decoder`

Instance: `/If_tb_top/dut/compressed_dec_i`

| Coverage metric | Covered | Total | Percentage |
|---|---:|---:|---:|
| Branches | 65 | 67 | 97.01% |
| Conditions | 16 | 16 | 100% |
| Expressions | 1 | 1 | 100% |
| Statements | 45 | 46 | 97.82% |
| Toggles | 66 | 66 | 100% |

**Uncovered items and observations:**

1. The default branch at RTL line 158 is not reachable because the corresponding 3-bit selector has all eight possible values explicitly handled.
2. The implicit no-match branch of the `case (instr_i[11:10])` statement at line 70 is not reachable because the 2-bit selector has all four possible values explicitly handled
