# APB-Peripheral-Verification
## 1. Project Overview

This project focuses on the functional verification of an **AMBA APB3 (Advanced Peripheral Bus) Slave RAM** using a modular, transaction-based SystemVerilog testbench.

The project follows a mixed-language verification approach:
- **Verilog:** RTL implementation of the APB Slave RAM (DUT).
- **SystemVerilog:** Testbench development and verification environment.

The testbench acts as an APB Master and communicates with the APB Slave DUT to verify read and write transactions, address decoding, data integrity, reset behavior, and protocol compliance.

The verification environment is designed using reusable testbench components, including transaction classes, generator, separate read and write drivers, monitor, scoreboard, and environment.

## 2. Project Objectives

- Understand and implement the AMBA APB3 protocol.
- Design an APB Slave RAM using Verilog.
- Develop a modular SystemVerilog verification environment.
- Verify APB setup and access phases.
- Validate read and write operations.
- Check address decoding and data integrity.
- Verify reset functionality and invalid-address handling.
- Develop reusable drivers and verification components.
- Apply constrained-random stimulus generation.
- Use scoreboarding to compare expected and actual results.
- Improve verification quality through assertions and functional coverage.


## 3. SystemVerilog Testbench Architecture

The verification environment follows a modular, transaction-based architecture inspired by reusable verification methodology.

The testbench acts as the APB Master, while the Verilog RTL acts as the APB Slave.

### Testbench Architecture

```text
                  TESTBENCH TOP
                       |
                       |
                 APB INTERFACE
               (Modport + Clocking)
                       |
                       |
                  ENVIRONMENT
                       |
          +------------+------------+
          |                         |
       GENERATOR                MONITOR
          |                         |
     TRANSACTION                   |
          |                         |
       DRIVER                       |
          |                         |
    +-----+------+                  |
    |            |                  |
WRITE DRIVER  READ DRIVER           |
    |            |                  |
    +------+-----+                  |
           |                        |
           |                        |
       APB SLAVE DUT                 |
           |                        |
           +------------------------+
                       |
                   SCOREBOARD
                       |
                DATA COMPARISON
                       |
                PASS / FAIL
```

### Testbench Components

**1. APB Interface (apb_interface.sv)**

The interface connects the SystemVerilog testbench to the Verilog DUT.

Responsibilities:
- Declare APB signals.
- Define master and slave modports.
- Implement clocking blocks.
- Provide a common communication interface.
- Reduce race conditions during simulation.

**2. Transaction Class (transaction.sv)**

Represents an individual APB transaction.

Transaction properties:
- Address
- Write data
- Read data
- Read/write control
- Expected response
- Error status

Randomization can be used to generate different addresses, data values, and transaction types.

**3. Generator (generator.sv)**

Generates APB transactions and sends them to the appropriate driver.

Responsibilities:
- Create transaction objects.
- Generate directed and randomized transactions.
- Randomize address and data.
- Control the number of transactions.
- Send transactions through mailboxes.

**4. Write Driver (write_driver.sv)**

Responsible for generating APB write operations.

Responsibilities:
- Receive write transactions.
- Drive PADDR and PWDATA.
- Assert PSEL and PWRITE.
- Generate SETUP and ACCESS phases.
- Wait for PREADY.
- Complete the write transaction.

**5. Read Driver (read_driver.sv)**

Responsible for generating APB read operations.

Responsibilities:
- Receive read transactions.
- Drive the address.
- Set PWRITE = 0.
- Generate SETUP and ACCESS phases.
- Wait for PREADY.
- Capture the returned read data.

**6. Monitor (monitor.sv)**

Observes APB bus activity independently of the drivers.

Responsibilities:
- Monitor APB signals.
- Identify valid transfers.
- Capture address and control information.
- Capture read and write data.
- Observe transfer completion and error responses.
- Forward observed transactions to the scoreboard.

**7. Scoreboard (scoreboard.sv)**

Checks the correctness of DUT operations.

Responsibilities:
- Maintain a reference memory model.
- Store expected write data.
- Calculate expected read results.
- Compare expected and actual data.
- Detect data mismatches.
- Report PASS or FAIL.

**8. Environment (environment.sv)**

Connects and manages all testbench components.

Responsibilities:
- Instantiate generator, drivers, monitor, and scoreboard.
- Establish mailbox connections.
- Coordinate component execution.
- Control verification flow.

**9. Test (test.sv)**

Defines the verification scenarios.

Responsibilities:
- Initialize the verification environment.
- Generate directed transactions.
- Generate constrained-random transactions.
- Execute read and write sequences.
- Check the final verification results.

**10. Testbench Top (tb_top.sv)**

The top-level simulation module.

Responsibilities:
- Instantiate the APB interface.
- Generate clock and reset.
- Instantiate the Verilog DUT.
- Connect the DUT and interface.
- Start the verification test.

## 4. Project Directory Structure

```text
APB-Peripheral-Verification/
│
├── RTL/
│   └── apb_ram_slave.v
│
├── TESTBENCH/
│   ├── apb_interface.sv
│   ├── transaction.sv
│   ├── generator.sv
│   ├── write_driver.sv
│   ├── read_driver.sv
│   ├── monitor.sv
│   ├── scoreboard.sv
│   ├── environment.sv
│   ├── test.sv
│   └── tb_top.sv
│
├── SIM/
│   └── simulation_results/
│
├── README.md
│
└── LICENSE
```

## 5. Verification Scenarios

The following scenarios form the verification plan.

| No. | Test Scenario | Expected Result |
|---|---|---|
| 1 | Reset Test | Control logic initializes correctly |
| 2 | Single Write | Data written successfully |
| 3 | Single Read | Correct data returned |
| 4 | Multiple Writes | Multiple locations updated correctly |
| 5 | Multiple Reads | Stored data retrieved correctly |
| 6 | Read After Write | Previously written data matches |
| 7 | Back-to-Back Transfers | Consecutive transfers work correctly |
| 8 | Boundary Address Test | First and last valid locations work |
| 9 | Invalid Address Test | Error response asserted |
| 10 | Random Address Test | Randomized transactions verified |
| 11 | Random Data Test | Different data patterns verified |
| 12 | Data Integrity Test | No unexpected data mismatches |

## 6. Verification Methodology

The verification process follows these steps:

1. Develop the APB Slave RAM using Verilog.
2. Create the SystemVerilog APB interface.
3. Define transaction-level communication.
4. Implement transaction generation.
5. Develop separate read and write drivers.
6. Implement the monitor.
7. Develop a reference memory model in the scoreboard.
8. Connect all components through the environment.
9. Create directed and constrained-random tests.
10. Run simulation and analyze waveforms.
11. Compare expected and actual results.
12. Generate verification reports.

## 7. Assertions and Functional Coverage

SystemVerilog Assertions (SVA) can be used to check protocol requirements.

Planned assertion checks:
- PENABLE must not be asserted without PSEL.
- Address and control signals must remain stable during an extended ACCESS phase.
- Transfers must follow the correct SETUP-to-ACCESS sequence.
- Write data must remain stable during the transfer.
- Transfers must complete when PREADY is asserted.

Functional coverage can measure how thoroughly the testbench exercises the DUT.

Planned coverage points:
- Read and write operations.
- Different memory addresses.
- Data patterns.
- Valid and invalid address accesses.
- Transaction sequences.
- Read-after-write operations.



## 8. Future Enhancements

The project can be extended with additional verification features:

- Programmable wait-state support.
- APB4 protocol support.
- Byte-level write operations using PSTRB.
- More complex peripheral register models.
- Additional SystemVerilog Assertions.
- Functional coverage closure.
- More advanced constrained-random testing.
- Regression testing with multiple test cases.
- Automated simulation and result reporting.


## 15. Project Status

This repository is being developed as a step-by-step APB peripheral verification project.

- [x] APB protocol study
- [x] APB slave verification architecture planning
- [ ] Verilog APB Slave RAM implementation
- [ ] SystemVerilog interface development
- [ ] Transaction and generator implementation
- [ ] Separate read and write drivers
- [ ] Monitor development
- [ ] Scoreboard implementation
- [ ] Environment and test integration
- [ ] Directed testing
- [ ] Constrained-random testing
- [ ] Assertions and functional coverage
- [ ] Final simulation and verification report
