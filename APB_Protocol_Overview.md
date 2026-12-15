## APB Protocol Overview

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
