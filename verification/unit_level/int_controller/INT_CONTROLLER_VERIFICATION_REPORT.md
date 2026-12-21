# Interrupt Controller Unit-Level Verification Report

## 1. Overview

This report documents the unit-level verification of the Neumann RISC-V Interrupt Controller.

| Property | Description |
|---|---|
| DUT | `rv32i_int_controller.v` |
| Testbench top | `Controller_tb_top.sv` |
| Simulator | QuestaSim 2023.4_5 |
| Verification language | SystemVerilog |
| Verification approach | Constrained-random stimulus |
| Checking | Self-checking scoreboard |
| Additional verification | Assertions and functional coverage |

The objective is to verify interrupt request detection, interrupt enable handling, interrupt ID capture, acknowledgement, cancellation, and interrupt controller state transitions.

## 2. Verification Architecture

The testbench uses a transaction-based architecture consisting of:

| Component | Responsibility |
|---|---|
| `Controller_Transaction.sv` | Defines the transaction data structure and constraints |
| `Controller_Generator.sv` | Generates constrained-random transactions |
| `Controller_Driver.sv` | Drives transactions to the DUT |
| `Controller_Monitor.sv` | Samples DUT inputs and outputs |
| `Controller_Scorboard.sv` | Checks DUT outputs against the reference FSM model |
| `Controller_Coverage.sv` | Collects functional coverage |
| `Controller_Assertions.sv` | Contains SystemVerilog assertions and cover properties |
| `Controller_interface.sv` | Provides the DUT-testbench interface and clocking blocks |
| `Controller_Env.sv` | Connects and coordinates testbench components |
| `Controller_tb_top.sv` | Instantiates and connects the DUT and testbench |

## 3. Test Stimulus

The testbench generates constrained-random transactions covering:

- Interrupt request assertion and deassertion.
- Interrupt enable and disable conditions.
- Five-bit interrupt IDs.
- Acknowledgement handshake.
- Kill handshake.
- Simultaneous acknowledgement and kill inputs.
- Different interrupt controller operating conditions.

The transaction class defines weighted constraints for interrupt requests, acknowledgement, kill, and reset.

The baseline regression was executed using:

```bash
python3 scripts/run_sim.py --seed 42
```

The configured transaction count was 1,000.

## 4. Functional Checking

The scoreboard maintains a reference finite-state machine with three states:

- `IDLE`
- `IRQ_PENDING`
- `IRQ_DONE`

The scoreboard checks:

- `irq_req_ctrl_o` against the expected pending state.
- `irq_id_ctrl_o` against the expected captured interrupt ID.
- Interrupt acceptance when interrupt enable and interrupt request are both asserted.
- Acknowledgement transition from pending to done.
- Kill transition from pending to idle.
- Automatic return from done to idle.

The scoreboard tracks total checks, passes, and failures.

## 5. Assertion-Based Verification

The assertion module is bound to the interrupt controller DUT.

The assertions cover:

- Reset state and interrupt ID initialization.
- Legal FSM state encoding.
- Request output consistency with the pending state.
- Unknown-value detection on outputs.
- Interrupt acceptance and ID capture.
- Staying idle without an enabled interrupt.
- Interrupt ID stability without a new request.
- Acknowledgement transition from pending to done.
- Kill transition from pending to idle.
- Pending-state retention without acknowledgement or kill.
- Return from done to idle.

The assertion module also contains eight cover properties for selected controller states and transition scenarios.

### Assertion Results

| Metric | Result |
|---|---:|
| Defined assertions | 10 |
| Reported simulation assertion failures | 0 |
| Assertion coverage percentage | Not collected |
| Defined cover properties | 8 |
| Cover-property coverage percentage | Not collected |

The simulation completed without reported assertion failures. The runner does not enable UCDB assertion coverage, so assertion coverage percentages were not collected.

## 6. Functional Coverage

The functional coverage model includes:

- Interrupt request low and high.
- Interrupt enable disabled and enabled.
- All 32 interrupt ID values.
- Acknowledgement and kill combinations.
- Request output states.
- Request output transitions.
- Captured interrupt ID ranges.
- Interrupt request and enable cross coverage.
- Request state and handshake cross coverage.

### Coverage Results

| Coverage item | Result |
|---|---:|
| Functional coverage reported by testbench | 100.00% |

**Functional coverage: 100%**

This percentage represents the implemented functional covergroup, not RTL code coverage.

## 7. Simulation Results

The testbench was executed using:

```bash
python3 scripts/run_sim.py --seed 42
```

### Final Simulation Results

| Metric | Result |
|---|---:|
| Configured transaction count | 1,000 |
| Generated transactions | 1,000 |
| Driven transactions | 1,000 |
| Monitored transactions | 1,005 |
| Scoreboard transactions | 1,005 |
| Passed transactions | 1,005 |
| Failed transactions | 0 |
| Functional coverage | 100.00% |

**Simulation status: PASS**

Compilation completed with zero errors and one warning related to the `bind` statement at compilation-unit scope.

The simulation completed with one QuestaSim warning and no reported assertion failures.

The runner did not enable UCDB coverage collection; therefore, separate RTL statement, branch, condition, expression, toggle, and assertion coverage percentages are unavailable.

The transaction class randomizes the reset field, but the driver does not apply transaction-level reset values. Reset is applied during initial testbench setup.

## 8. Conclusion

The interrupt controller testbench successfully generated and drove 1,000 transactions. The monitor and scoreboard processed 1,005 samples.

All 1,005 scoreboard checks passed, with zero mismatches. The implemented functional coverage model reached 100%.

The baseline regression completed successfully without modifying the RTL or testbench.

These results demonstrate successful verification against the implemented testbench checks and coverage model. They do not constitute exhaustive verification of every possible interrupt sequence or controller state transition.
