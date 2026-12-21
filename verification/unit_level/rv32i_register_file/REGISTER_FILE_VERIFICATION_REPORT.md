# Register File Unit-Level Verification Report

## 1. Overview

This report documents the unit-level verification of the Neumann RISC-V Register File.

| Property | Description |
|---|---|
| DUT | `rv32i_register_file.v` |
| Clock-gating module | `cluster_clock_gating.v` |
| Testbench top | `Reg_tb_top.sv` |
| Simulator | QuestaSim 2023.4_5 |
| Verification language | SystemVerilog |
| Verification approach | Directed and constrained-random stimulus |
| Checking | Self-checking scoreboard |
| Additional verification | Assertions and functional coverage |

The objective is to verify register write and read operations, x0 behavior, clock gating, test enable operation, and corner-case data patterns.

## 2. Verification Architecture

The testbench uses a transaction-based architecture consisting of:

| Component | Responsibility |
|---|---|
| `Reg_Transaction.sv` | Defines the transaction data structure |
| `Reg_Generator.sv` | Generates directed and constrained-random transactions |
| `Reg_driver.sv` | Drives transactions to the DUT |
| `Reg_monitor.sv` | Samples DUT inputs and outputs |
| `Reg_Scoreboard.sv` | Checks DUT outputs against the reference memory model |
| `Reg_Coverage.sv` | Collects functional coverage |
| `Reg_Assertions.sv` | Contains SystemVerilog assertions and cover properties |
| `Reg_interface.sv` | Provides the DUT-testbench interface and clocking blocks |
| `Reg_Env.sv` | Connects and coordinates testbench components |
| `Reg_tb_top.sv` | Instantiates and connects the DUT and testbench |

## 3. Test Stimulus

The testbench supports eight test modes:

- Random transactions
- Register write operations
- Register read operations
- Write followed by read operations
- x0 register verification
- Corner-case data patterns
- Same-address read-port testing
- Clock-gating test enable verification

The corner-case test includes:

- All-zero data
- All-one data
- Alternating 01 and 10 patterns
- Walking-one patterns
- Walking-zero patterns

The default `all` mode executes all directed test groups along with random stimulus.

The baseline regression was executed using:

```bash
python3 scripts/run_sim.py --cov --seed 42
```

The configured transaction count was 1,000. The generator produced 12,248 transactions because the directed test groups generate additional transactions beyond the configured count.

## 4. Functional Checking

The scoreboard maintains a reference memory model and checks both asynchronous read ports.

The checked outputs and behaviors include:

- `rdata_a_o`
- `rdata_b_o`
- Register x0 returning zero
- Register write operations
- Reads from initialized register locations
- Clock-gating test enable behavior
- Tracking of unwritten register locations

The scoreboard tracks total checks, passes, failures, skipped unwritten reads, and reset cycles.

## 5. Assertion-Based Verification

The assertion module is bound to the register-file DUT.

The assertions cover:

- x0 returning zero on read port A
- x0 returning zero on read port B
- Write/read behavior on read port A
- Write/read behavior on read port B
- Matching outputs when both read ports use the same address
- Output stability under selected no-write conditions

The assertion file also contains four cover properties for selected register-file scenarios.

### Assertion Results

| Metric | Result |
|---|---:|
| Assertion coverage bins | 6 |
| Covered assertion bins | 6 |
| Failed assertion bins | 0 |
| Assertion coverage | 100% |
| Cover directives | 4/4 |
| Directive coverage | 100% |

All assertion coverage bins and cover directives were recorded as covered in the QuestaSim UCDB report.

The compiler emitted one warning concerning the `bind` statement at compilation-unit scope. However, the UCDB confirmed the assertion instance at `/Reg_tb_top/dut/u_assert` and recorded 6/6 assertion bins covered.

## 6. Functional Coverage

The functional coverage model includes:

- Write enable coverage
- Test enable coverage
- Write-address coverage
- Both read-address coverage points
- Write-data pattern coverage
- Read-after-write-related coverage
- Same-address and different-address read-port behavior
- Write-enable and test-enable cross coverage
- Write-address and write-data cross coverage

### Coverage Results

| Coverage item | Covered |
|---|---:|
| Covergroup bins | 270/272 |
| Covergroup bin coverage | 99.26% |
| Covergroup coverage reported by UCDB | 99.87% |
| Coverage reported by testbench | 99.88% |

Two covergroup bins remained uncovered.

### RTL Code Coverage

| Coverage type | Coverage |
|---|---:|
| Statement coverage | 90.83% |
| Branch coverage | 76.98% |
| Condition coverage | 41.66% |
| Expression coverage | 98.48% |
| Toggle coverage | 76.91% |
| **Overall filtered UCDB coverage** | **85.59%** |

## 7. Simulation Results

The testbench was executed using:

```bash
python3 scripts/run_sim.py --cov --seed 42
```

### Final Simulation Results

| Metric | Result |
|---|---:|
| Configured transaction count | 1,000 |
| Generated transactions | 12,248 |
| Driven transactions | 12,248 |
| Monitored transactions | 12,252 |
| Scoreboard transactions | 12,252 |
| Passed scoreboard checks | 12,252 |
| Failed scoreboard checks | 0 |
| Unwritten reads skipped | 89 |
| Reset cycles counted by scoreboard | 0 |

**Simulation status: PASS**

Compilation completed with zero errors and one warning related to the `bind` statement.

The simulation generated:

- `sim/reg.ucdb`
- `sim/coverage.txt`
- `sim/covhtmlreport/index.html`

## 8. Conclusion

The register-file testbench successfully generated 12,248 transactions, with 12,252 monitored samples checked by the scoreboard.

All scoreboard checks passed, with zero mismatches. All six assertion coverage bins and four cover directives were exercised. The functional covergroup reached 99.87% coverage according to the UCDB report, while the overall filtered UCDB coverage was 85.59%.

The baseline regression completed successfully without modifying the RTL or testbench.

These results demonstrate successful verification against the implemented testbench checks and coverage model. They do not constitute exhaustive verification of every possible register-file input sequence or internal state.
