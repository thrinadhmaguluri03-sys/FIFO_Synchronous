## PPA Optimization of 8-bit Synchronous FIFO

## 1. Objective
The main objective of this project is to design an 8-bit synchronous FIFO using Verilog HDL and analyze its Power, Performance, and Area (PPA) characteristics.
The design focuses on reducing unnecessary switching activity, using hardware resources efficiently, and meeting timing requirements.
The FIFO was synthesized and analyzed using AMD Vivado 2026.1.

## 2. Design Specifications
Parameter	Specification
Design	Synchronous FIFO
Data Width	8 bits
FIFO Depth	16 locations
Storage Capacity	128 bits
Clock	Single clock
Clock Period	10 ns
Target Frequency	100 MHz
Reset	Active-low asynchronous reset
FPGA	Xilinx Artix-7 (xc7a35tcpg236-1)
Tool	AMD Vivado 2026.1
Language	Verilog HDL

## 3. PPA Optimization Techniques
The RTL was written with power-aware control logic and synthesis-friendly coding practices.
# 3.1 Power Optimization
To reduce unnecessary switching activity, separate read and write enable signals were introduced.
assign write_enable = wr_en && !full;
assign read_enable  = rd_en && !empty;
These signals ensure that:
Write operations occur only when the FIFO is not full.
Read operations occur only when the FIFO is not empty.
Read and write pointers update only during valid operations.
Unnecessary register updates are avoided.
Clock-enable conditions were used instead of manually gating the clock.
These changes were intended to control switching activity without modifying the FIFO's basic functionality.

# 3.2 Area Optimization
The FIFO memory was implemented using a Verilog memory array.
reg [7:0] mem [0:15];
The memory write logic was separated from the resettable pointer registers.
This coding approach allows synthesis to select suitable storage resources.
Vivado mapped the FIFO memory into distributed RAM rather than Block RAM.
The design also uses 5-bit read and write pointers to identify all 16 memory locations and distinguish full and empty conditions.

# 3.3 Performance Optimization
The design uses binary read and write pointers with conditional updates.
if (write_enable)
    wr_ptr <= wr_ptr + 1'b1;
if (read_enable)
    rd_ptr <= rd_ptr + 1'b1;
The FIFO also uses combinational full and empty detection.
The performance objective was to meet the specified 10 ns clock period while maintaining correct FIFO operation.

## 4. Synthesis and Area Analysis
The FIFO was synthesized using AMD Vivado 2026.1 for the Xilinx Artix-7 FPGA.
The following resource utilization was obtained:
Resource	Utilization
Slice LUTs	21
LUTs as Logic	13
LUTs as Memory	8
Slice Registers	18
Distributed RAM LUTs	8
Block RAM	0
DSP Blocks	0
Bonded IOBs	22
Global Clock Buffers	1
Observation

The synthesized design used 21 LUTs and 18 flip-flops.
The FIFO storage was implemented using distributed RAM resources.
No Block RAM or DSP resources were required.
These results provide a baseline for evaluating the area requirements of the design.

## 5. Timing Analysis
Timing analysis was performed using a 10 ns clock constraint, corresponding to a target frequency of 100 MHz.
Synthesis Timing Results
Timing Parameter	Result
Worst Negative Slack (WNS)	+6.564 ns
Total Negative Slack (TNS)	0.000 ns
Worst Hold Slack (WHS)	+0.093 ns
Total Hold Slack (THS)	0.000 ns
Worst Pulse Width Slack (WPWS)	+3.750 ns
Total Pulse Width Negative Slack	0.000 ns
Failing Endpoints	0
Observation

The timing report showed positive setup and hold slack.
The WNS of +6.564 ns indicates that the most critical setup path meets its timing requirement with positive margin.
The WHS of +0.093 ns indicates that the analyzed hold timing requirements were also satisfied.
No failing endpoints were reported.
Therefore, the FIFO successfully met the specified timing constraints during synthesis.
The final implemented timing results should be checked separately because routing can affect timing.

## 6. Power Analysis
Power estimation was performed in Vivado using the implemented design.
Power Analysis Results
Parameter	Result
Total On-Chip Power	0.073 W
Dynamic Power	0.002 W
Device Static Power	0.070 W
Junction Temperature	25.4°C
Ambient Temperature	25.0°C
Power Analysis Confidence	Low
Power values are rounded as displayed by Vivado.
Observation
The estimated total on-chip power consumption was 73 mW.
Of this, approximately 2 mW was attributed to dynamic power, while 70 mW was attributed to device static power.
Static power accounted for approximately 97% of the total estimated power.
The relatively small dynamic power estimate reflects the switching activity assumptions used during analysis.
However, Vivado reported a low confidence level for the power estimation. Therefore, these results should be treated as preliminary estimates rather than precise measurements of hardware power consumption.
A more reliable power comparison would require representative switching activity from simulation.

## 7. PPA Analysis Summary
PPA Category	Result
Power	0.073 W estimated total power
Performance	Meets 100 MHz synthesis timing target
Area	21 LUTs and 18 flip-flops
Memory Implementation	Distributed RAM
Timing Violations	0
Power Confidence	Low

The results show that the FIFO was successfully synthesized using a small number of FPGA logic resources and met its specified synthesis timing requirements.
Conditional read and write enables were included to avoid unnecessary operations and reduce avoidable register updates.
However, a direct comparison with the original FIFO implementation is still required to determine whether these RTL changes produced measurable improvements in power, performance, or area.

## 8. Conclusion

The 8-bit synchronous FIFO was designed using Verilog HDL with an emphasis on PPA-conscious RTL coding.
The design employed conditional read and write operations, efficient pointer control, and synthesis-friendly memory coding.
Synthesis results showed the use of 21 LUTs and 18 flip-flops, with FIFO storage mapped to distributed RAM. Timing analysis confirmed that the design met the specified 100 MHz target at the synthesis stage, with a positive WNS of 6.564 ns and no reported timing violations.
Power analysis estimated a total on-chip consumption of 0.073 W, although the confidence level was low.
Overall, the project provided practical experience in RTL design, FPGA synthesis, static timing analysis, resource utilization, and power estimation.
Further work will focus on comparing the original and modified FIFO implementations under identical constraints to quantify any PPA improvements.