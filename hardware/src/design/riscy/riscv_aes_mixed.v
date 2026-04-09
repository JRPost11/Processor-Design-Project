
module riscv_aes_mixed
(
  input  wire [ 7:0] data_i,
  input  wire        encrypt_i,
  output wire [31:0] data_o
);

  function [7:0] xt2;
    input [7:0] x;

    begin
      // IF MSB = 1, additional XOR
      xt2 = x[7] ? ((x << 1) ^ 8'h1B) : (x << 1);
    end
  endfunction

  function [7:0] gf_mul; 
    input [7:0] x; 
    input [3:0] c;

    begin 
      gf_mul = (
        (c[0] ?              (x) : (8'h00)) ^
        (c[1] ?           xt2(x) : (8'h00)) ^
        (c[2] ?      xt2(xt2(x)) : (8'h00)) ^
        (c[3] ? xt2(xt2(xt2(x))) : (8'h00))
      );
    end
  endfunction

  assign data_o = encrypt_i ?
    {gf_mul(data_i, 4'h3), gf_mul(data_i, 4'h1), gf_mul(data_i, 4'h1), gf_mul(data_i, 4'h2)} :
    {gf_mul(data_i, 4'hB), gf_mul(data_i, 4'hD), gf_mul(data_i, 4'h9), gf_mul(data_i, 4'hE)};

endmodule
