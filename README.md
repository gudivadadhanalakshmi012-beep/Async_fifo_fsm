 Asynchronous FIFO Design Using Verilog

1.Description
Designed and simulated a 64-depth, 8-bit Asynchronous FIFO (First In First Out) using Verilog HDL in Xilinx Vivado.

The FIFO transfers data between two independent clock domains using separate write and read clocks. FSM-based controllers manage write and read operations.

2.Specifications
- FIFO Depth: 64
- Data Width: 8 bits
- Write Clock: clkA
- Read Clock: clkB
- Reset: Active High
- Data Pattern: 00, 01, 02, 03 (repeating)

3.Project Modules

1. **async_fifo.v** – FIFO memory, read/write pointers, Gray code conversion, synchronizers, and full/empty flag generation.
2. **write.v** – Write FSM generates incremental data and writes only when FIFO is not full.
3. **read.v** – Read FSM reads data only when FIFO is not empty and verifies the received data.
4. **tb_async_fifo.v** – Testbench for verifying FIFO operation under different clock combinations.

4.Working Principle
- Write FSM generates the data sequence 00, 01, 02, 03.
- Data is written only when the FIFO is not full.
- Data is read only when the FIFO is not empty.
- Read data is compared with the expected sequence.
- Gray code pointers are used for clock-domain synchronization.
- Full and empty flags control FIFO operations.

5.Test Scenarios

| Test Case | Write Clock | Read Clock |
| Case 1    | 100 MHz     | 100 MHz    |
| Case 2    | 100 MHz     | 75 MHz     |
| Case 3    | 75 MHz      | 100 MHz    |

6.Tools Used
- Verilog HDL
- Xilinx Vivado
- Behavioral Simulation

7.Expected Results
- Correct write and read operations.
- No write operation when FIFO is full.
- No read operation when FIFO is empty.
- Data must be read in FIFO order.
- Correct data sequence verification under different clock frequencies.

8.Conclusion
This project demonstrates an asynchronous FIFO design using Verilog HDL with FSM-based control, Gray code pointers, and clock-domain synchronization.

