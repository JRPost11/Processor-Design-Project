`define assert(signal, value) \
if (signal !== value) begin \
    $display("ASSERTION FAILED in %m: signal != value"); \
    $finish; \
end

module riscv_aes_sbox_tb;

  reg  [7:0] data_i;
  reg        encrypt_i;
  wire [7:0] data_o;
  
  reg  [7:0] expected;

  // Instantiate S-box module
  riscv_aes_sbox uut (
    .data_i(data_i),
    .encrypt_i(encrypt_i),
    .data_o(data_o)
  );

  // Test stimulus
  initial begin    
    $display("in     | out (actual)    | out (expected)");

    // Encryption Tests
    encrypt_i=1'b1;
    data_i = 8'h00; expected = 8'h63; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);
    
    data_i = 8'h01; expected = 8'h7c; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);

    data_i = 8'h1f; expected = 8'hc0; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);
    
    data_i = 8'h32; expected = 8'h23; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);

    data_i = 8'h63; expected = 8'hfb; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);
    
    data_i = 8'h7f; expected = 8'hd2; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);

    data_i = 8'hff; expected = 8'h16; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);

    // Decryption Tests
    encrypt_i=1'b0;
    data_i = 8'h00; expected = 8'h52; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);
    
    data_i = 8'h01; expected = 8'h09; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);

    data_i = 8'h1f; expected = 8'hcb; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);
    
    data_i = 8'h32; expected = 8'ha1; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);

    data_i = 8'h63; expected = 8'h00; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);
    
    data_i = 8'h7f; expected = 8'h6b; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);

    data_i = 8'hff; expected = 8'h7d; #10;
    $display("%h     | %h      | %h", data_i, data_o, expected);
    `assert(data_o, expected);
    
    $display("All tests passed");
    $finish;
  end

endmodule
