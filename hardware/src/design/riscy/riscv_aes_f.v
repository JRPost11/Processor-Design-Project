module riscv_aes_f
(
  input wire [31:0] word_i,
  input wire [3:0] count,
  output wire [31:0] word_o
);

  wire [31:0] slr_o; 
  wire [31:0] sbox_o;

  // assign slr_o = (word_i << 8) ^ (word_i >> 24);
  assign slr_o = {word_i[7:0], word_i[31:8]}; // actually shifts right because words are inverted in hardware

  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin
      riscv_aes_sbox sbox 
      (
        .data_i(slr_o[(i + 1) * 8 - 1: i * 8]),
        .encrypt_i(1'b1),
        .data_o(sbox_o[(i + 1) * 8 - 1:i * 8])
      );
    end
  endgenerate

  function [31:0] rcon;
    input [3:0] count;
    begin
      case (count)
        4'd1:    rcon=32'h01;
        4'd2:    rcon=32'h02;
        4'd3:    rcon=32'h04;  
        4'd4:    rcon=32'h08;  
        4'd5:    rcon=32'h10;  
        4'd6:    rcon=32'h20; 
        4'd7:    rcon=32'h40;  
        4'd8:    rcon=32'h80;  
        4'd9:    rcon=32'h1B;  
        4'd10:    rcon=32'h36; 
        default: rcon=32'h0;
      endcase
    end
  endfunction

  assign word_o = rcon(count) ^ sbox_o;

endmodule