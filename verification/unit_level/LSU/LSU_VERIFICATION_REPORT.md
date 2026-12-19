# LSU Unit-Level Verification Report

## 1. Overview

This report documents unit-level verification of the Neumann RISC-V Load Store Unit.

| Property | Description |
|---|---|
| DUT | rv32i_load_store_unit.v |
| Testbench top | lsu_top.sv |
| Simulator | QuestaSim |
| Language | SystemVerilog |
| Approach | Directed and constrained-random testing |
| Checking | Scoreboard and bus-beat checker |
| Additional verification | Assertions and functional coverage |

## 2. Verification Architecture

| Component | Responsibility |
|---|---|
| lsu_if.sv | DUT-testbench interface |
| lsu_pkg.sv | Shared verification declarations |
| generator.sv | Directed and random stimulus |
| driver.sv | Drives DUT transactions |
| monitor.sv | Observes logical transactions and bus beats |
| environment.sv | Connects verification components |
| mem_slave.sv | Models grant and response behavior |
| coverage_inf.sv | Functional coverage |
| lsu_assertions.sv | Assertions and cover properties |
| bus_beat.sv | Bus-beat transaction structure |
| bus_checker.sv | Independent bus-beat checking |
| test.sv | Starts verification |
| lsu_top.sv | Testbench top-level |

## 3. Test Stimulus

The generator applies 64 directed transactions and 500 constrained-random transactions.

Total expected transactions:

64 + 500 = 564

Two configurations are tested:
- Delayed grant.
- Immediate grant.

Both final runs use a response delay of one cycle.

## 4. Functional Checking

The transaction-level scoreboard checks logical LSU transactions.

The independent bus-beat checker checks:
- First and second beat addresses.
- Expected byte-enable patterns.
- Write-enable consistency.
- Write-data rotation for stores.
- Expected number of bus beats for aligned and misaligned transactions.

## 5. Assertion-Based Verification

The assertion file contains 18 assertion properties covering selected protocol and behavior conditions, including:
- Request and address stability while waiting for grant.
- Response validity and outstanding grant relationship.
- Byte-enable validity and word-aligned byte enables.
- Load and store error outputs.
- FSM state and protocol conditions.
- Misaligned transaction behavior.
- Bus signal stability.

The original assertion checks and FSM coverage points were preserved.

Both final regressions completed without reported assertion failures, Questa errors, or warnings.

## 6. Functional Coverage

Functional coverage reached 100% in both final configurations.

| Configuration | FSM coverage |
|---|---:|
| Delayed grant | 100% |
| Immediate grant | 55.56% |

The lower immediate-grant FSM coverage is due to immediate grant bypassing some wait-for-grant paths.

## 7. Simulation Results

### Delayed grant

Command:

```bash
python3 scripts/run_sim.py --trans 500 --gnt 1 --rvalid 1 --cov -v
```

### Immediate grant

Command:

```bash
python3 scripts/run_sim.py --trans 500 --immediate-gnt --rvalid 1 --cov -v
```

| Metric | Delayed grant | Immediate grant |
|---|---:|---:|
| Expected transactions | 564 | 564 |
| Driven transactions | 564 | 564 |
| Monitored transactions | 564 | 564 |
| Scoreboard passed | 564 | 564 |
| Scoreboard failed | 0 | 0 |
| Bus beats checked | 683 | 674 |
| Bus checker errors | 0 | 0 |
| Functional coverage | 100% | 100% |
| FSM coverage | 100% | 55.56% |
| Questa errors | 0 | 0 |
| Questa warnings | 0 | 0 |
| Regression status | PASS | PASS |

Both configurations completed with exit code zero.

## 8. Conclusion

The LSU verification environment successfully completed 564 logical transactions in both delayed-grant and immediate-grant configurations.

All scoreboard transactions passed, and the independent bus-beat checker reported zero errors.

Functional coverage reached 100% in both configurations. The delayed-grant run achieved 100% FSM coverage. The immediate-grant run achieved 55.56% because its grant behavior bypasses some wait states.

These results demonstrate successful verification against the implemented testbench checks and coverage model. They do not constitute exhaustive verification of every possible LSU input sequence or memory-system behavior.
