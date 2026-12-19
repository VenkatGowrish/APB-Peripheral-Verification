## Design Under Test (DUT)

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
