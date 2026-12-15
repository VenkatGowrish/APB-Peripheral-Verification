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

## 3. Technologies and Languages

| Technology | Purpose |
|---|---|
| Verilog HDL | APB Slave RTL design |
| SystemVerilog | Verification environment |
| AMBA APB3 | Communication protocol |
| OOP Concepts | Transaction-based testbench |
| Constrained Randomization | Stimulus generation |
| SystemVerilog Assertions | Protocol checking |
| Functional Coverage | Verification coverage |
| QuestaSim / ModelSim | Simulation |

## 4. APB Protocol Overview

The Advanced Peripheral Bus (APB) is part of the AMBA protocol family developed by ARM. It is designed for low-bandwidth, low-power peripheral communication.

APB uses a simple synchronous communication mechanism between a master and peripheral slaves.

### APB Interface Signals

| Signal | Direction (Master → Slave) | Description |
|---|---|---|
| PCLK | Input | APB clock |
| PRESETn | Input | Active-low reset |
| PADDR | Input | Address bus |
| PSEL | Input | Slave select |
| PENABLE | Input | Access phase enable |
| PWRITE | Input | Read/write control |
| PWDATA | Input | Write data |
| PRDATA | Output | Read data |
| PREADY | Output | Transfer completion |
| PSLVERR | Output | Transfer error indication |

### APB Transfer Phases

**1. IDLE Phase**
- PSEL = 0
- PENABLE = 0
- No transfer is active.

**2. SETUP Phase**
- PSEL = 1
- PENABLE = 0
- Address and control signals are presented.
- The slave identifies the selected transfer.

**3. ACCESS Phase**
- PSEL = 1
- PENABLE = 1
- Data transfer takes place.
- The transfer completes when PREADY = 1.

### APB Read Transaction

1. Master selects the slave.
2. Master drives the address and sets PWRITE = 0.
3. SETUP phase begins.
4. PENABLE becomes high during ACCESS.
5. Slave provides PRDATA.
6. Transfer completes when PREADY is high.

### APB Write Transaction

1. Master selects the slave.
2. Master drives the address and write data.
3. Master sets PWRITE = 1.
4. SETUP phase begins.
5. PENABLE becomes high during ACCESS.
6. Slave captures the write data at the appropriate clock edge.
7. Transfer completes when PREADY is high.

## 5. Design Under Test (DUT)

The DUT is an APB3-compatible slave memory implemented using Verilog HDL.

### DUT Specifications

| Parameter | Specification |
|---|---|
| Design | APB Slave RAM |
| Language | Verilog |
| Memory Depth | 256 locations |
| Data Width | 32 bits |
| Memory Size | 256 × 32 bits |
| Address Range | 0x00000000 – 0x000003FC |
| Address Alignment | 4 bytes |
| Wait States | Zero |
| PREADY | Always HIGH |
| Error Response | PSLVERR for invalid accesses |
| Reset | Active-low asynchronous reset for control logic |

### Memory Address Mapping

The RAM uses PADDR[9:2] to select one of its 256 memory locations.

| Address | Memory Location |
|---|---|
| 0x00000000 | RAM[0] |
| 0x00000004 | RAM[1] |
| 0x00000008 | RAM[2] |
| ... | ... |
| 0x000003F8 | RAM[254] |
| 0x000003FC | RAM[255] |

### DUT Functionalities

- APB read operations.
- APB write operations.
- Address decoding.
- Memory data storage.
- Read data generation.
- Invalid-address error response.
- APB setup and access phase handling.
- Zero-wait-state transfer operation.

**Design limitations:** This initial implementation uses zero wait states and does not implement byte strobes (PSTRB). The RAM contents are not cleared by reset; reset affects the control logic.

## 6. SystemVerilog Testbench Architecture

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

## 7. Project Directory Structure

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

## 8. Verification Scenarios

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

## 9. Verification Methodology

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

## 10. Assertions and Functional Coverage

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

## 11. Simulation

The project can be simulated using QuestaSim or a compatible mixed-language Verilog/SystemVerilog simulator.

### Example QuestaSim Commands

Compile the Verilog DUT:

```tcl
vlog RTL/apb_ram_slave.v
```

Compile the SystemVerilog testbench:

```tcl
vlog -sv TESTBENCH/apb_interface.sv
vlog -sv TESTBENCH/transaction.sv
vlog -sv TESTBENCH/generator.sv
vlog -sv TESTBENCH/write_driver.sv
vlog -sv TESTBENCH/read_driver.sv
vlog -sv TESTBENCH/monitor.sv
vlog -sv TESTBENCH/scoreboard.sv
vlog -sv TESTBENCH/environment.sv
vlog -sv TESTBENCH/test.sv
vlog -sv TESTBENCH/tb_top.sv
```

Start simulation:

```tcl
vsim -voptargs=+acc work.tb_top
```

Run the simulation:

```tcl
run -all
```

View waveforms:

```tcl
add wave -r /*
```

*Note: These commands assume the source files and top module use the names shown in the directory structure.*

## 12. Expected Simulation Results

The testbench should produce informative messages for each transaction.

Example output format:

```text
---------------------------------------
       APB VERIFICATION STARTED
---------------------------------------

[RESET] Reset completed

[WRITE] Address: 0x00000004
        Data: 0x12345678

[READ]  Address: 0x00000004
        Data: 0x12345678

[CHECK] Expected: 0x12345678
        Actual:   0x12345678

[RESULT] PASS

---------------------------------------
       APB VERIFICATION COMPLETED
---------------------------------------
```

The actual simulation output will depend on the executed test scenarios.

## 13. Future Enhancements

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

## 14. Learning Outcomes

Through this project, the following concepts are explored:

- AMBA APB protocol and bus transactions.
- Verilog RTL design.
- SystemVerilog object-oriented programming.
- Interfaces, modports, and clocking blocks.
- Transaction-based verification.
- Mailbox-based communication.
- Constrained-random stimulus generation.
- Read and write driver development.
- Monitor and scoreboard implementation.
- Functional verification and debugging.
- Assertions and functional coverage.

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

## 16. Author

**Project:** APB Peripheral Verification using SystemVerilog

**Domain:** VLSI Design and Functional Verification

**Languages:** Verilog HDL, SystemVerilog

**Protocol:** AMBA APB3

---

*This project is developed for learning and demonstrating RTL design, SystemVerilog-based functional verification, and digital design verification methodologies.*
