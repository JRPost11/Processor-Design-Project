module riscv_aes_key_tb;

  reg clk;
  reg rst_n;
  reg encrypt;
  reg [3:0] round;
  reg [127:0] old_key;
  wire [127:0] new_key;

  reg [127:0] expected_keys [0:10]; // Round 0 to 10
  integer i;

  // Instantiate the DUT
  riscv_aes_key uut (
    .clk(clk),
    .rst_n(rst_n),
    .encrypt(encrypt),
    .round(round),
    .old_key(old_key),
    .new_key(new_key)
  );

  // Clock generation
  initial begin
    clk = 0;
    forever #5 clk = ~clk; // 100 MHz clock
  end

  // Load expected round keys (from image)
  initial begin
    expected_keys[0]  = 128'h75462067_6E754B20_796D2073_74616854;
    expected_keys[1]  = 128'h93A279D6_E6E459B1_88911291_F1FC32E2;
    expected_keys[2]  = 128'hFAF73AA0_69554376_8FB11AC7_07200856;
    expected_keys[3]  = 128'hFB1E03C3_01E93963_68BC7A15_E70D60D2;
    expected_keys[4]  = 128'h5B495214_A05751D7_A1BE68B4_C90212A1;
    expected_keys[5]  = 128'h699B42C6_32D210D2_92854105_333B29B1;
    expected_keys[6]  = 128'h4E0E2EAC_27956C6A_15477CB8_87C23DBD;
    expected_keys[7]  = 128'h6A31A8B2_243F861E_03AAEA74_16ED96CC;
    expected_keys[8]  = 128'h6C4B9556_067A3DE4_2245BBFA_21EF518E;
    expected_keys[9]  = 128'hD8CBF1F7_B48064A1_B2FA5945_90BFE2BF;
    expected_keys[10] = 128'h266F313B_FEA4C0CC_4A24A46D_F8DEFD28;
  end

  // Test 1
  // https://www.kavaliro.com/wp-content/uploads/2014/03/AES.pdf
  initial begin
    rst_n = 0;
    encrypt = 1;
    round = 0;
    old_key = expected_keys[0];
    
    #10
    
    rst_n = 1;
    $display("Test Case 1 - Started");
    for (i = 1; i <= 10; i = i + 1) begin
      if (new_key !== expected_keys[i]) begin
        $display("Round %0d FAILED. Got %h, expected %h", i, new_key, expected_keys[i]);
      end else begin
        $display("Round %0d passed.", i);
      end

      round = round + 1;
      old_key = new_key;
      #10; // Wait a moment for output to stabilize
    end

    $display("Test Case 1 - Finished");
    
    rst_n = 0;
    encrypt = 0;
    round = 10;
    old_key = expected_keys[10];

    #10

    rst_n = 1;
    $display("Test Case 2 (Inverse) - Started");
    for (i = 9; i >= 0; i = i - 1) begin
      if (new_key !== expected_keys[i]) begin
        $display("Round %0d FAILED. Got %h, expected %h", i, new_key, expected_keys[i]);
      end else begin
        $display("Round %0d passed.", i);
      end

      round = round - 1;
      old_key = new_key;
      #10; // Wait a moment for output to stabilize
    end

    $display("Test Case 2 - Finished");

    $finish;
  end

endmodule
