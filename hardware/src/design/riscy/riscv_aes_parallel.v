
module riscv_aes_parallel
(
  input  wire         clk,
  input  wire         rst_n,

  input  wire         enable_i,
  input  wire [  2:0] operator_i,

  input  wire [127:0] op_a_i,
  input  wire [127:0] op_b_i,

  input  wire [  3:0] round_i,

  output reg  [127:0] new_key_o,
  output reg  [127:0] result_o,

  output wire         ready_o,
  input  wire         ex_ready_i
);

  assign ready_o = 1'b1; // VERY IMPORTANT, DO NOT REMOVE UNLESS AES BECOMES MULTICYCLE

  wire        init;
  wire        encrypt;

  wire [31:0] normal_columns_a      [3:0];
  wire [31:0] normal_columns_b      [3:0];
  wire [31:0] shifted_columns_b     [3:0];
  wire [31:0] inv_shifted_columns_b [3:0];
  wire [31:0] temp_input_b          [3:0];
  wire [31:0] temp_results          [3:0];
  
  assign init    = operator_i[0];
  assign encrypt = operator_i[2];

  assign normal_columns_a[0] = op_a_i[ 31: 0];
  assign normal_columns_a[1] = op_a_i[ 63:32];
  assign normal_columns_a[2] = op_a_i[ 95:64];
  assign normal_columns_a[3] = op_a_i[127:96];

  assign normal_columns_b[0] = op_b_i[ 31: 0];
  assign normal_columns_b[1] = op_b_i[ 63:32];
  assign normal_columns_b[2] = op_b_i[ 95:64];
  assign normal_columns_b[3] = op_b_i[127:96];

  // Wire the right bytes to the right columns, effectively implementing the ShiftRows step
  assign shifted_columns_b[0] = {op_b_i[127:120], op_b_i[ 87: 80], op_b_i[ 47: 40], op_b_i[  7:  0]};
  assign shifted_columns_b[1] = {op_b_i[ 31: 24], op_b_i[119:112], op_b_i[ 79: 72], op_b_i[ 39: 32]};
  assign shifted_columns_b[2] = {op_b_i[ 63: 56], op_b_i[ 23: 16], op_b_i[111:104], op_b_i[ 71: 64]};
  assign shifted_columns_b[3] = {op_b_i[ 95: 88], op_b_i[ 55: 48], op_b_i[ 15:  8], op_b_i[103: 96]};

  // Wire the right bytes to the right columns, effectively implementing the InvShiftRows step for decryption
  assign inv_shifted_columns_b[0] = {op_b_i[ 63: 56], op_b_i[ 87: 80], op_b_i[111:104], op_b_i[  7:  0]};
  assign inv_shifted_columns_b[1] = {op_b_i[ 95: 88], op_b_i[119:112], op_b_i[ 15:  8], op_b_i[ 39: 32]};
  assign inv_shifted_columns_b[2] = {op_b_i[127:120], op_b_i[ 23: 16], op_b_i[ 47: 40], op_b_i[ 71: 64]};
  assign inv_shifted_columns_b[3] = {op_b_i[ 31: 24], op_b_i[ 55: 48], op_b_i[ 79: 72], op_b_i[103: 96]};
  
  assign temp_input_b[0] = init ? normal_columns_b[0] : (encrypt ? shifted_columns_b[0] : inv_shifted_columns_b[0]);
  assign temp_input_b[1] = init ? normal_columns_b[1] : (encrypt ? shifted_columns_b[1] : inv_shifted_columns_b[1]);
  assign temp_input_b[2] = init ? normal_columns_b[2] : (encrypt ? shifted_columns_b[2] : inv_shifted_columns_b[2]);
  assign temp_input_b[3] = init ? normal_columns_b[3] : (encrypt ? shifted_columns_b[3] : inv_shifted_columns_b[3]);

  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin
      riscv_aes_column column 
      (
        .operator_i(operator_i),
        .op_a_i(normal_columns_a[i]),
        .op_b_i(temp_input_b[i]),
        .result_o(temp_results[i])
      );
    end
  endgenerate

  always @(*)
  begin
    result_o = {temp_results[3], temp_results[2], temp_results[1], temp_results[0]};
  end

  wire [127:0] new_key;

  riscv_aes_key key_gen
  (
    .clk      ( clk       ),
    .rst_n    ( rst_n     ),
    .encrypt  ( encrypt   ),
    .round    ( round_i   ),
    .old_key  ( op_a_i    ),
    .new_key  ( new_key   )
  );

  always @(*)
  begin
    new_key_o = new_key;
  end

endmodule
