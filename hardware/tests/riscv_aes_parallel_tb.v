`timescale 1ns / 1ps
`define assert(signal, value) \
if (signal !== value) begin \
    $display("ASSERTION FAILED in %m: signal != value"); \
    $display("    Got:      %h", signal); \
    $display("    Expected: %h", value); \
    $finish; \
end

module riscv_aes_parallel_tb;
  reg   clk;
  reg rst_n;
  reg enable_i;
  reg [2:0] operator_i;
  reg [127:0] op_a_i;
  reg [127:0] op_b_i;
  reg [3:0] round_i;
  reg ex_ready_i;

  wire ready_o;
  wire [127:0] result_o;
  wire [127:0] new_key_o;

  // Test variables
  reg [127:0] expected;
  reg [127:0] expected_key;

  // Instantiate aes_parallel module
  riscv_aes_parallel uut 
  (
    .clk(clk),
    .rst_n(rst_n),
    .enable_i(enable_i),
    .operator_i(operator_i),
    .op_a_i(op_a_i),
    .op_b_i(op_b_i),
    .round_i(round_i),
    .new_key_o(new_key_o),
    .result_o(result_o),
    .ready_o(ready_o),
    .ex_ready_i(ex_ready_i)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    $display("Running riscv_aes_parallel_tb...");

    // Initialize inputs
    rst_n       = 1'b0;
    enable_i    = 1'b0;
    operator_i  = 3'b100;
    op_a_i      = 0;
    op_b_i      = 0;
    round_i     = 4'b0000;
    ex_ready_i  = 1'b0;

    // Apply reset
    #10;
    rst_n = 1;

    // TEST CASE 0
    enable_i     = 1'b1;
    operator_i   = 3'b101; // aes_ei
    round_i      = 4'd0;
    op_b_i       = 128'h30303021_646C726F_57202C6F_6C6C6548; // plaintext
    op_a_i       = 128'h64726F77_73736170_35383034_65736563; // key
    expected     = 128'h54425F56_171F131F_62181C5B_091F002B;
    expected_key = 128'hB2091BF9_D67B748E_A50815FE_903025CA;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

     // TEST CASE 1
     enable_i   = 1'b1;
     operator_i = 3'b100; // aes_em
     round_i    = 4'd1;
     op_b_i     = 128'h54425F56_171F131F_62181C5B_091F002B; // plaintext
     op_a_i     = 128'hB2091BF9_D67B748E_A50815FE_903025CA; // key
     expected   = 128'h4F917078_CD0AC035_BD17A326_84A68C6C;

     #20
     $display("result_o = %h, expected = %h", result_o, expected);
     `assert(result_o, expected);

    // TEST CASE 2
    // We test entire encryption from:
    // https://www.kavaliro.com/wp-content/uploads/2014/03/AES.pdf

    // initial begin
    //   expected_keys[0]  = 128'h74616854_796D2073_6E754B20_75462067;
    //   expected_keys[1]  = 128'hF1FC32E2_88911291_E6E459B1_93A279D6;
    //   expected_keys[2]  = 128'h07200856_8FB11AC7_69554376_FAF73AA0;
    //   expected_keys[3]  = 128'hE70D60D2_68BC7A15_01E93963_FB1E03C3;
    //   expected_keys[4]  = 128'hC90212A1_A1BE68B4_A05751D7_5B495214;
    //   expected_keys[5]  = 128'h333B29B1_92854105_32D210D2_699B42C6;
    //   expected_keys[6]  = 128'h87C23DBD_15477CB8_27956C6A_4E0E2EAC;
    //   expected_keys[7]  = 128'h16ED96CC_03AAEA74_243F861E_6A31A8B2;
    //   expected_keys[8]  = 128'h21EF518E_2245BBFA_067A3DE4_6C4B9556;
    //   expected_keys[9]  = 128'h90BFE2BF_B2FA5945_B48064A1_D8CBF1F7;
    //   expected_keys[10] = 128'hF8DEFD28_4A24A46D_FEA4C0CC_266F313B;
    // end

    // ROUND 0
    enable_i     = 1'b1;
    operator_i   = 3'b101; // aes_ei
    round_i      = 4'd0;
    op_b_i       = 128'h6F775420_656E694E_20656E4F_206F7754; // plaintext
    op_a_i       = 128'h75462067_6E754B20_796D2073_74616854; // key
    expected     = 128'h1A317447_0B1B226E_59084E3C_540E1F00;
    expected_key = 128'h93A279D6_E6E459B1_88911291_F1FC32E2;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 1
    enable_i     = 1'b1;
    operator_i   = 3'b100; // aes_em
    round_i      = 4'd1;
    op_b_i       = 128'h1A317447_0B1B226E_59084E3C_540E1F00; // plaintext
    op_a_i       = 128'h93A279D6_E6E459B1_88911291_F1FC32E2; // key
    expected     = 128'hCEDF39CD_E8E2D459_BA1CB615_8B084758;
    expected_key = 128'hFAF73AA0_69554376_8FB11AC7_07200856;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 2
    enable_i     = 1'b1;
    operator_i   = 3'b100; // aes_em
    round_i      = 4'd2;
    op_b_i       = 128'hCEDF39CD_E8E2D459_BA1CB615_8B084758; // plaintext
    op_a_i       = 128'hFAF73AA0_69554376_8FB11AC7_07200856; // key
    expected     = 128'h377FF83D_FEEB0809_C8C0570E_62A9C643;
    expected_key = 128'hFB1E03C3_01E93963_68BC7A15_E70D60D2;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 3
    enable_i     = 1'b1;
    operator_i   = 3'b100; // aes_em
    round_i      = 4'd3;
    op_b_i       = 128'h377FF83D_FEEB0809_C8C0570E_62A9C643; // plaintext
    op_a_i       = 128'hFB1E03C3_01E93963_68BC7A15_E70D60D2; // key
    expected     = 128'hF134394B_5B373C99_237D7670_54307678;
    expected_key = 128'h5B495214_A05751D7_A1BE68B4_C90212A1;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 4
    enable_i     = 1'b1;
    operator_i   = 3'b100; // aes_em
    round_i      = 4'd4;
    op_b_i       = 128'hF134394B_5B373C99_237D7670_54307678; // plaintext
    op_a_i       = 128'h5B495214_A05751D7_A1BE68B4_C90212A1; // key
    expected     = 128'h206CB2E7_D3C9B104_E154FC08_ED51CAB1;
    expected_key = 128'h699B42C6_32D210D2_92854105_333B29B1;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 5
    enable_i     = 1'b1;
    operator_i   = 3'b100; // aes_em
    round_i      = 4'd5;
    op_b_i       = 128'h206CB2E7_D3C9B104_E154FC08_ED51CAB1; // plaintext
    op_a_i       = 128'h699B42C6_32D210D2_92854105_333B29B1; // key
    expected     = 128'h5691382F_32BD1C5D_F0225F23_6820519B;
    expected_key = 128'h4E0E2EAC_27956C6A_15477CB8_87C23DBD;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 6
    enable_i     = 1'b1;
    operator_i   = 3'b100; // aes_em
    round_i      = 4'd6;
    op_b_i       = 128'h5691382F_32BD1C5D_F0225F23_6820519B; // plaintext
    op_a_i       = 128'h4E0E2EAC_27956C6A_15477CB8_87C23DBD; // key
    expected     = 128'h75920F5E_402460C0_E82BA48F_77259314;
    expected_key = 128'h6A31A8B2_243F861E_03AAEA74_16ED96CC;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 7
    enable_i     = 1'b1;
    operator_i   = 3'b100; // aes_em
    round_i      = 4'd7;
    op_b_i       = 128'h75920F5E_402460C0_E82BA48F_77259314; // plaintext
    op_a_i       = 128'h6A31A8B2_243F861E_03AAEA74_16ED96CC; // key
    expected     = 128'hBD575285_953B0A4F_F8930643_5D8E3953;
    expected_key = 128'h6C4B9556_067A3DE4_2245BBFA_21EF518E;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 8
    enable_i     = 1'b1;
    operator_i   = 3'b100; // aes_em
    round_i      = 4'd8;
    op_b_i       = 128'hBD575285_953B0A4F_F8930643_5D8E3953; // plaintext
    op_a_i       = 128'h6C4B9556_067A3DE4_2245BBFA_21EF518E; // key
    expected     = 128'h541373A3_0A0FD3AF_A85ACE70_743C2566;
    expected_key = 128'hD8CBF1F7_B48064A1_B2FA5945_90BFE2BF;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 9
    enable_i     = 1'b1;
    operator_i   = 3'b100; // aes_em
    round_i      = 4'd9;
    op_b_i       = 128'h541373A3_0A0FD3AF_A85ACE70_743C2566; // plaintext
    op_a_i       = 128'hD8CBF1F7_B48064A1_B2FA5945_90BFE2BF; // key
    expected     = 128'h89303B7B_C4E6FCF0_659AD1A2_788B6609;
    expected_key = 128'h266F313B_FEA4C0CC_4A24A46D_F8DEFD28;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    $display("new_key_o = %h, expected_key = %h", new_key_o, expected_key);
    `assert(result_o, expected);
    `assert(new_key_o, expected_key);

    // ROUND 10
    enable_i     = 1'b1;
    operator_i   = 3'b110; // aes_ef
    round_i      = 4'd10;
    op_b_i       = 128'h89303B7B_C4E6FCF0_659AD1A2_788B6609; // plaintext
    op_a_i       = 128'h266F313B_FEA4C0CC_4A24A46D_F8DEFD28; // key
    expected     = 128'h3AD7021A_B3992240_F6201457_5F50C329;

    #20
    $display("result_o = %h, expected = %h", result_o, expected);
    `assert(result_o, expected);

    $display("All tests passed.");
    $finish;
  end

endmodule;