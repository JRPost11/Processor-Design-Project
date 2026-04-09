# PDP-Project

This repo contains code of group 22 created during the CESE4040 PDP course.

The course information can be found in the original [README](./README_pdp.md)

## Git Structure

The two improvements can be found in two different branches:
 - The `main` branch contains the parallel implementation of AES
 - The `multiplication-sboxes` branch contains the Multiplication S-Boxes implementation. The multiplication S-Boxes can also be disabled by setting MULT_SBOX to 0 in [riscv_aes.v](hardware/src/design/riscy/riscv_aes.v) in order to get the hardware baseline
 - The `loop_unrolling` branch contains the updated Makefile to enable loop unrolling. How to enable loop enrolling can be read both in this file and in the report

## Synthesis & Simulation
To do synthesis and simulation you can use the process as described in the original [README](./README_pdp.md) provided by the course staff.

## C files
In total, there are 8 relevant C files:
- `main_software.c`: based on the supplied software implementation of AES, with decryption support
- `main_software_benchmark.c`: same as `main_software.c`, however the file is reduced to a minimum to get a better idea of the cycles used for AES. This means that the output will be wrong according to the FPGA
- `main_baseline.c`: baseline version for C. Encryption, decryption, and key expansion are implemented using the `aes32esmi`, `aes32esi`, `aes32dsmi`, and  `aes32dsi` instructions. 
- `main_baseline_benchmark.c`: same as for `main_software_benchmark.c`
- `main_parallel.c`: with this code, one round is executed in one instruction.
- `main_parallel_benchmark.c`: same as for `main_software_benchmark.c`
- `print_hec_software.c`: very similar to `main_software.c`, but the `write_to_address` function is replaced with the `print_hex` function. This allows data to be printed to the terminal and aids in debugging. This version can be ran on any system
- `print_hex_baseline.c`: similar to `print_hec_software.c` and `main_baseline.c`. Can be ran on the GVSoC simulator

## LLVM recompilation
In order to compile `main_baseline.c` and/or `main_baseline_benchmark.c`, the LLVM compiler has to be partially recompiled. In the `RISV_llvm_part` LLVMfolder in this repo (copy of the `llvm/lib/Target/RISV` LLVM folder), `RISCVInstrInfoAES32Custom.td` was added and `RISCVInstrInfoAES32Custom.td`changed. Add these changes to the compiler and recompile as described in [README](./README_pdp.md). To prevent the process from crashing due to memory shortage, change the `ninja` command to `ninja -j8`, limiting the number of cores used. This worked really well in our experience.

### Compilation process
In order to compile C files, one of the following command can be used:
- `make soft (MAIN_SRC=main_baseline.c)`, works on every branch `main_baseline.c` is compiled if `MAIN_SRC` is left out
- `make soft (MAIN_SRC=main_baseline.c) (UNROLL_COUNT=4)`: works on the `loop_unrolling` branch, `-unroll-count=4` is passed as a flag if `UNROLL_COUNT` is left out.

`make clean` is updated to clean the relevant intermediate files.

## FPGA files
`jupyter_notebooks/riscy` folder was copied from the fpga to this repository. The `riscy-less_text.ipynb` notebook is just a stripped down with less cells for faster execution. In `mem_files/mains/` the `.coe` files for the 'normally' compiled files can be found. The rest is quite self-explanatory. Remember that the `.coe` files for the parallel implementation require the bitstream from `overlays/parallel` to be uploaded to the FPGA.