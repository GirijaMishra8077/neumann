# RV32I Prefetch Buffer Verification Report

## 1. Overview

| Item | Details |
|---|---|
| DUT | `rv32i_prefetch_buffer` |
| RTL | `RTL/rv32i_prefetch_buffer.v` |
| Submodule | `rv32i_fetch_fifo` |
| Testbench | SystemVerilog class-based testbench |
| Simulator | QuestaSim |
| Test runner | `scripts/run_sim.py` |
| Random seed | 42 |
| Random transactions | 2,000 |
| Verification status | PASS |

The prefetch buffer controls instruction-memory requests, handles grant and response handshakes, supports branch redirection and abort behavior, and supplies instructions to the fetch FIFO.

## 2. Verification Environment

The testbench contains:

- Generator: directed and constrained-random stimulus.
- Driver: drives DUT inputs and models memory grant/response behavior.
- Monitor: samples DUT interface activity.
- Scoreboard: checks delivered instruction addresses and data.
- Functional coverage: tracks request, response, branch, output-handshake and instruction-format scenarios.
- Assertions: checks key request, address, busy and FSM properties.

The runner compiles the fetch FIFO RTL, prefetch buffer RTL, interface, assertion module and testbench top. It uses `-mfcu` to support the bound assertion module.

## 3. Baseline Regression

Command:

```bash
python3 scripts/run_sim.py --clean --seed 42
```

Results:

| Metric | Result |
|---|---:|
| Random transactions | 2,000 |
| Directed cycles | 744 |
| Generated transactions | 2,744 |
| Driven transactions | 2,744 |
| Monitor samples | 2,757 |
| Scoreboard samples | 2,757 |
| Scoreboard passes | 2,757 |
| Scoreboard failures | 0 |
| Memory grants | 1,159 |
| Memory responses | 1,159 |
| Instructions checked | 1,152 |
| Compressed instructions | 405 |
| Branches | 157 |

**Result: PASS**

All monitored scoreboard samples passed. Memory grant and response counts matched, indicating that all granted requests were serviced during this regression.

## 4. Assertion Verification

All eight assertions reported zero failures.

| Assertion | Purpose | Failures |
|---|---|---:|
| `a_branch_needs_req` | Branch request requires `req_i` | 0 |
| `a_busy` | Checks busy output against FSM/request state | 0 |
| `a_wait_gnt_req` | Request remains asserted while waiting for grant | 0 |
| `a_wait_gnt_addr` | Address stability while waiting for grant | 0 |
| `a_branch_addr` | Branch request uses branch target address | 0 |
| `a_grant_next` | Granted request transitions to `WAIT_RVALID` | 0 |
| `a_abort` | Branch during outstanding fetch enters `WAIT_ABORTED` | 0 |
| `a_idle_quiet` | No request is issued from idle without a request | 0 |

### Assertion coverage

| Cover property | Hits |
|---|---:|
| `c_aborted` | 124 |
| `c_wait_gnt` | 433 |
| `c_b2b` | 724 |

All three assertion cover properties were exercised.

**Assertion result: 8/8 passed, zero failures.**

## 5. Functional Coverage

The functional covergroup achieved 100% coverage.

| Coverpoint / Cross | Covered bins | Total bins | Coverage |
|---|---:|---:|---:|
| Branch | 2 | 2 | 100% |
| Memory request state | 3 | 3 | 100% |
| Response valid | 2 | 2 | 100% |
| Output handshake | 3 | 3 | 100% |
| Instruction kind | 4 | 4 | 100% |
| Branch context | 3 | 3 | 100% |
| Request/grant/response cross | 6 | 6 | 100% |
| **Total** | **23** | **23** | **100%** |

All instruction-format bins were exercised:

- Aligned 32-bit instruction.
- Aligned compressed instruction.
- Unaligned 32-bit instruction.
- Unaligned compressed instruction.

All branch-context, request-state, response and output-handshake bins were also covered.

## 6. DUT Code Coverage

The following figures are specifically for `/Pref_tb_top/dut`, corresponding to `rv32i_prefetch_buffer.v`.

| Coverage metric | Covered | Total | Coverage |
|---|---:|---:|---:|
| Branch | 37 | 37 | 100% |
| Condition | 6 | 6 | 100% |
| Expression | 2 | 2 | 100% |
| FSM states | 4 | 4 | 100% |
| FSM transitions | 8 | 10 | 80% |
| Statement | 45 | 45 | 100% |
| Toggle | 222 | 344 | 64.53% |

### FSM coverage

All four FSM states were visited:

- `IDLE`
- `WAIT_GNT`
- `WAIT_RVALID`
- `WAIT_ABORTED`

Eight of ten reported transitions were covered.

Uncovered transitions:

1. `WAIT_GNT → IDLE`
2. `WAIT_ABORTED → IDLE`

These transitions correspond to the default-state recovery path. They are not part of the normal request/grant/response progression exercised by the testbench. They are documented as uncovered defensive/default transitions; no RTL modification was made solely to increase transition coverage.

### Toggle coverage limitations

DUT toggle coverage was 64.53%.

The report identifies untoggled address-related signals/bits, including:

- `addr_o[0]`
- `addr_o[18:31]`
- `fetch_addr[0:1]`
- `fetch_addr[18:31]`
- `instr_addr_o[0]`
- `instr_addr_o[18:31]`
- `instr_addr_q[0]`
- `instr_addr_q[18:31]`

The transaction constraints force `addr_i[0] = 0` and `addr_i[31:18] = 0`. These restrictions explain much of the missing address-bit activity. The report does not establish that every untoggled node is structurally constant.

No RTL changes were made to artificially increase toggle coverage.

## 7. Testbench Coverage Interpretation

The Questa coverage report also contains a separate compilation-unit entry named `/rv32i_fetch_fifo_v_unit`, which includes testbench classes.

Its reported metrics include:

- Statement coverage: 240/249 = 96.38%.
- Condition coverage: 10/22 = 45.45%.
- Expression coverage: 2/2 = 100%.

These are not the prefetch-buffer DUT-only metrics and must not be presented as such.

The 23-bin functional covergroup and the eight bound assertions
