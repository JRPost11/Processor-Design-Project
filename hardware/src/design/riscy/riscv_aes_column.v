module riscv_aes_column
(
  input  wire [ 2:0] operator_i,

  input  wire [31:0] op_a_i, // key
  input  wire [31:0] op_b_i, // state

  output reg  [31:0] result_o
);

  wire        init;
  wire        final;
  wire        encrypt;

  wire [ 7:0] si                     [3:0];
  wire [ 7:0] so                     [3:0];
  wire [ 7:0] pre_mixed_added_key    [3:0];
  wire [ 7:0] split_key              [3:0];
  wire [31:0] mixed                  [3:0];
  wire [31:0] pre_xor_result         [3:0];
  wire [31:0] pre_xor_result_shifted [3:0];
  wire [31:0] pre_key_result;

  assign init    = operator_i[0];
  assign final   = operator_i[1];
  assign encrypt = operator_i[2];

  assign si[0] = op_b_i[ 7:0];
  assign si[1] = op_b_i[15:8];
  assign si[2] = op_b_i[23:16];
  assign si[3] = op_b_i[31:24];

  assign split_key[0] = op_a_i[ 7:0];
  assign split_key[1] = op_a_i[15:8];
  assign split_key[2] = op_a_i[23:16];
  assign split_key[3] = op_a_i[31:24];

  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin
      riscv_aes_sbox aes_sbox
      (
        .data_i (si[i]),
        .encrypt_i (encrypt),
        .data_o (so[i])
      );

      assign pre_mixed_added_key[i] = so[i] ^ split_key[i];

      riscv_aes_mixed aes_mixed
      (
        .data_i (encrypt ? so[i] : pre_mixed_added_key[i]),
        .encrypt_i (encrypt),
        .data_o (mixed[i])
      );

      // final == 1 (final), don't use mixed
      // final == 0 (middle), use mixed
      assign pre_xor_result[i] = final ? {24'h000000, so[i]} : mixed[i];
    end
  endgenerate

  assign pre_xor_result_shifted[0] = pre_xor_result[0];
  assign pre_xor_result_shifted[1] = {pre_xor_result[1][23:0], pre_xor_result[1][31:24]};
  assign pre_xor_result_shifted[2] = {pre_xor_result[2][15:0], pre_xor_result[2][31:16]};
  assign pre_xor_result_shifted[3] = {pre_xor_result[3][ 7:0], pre_xor_result[3][31: 8]};

  assign pre_key_result = init ? op_b_i : pre_xor_result_shifted[0] ^ pre_xor_result_shifted[1] ^ pre_xor_result_shifted[2] ^ pre_xor_result_shifted[3];

  always @(*)
  begin
    result_o = (encrypt || init || final) ? op_a_i ^ pre_key_result : pre_key_result;
  end

endmodule