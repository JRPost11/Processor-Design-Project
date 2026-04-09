module riscv_aes_key
(
  input wire clk,
  input wire rst_n,
  input wire encrypt,
  input wire [3:0] round,
  input wire [127:0] old_key,
  output reg [127:0] new_key
);

  wire [31:0] word_0, word_1, word_2, word_3;
  wire [31:0] word_4, word_5, word_6, word_7;
  wire [31:0] f_o;

  assign word_3 = old_key[127:96];
  assign word_2 = old_key[ 95:64];
  assign word_1 = old_key[ 63:32];
  assign word_0 = old_key[ 31: 0];

  riscv_aes_f f_func
  (
    .word_i(encrypt ? word_3 : word_7),
    .count(round + encrypt),
    .word_o(f_o)
  );

  assign word_4 = word_0 ^ f_o;
  assign word_5 = encrypt ? (word_1 ^ word_4) : (word_0 ^ word_1);
  assign word_6 = encrypt ? (word_2 ^ word_5) : (word_1 ^ word_2);
  assign word_7 = encrypt ? (word_3 ^ word_6) : (word_2 ^ word_3);

  always @(*) begin
    new_key <= {word_7, word_6, word_5, word_4};
  end
  

endmodule