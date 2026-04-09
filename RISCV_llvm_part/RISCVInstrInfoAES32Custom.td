def AES32EI : Instruction {
  bits<32> Inst;
  bits<32> SoftFail = 0;

  let Namespace = "RISCV";
  let Size = 4;
  let hasSideEffects = 1;
  let mayLoad = 0;
  let mayStore = 0;
  let Inst{31-25} = 0b0111101; /*funct7*/  
  let Inst{24-20} = 0;
  let Inst{19-15} = 0;
  let Inst{14-12} = 0b000; /*funct3*/
  let Inst{11-7} = 0;
  let Inst{6-0} = 0b0110011; /*opcode*/
  dag OutOperandList = (outs);
  dag InOperandList = (ins);
  let AsmString = "aes32ei";
}

def AES32EM : Instruction {
  bits<32> Inst;
  bits<32> SoftFail = 0;
  bits<4> round;

  let Namespace = "RISCV";
  let Size = 4;
  let hasSideEffects = 1;
  let mayLoad = 0;
  let mayStore = 0;
  let Inst{31-25} = 0b0111100; /*funct7*/  
  let Inst{24-20} = 0;
  let Inst{19} = 0;
  let Inst{18-15} = round;
  let Inst{14-12} = 0b000; /*funct3*/
  let Inst{11-7} = 0;
  let Inst{6-0} = 0b0110011; /*opcode*/
  dag OutOperandList = (outs);
  dag InOperandList = (ins uimm4:$round);
  let AsmString = "aes32em\t$round";
}

def AES32EF : Instruction {
  bits<32> Inst;
  bits<32> SoftFail = 0;
  let Namespace = "RISCV";
  let Size = 4;
  let hasSideEffects = 1;
  let mayLoad = 0;
  let mayStore = 0;
  let Inst{31-25} = 0b0111110; /*funct7*/  
  let Inst{24-20} = 0;
  let Inst{19-15} = 0;
  let Inst{14-12} = 0b000; /*funct3*/
  let Inst{11-7} = 0;
  let Inst{6-0} = 0b0110011; /*opcode*/
  dag OutOperandList = (outs);
  dag InOperandList = (ins);
  let AsmString = "aes32ef";
}

def AES32DI : Instruction {
  bits<32> Inst;
  bits<32> SoftFail = 0;

  let Namespace = "RISCV";
  let Size = 4;
  let hasSideEffects = 1;
  let mayLoad = 0;
  let mayStore = 0;
  let Inst{31-25} = 0b0111001; /*funct7*/  
  let Inst{24-20} = 0;
  let Inst{19-15} = 0;
  let Inst{14-12} = 0b000; /*funct3*/
  let Inst{11-7} = 0;
  let Inst{6-0} = 0b0110011; /*opcode*/
  dag OutOperandList = (outs);
  dag InOperandList = (ins);
  let AsmString = "aes32di";
}

def AES32DM : Instruction {
  bits<32> Inst;
  bits<32> SoftFail = 0;
  bits<4> round;

  let Namespace = "RISCV";
  let Size = 4;
  let hasSideEffects = 1;
  let mayLoad = 0;
  let mayStore = 0;
  let Inst{31-25} = 0b0111000; /*funct7*/  
  let Inst{24-20} = 0;
  let Inst{19} = 0;
  let Inst{18-15} = round;
  let Inst{14-12} = 0b000; /*funct3*/
  let Inst{11-7} = 0;
  let Inst{6-0} = 0b0110011; /*opcode*/
  dag OutOperandList = (outs);
  dag InOperandList = (ins uimm4:$round);
  let AsmString = "aes32dm\t$round";
}

def AES32DF : Instruction {
  bits<32> Inst;
  bits<32> SoftFail = 0;

  let Namespace = "RISCV";
  let Size = 4;
  let hasSideEffects = 1;
  let mayLoad = 0;
  let mayStore = 0;
  let Inst{31-25} = 0b0111010; /*funct7*/  
  let Inst{24-20} = 0;
  let Inst{19-15} = 0;
  let Inst{14-12} = 0b000; /*funct3*/
  let Inst{11-7} = 0;
  let Inst{6-0} = 0b0110011; /*opcode*/
  dag OutOperandList = (outs);
  dag InOperandList = (ins);
  let AsmString = "aes32df";
}