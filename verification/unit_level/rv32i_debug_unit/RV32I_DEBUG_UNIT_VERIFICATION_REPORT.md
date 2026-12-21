# RV32I Debug Unit Verification Report

## 1. Overview

This report documents the unit-level verification of the `rv32i_debug_unit` RTL module using a SystemVerilog testbench and QuestaSim.

The verification checks debug bus transactions, debug register access, GPR/CSR access, halt and resume behavior, trap handling, and program-counter access.

**Verification result: PASS**

## 2. Verification Architecture

The testbench uses a layered SystemVerilog verification architecture.

| Component | Responsibility |
|---|---|
| `Dbg_Transaction` | Represents debug bus transactions and associated signals |
| `Dbg_Generator` | Generates directed and randomized debug operations |
| `Dbg_Driver` | Drives transactions to the DUT |
| `Dbg_Monitor` | Samples DUT inputs and outputs |
| `Dbg_Scoreboard` | Checks expected behavior against DUT outputs |
| `Dbg_Coverage` | Collects functional coverage |
| `Dbg_Assertions` | Checks protocol and control properties using SVA |
| `Dbg_Env` | Coordinates generator, driver, monitor, scoreboard and coverage |
| `Dbg_tb_top` | Instantiates and connects the DUT and verification environment |

## 3. Test Stimulus

The testbench exercises the following functional areas:

- Debug register reads and writes.
- Debug control, hit, interrupt-enable and cause registers.
- Program-counter and previous-program-counter access.
- GPR reads and writes while the core is halted.
- CSR reads and writes while the core is halted.
- Debug halt requests and external halt requests.
- Resume requests and debug acknowledgement.
- Trap-triggered halt behavior.
- Debug jump requests.
- Running, halt-request and halted FSM operation.

The regression uses directed stimulus followed by randomized transactions.

## 4. Functional Checking

The scoreboard checks the DUT's principal outputs against its behavioral reference model.

The baseline simulation reported:

| Metric | Result |
|---|---:|
| Requested random transactions | 2,000 |
| Directed stimulus duration | 177 cycles |
| Generator transactions | 2,177 |
| Driver transactions | 2,177 |
| Monitor samples | 2,186 |
| Scoreboard samples | 2,186 |
| Scoreboard passes | 2,186 |
| Scoreboard failures | 0 |
| Read transactions | 788 |
| Resume events | 42 |

The scoreboard reported `TEST PASSED`.

## 5. Assertion-Based Verification

Ten assertions are bound to the DUT.

| Assertion | Verification objective |
|---|---|
| `a_rvalid` | Read-valid behavior |
| `a_rvalid_only_after_gnt` | Read-valid follows grant |
| `a_gnt_needs_req` | Grant requires a request |
| `a_csr_write_two_cycles` | CSR write timing |
| `a_stall_halted` | Core stall while halted |
| `a_halt_after_ack` | Halt behavior after acknowledgement |
| `a_halt_req` | Halt request behavior |
| `a_gpr_write_halted` | GPR write restriction while halted |
| `a_jump_after_halted` | Jump request behavior |
| `a_state_legal` | Legal FSM state behavior |

**Assertion results:**
- Assertions passed: 10/10
- Assertion failures: 0
- Assertion coverage: 100%

Four cover directives were also exercised:

| Cover property | Hits |
|---|---:|
| `c_halt` | 1,051 |
| `c_csr_wr` | 82 |
| `c_gpr_rd` | 25 |
| `c_jump` | 11 |

Directive coverage: 4/4 (100%).

## 6. Functional Coverage

The functional covergroup contains 39 bins across seven coverpoints and one cross.

| Coverage item | Covered bins | Coverage |
|---|---:|---:|
| `cp_target` | 4/4 | 100% |
| `cp_dbg_reg` | 5/5 | 100% |
| `cp_dir` | 2/2 | 100% |
| `cp_halted` | 2/2 | 100% |
| `cp_halt_seq` | 3/3 | 100% |
| `cp_side` | 5/5 | 100% |
| `cp_trap` | 2/2 | 100% |
| `x_target_dir_halted` | 16/16 | 100% |
| **Total** | **39/39** | **100%** |

All defined functional coverage bins were exercised.

## 7. Code Coverage

DUT-only code coverage was extracted from the Questa coverage report for instance `/Dbg_tb_top/dut`, corresponding to `RTL/rv32i_debug_unit.v`.

| Coverage metric | Result |
|---|---:|
| Branch | One implicit default arm uncovered; all other reported branch arms covered |
| Condition | 9/10 (90%) |
| Expression | 2/2 (100%) |
| Statement | 118/118 (100%) |
| Toggle | 704/714 (98.59%) |
| FSM states | 3/3 (100%) |
| FSM transitions | 4/4 (100%) |

### 7.1 Uncovered condition

The uncovered condition is the internal `dbg_resume` term in:

```verilog
if (dbg_resume | debug_resume_i) stall_ns = RUNNING;
```

at RTL line 238.

The external `debug_resume_i` term was exercised, but both logical values of the internal `dbg_resume` term were not observed in this expression.

### 7.2 Uncovered branch

The incomplete branch group occurs at:

```verilog
case (addr_q[2])
  1'b0: dbg_rdata = npc_int;
  1'b1: dbg_rdata = ppc_int;
endcase
```

The selector is one bit wide. Both legal values are covered. The additional branch reported by Questa is the implicit default branch, which is not reachable for a one-bit selector.

### 7.3 Uncovered toggles

The ten uncovered toggle bins belong to:

- `addr_q[0-1]`: the two low address bits are captured but not used by the module's address decode or read-data selection.
- `settings_n[5]`, `settings_q[5]`, and `settings_o[5]`: bit 5 is not explicitly assigned or consumed by the module.

These are documented coverage limitations rather than observed functional failures.

## 8. Simulation Results

The regression was run using:

```bash
python3 scripts/run_sim.py --clean --seed 42
python3 scripts/run_sim.py --clean --seed 42 --cov
```

| Test | Result |
|---|---|
| Baseline regression | PASS |
| Coverage-enabled regression | PASS |
| Scoreboard failures | 0 |
| Assertion failures | 0 |
| Functional coverage | 100% |
| DUT statement coverage | 100% |
| DUT FSM state coverage | 100% |
| DUT FSM transition coverage | 100% |

The coverage-enabled run generated:
- `sim/dbg.ucdb`
- `sim/coverage.txt`
- `sim/covhtmlreport/index.html`

One compile warning was reported concerning `bind` being found in compilation-unit scope. Compilation completed with zero errors, and all ten bound assertions were reported as active and passing.

## 9. Conclusion

The `rv32i_debug_unit` passed both baseline and coverage-enabled regression runs.

The verification achieved:

- 2,186 scoreboard samples with zero failures.
- 10/10 assertions passing.
- 4/4 assertion cover directives exercised.
- 39/39 functional coverage bins covered.
- 100% statement coverage.
- 100% FSM state and transition coverage.
- 98.59% DUT toggle coverage.

The remaining code-coverage gaps have been investigated and documented. The incomplete branch is an unreachable implicit default for a one-bit selector, while the uncovered toggles correspond to unused address bits and an inactive settings bit.

No RTL or testbench modifications were required based on the observed results.

**Final status: PASS — `rv32i_debug_unit` unit-level verification completed.**
