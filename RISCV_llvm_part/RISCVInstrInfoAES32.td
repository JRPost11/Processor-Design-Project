def AES32ESMI : Instruction {
    bits<32> Inst;
    bits<32> SoftFail = 0;
    bits<5> rs2;
    bits<5> rs1;
    bits<5> rd;
    bits<2> bs;
    let Namespace = "RISCV";
    let Size = 4;
    let hasSideEffects = 0;
    let mayLoad = 0;
    let mayStore = 0;
    let Inst{31-30} = bs;
    let Inst{29-25} = 0b11011; /*funct7*/  
    let Inst{24-20} = rs2;
    let Inst{19-15} = rs1;
    let Inst{14-12} = 0b000; /*funct3*/
    let Inst{11-7} = rd;
    let Inst{6-0} = 0b0110011; /*opcode*/
    dag OutOperandList = (outs GPR:$rd);
    dag InOperandList = (ins GPR:$rs1, GPR:$rs2, uimm8:$bs);
    let AsmString = "aes32esmi\t$rd, $rs1, $rs2, $bs";
}

def : Pat<(int_riscv_aes32esmi GPR:$rs1, GPR:$rs2, uimm2:$bs), (AES32ESMI $rs1, $rs2, $bs)>;

def AES32ESI : Instruction {
    bits<32> Inst;
    bits<32> SoftFail = 0;
    bits<5> rs2;
    bits<5> rs1;
    bits<5> rd;
    bits<2> bs;
    let Namespace = "RISCV";
    let Size = 4;
    let hasSideEffects = 0;
    let mayLoad = 0;
    let mayStore = 0;
    let Inst{31-30} = bs;
    let Inst{29-25} = 0b11001; /*funct7*/  
    let Inst{24-20} = rs2;
    let Inst{19-15} = rs1;
    let Inst{14-12} = 0b000; /*funct3*/
    let Inst{11-7} = rd;
    let Inst{6-0} = 0b0110011; /*opcode*/
    dag OutOperandList = (outs GPR:$rd);
    dag InOperandList = (ins GPR:$rs1, GPR:$rs2, uimm8:$bs);
    let AsmString = "aes32esi\t$rd, $rs1, $rs2, $bs";
}

def : Pat<(int_riscv_aes32esi GPR:$rs1, GPR:$rs2, uimm2:$bs), (AES32ESI $rs1, $rs2, $bs)>;

def AES32DSMI : Instruction {
    bits<32> Inst;
    bits<32> SoftFail = 0;
    bits<5> rs2;
    bits<5> rs1;
    bits<5> rd;
    bits<2> bs;
    let Namespace = "RISCV";
    let Size = 4;
    let hasSideEffects = 0;
    let mayLoad = 0;
    let mayStore = 0;
    let Inst{31-30} = bs;
    let Inst{29-25} = 0b11111; /*funct7*/  
    let Inst{24-20} = rs2;
    let Inst{19-15} = rs1;
    let Inst{14-12} = 0b000; /*funct3*/
    let Inst{11-7} = rd;
    let Inst{6-0} = 0b0110011; /*opcode*/
    dag OutOperandList = (outs GPR:$rd);
    dag InOperandList = (ins GPR:$rs1, GPR:$rs2, uimm8:$bs);
    let AsmString = "aes32dsmi\t$rd, $rs1, $rs2, $bs";
}

def : Pat<(int_riscv_aes32dsmi GPR:$rs1, GPR:$rs2, uimm2:$bs), (AES32DSMI $rs1, $rs2, $bs)>;

def AES32DSI : Instruction {
    bits<32> Inst;
    bits<32> SoftFail = 0;
    bits<5> rs2;
    bits<5> rs1;
    bits<5> rd;
    bits<2> bs;
    let Namespace = "RISCV";
    let Size = 4;
    let hasSideEffects = 0;
    let mayLoad = 0;
    let mayStore = 0;
    let Inst{31-30} = bs;
    let Inst{29-25} = 0b11101; /*funct7*/  
    let Inst{24-20} = rs2;
    let Inst{19-15} = rs1;
    let Inst{14-12} = 0b000; /*funct3*/
    let Inst{11-7} = rd;
    let Inst{6-0} = 0b0110011; /*opcode*/
    dag OutOperandList = (outs GPR:$rd);
    dag InOperandList = (ins GPR:$rs1, GPR:$rs2, uimm8:$bs);
    let AsmString = "aes32dsi\t$rd, $rs1, $rs2, $bs";
}

def : Pat<(int_riscv_aes32dsi GPR:$rs1, GPR:$rs2, uimm2:$bs), (AES32DSI $rs1, $rs2, $bs)>;

