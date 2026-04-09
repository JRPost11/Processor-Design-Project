`define assert(signal, value) \
if (signal !== value) begin \
    $display("ASSERTION FAILED in %m: signal != value"); \
    $finish; \
end

module riscv_aes_mixed_tb;

    reg  [7:0]  data_i;
    reg         encrypt_i;
    wire [31:0] data_o;

    reg [31:0] expected;

    // Instantiable MixColumns module
    riscv_aes_mixed mc0 (
        .data_i(data_i),
        .encrypt_i(encrypt_i),
        .data_o(data_o)
    );

    initial begin
        $display("data_i     | data_o (actual)    | data_o (expected)");

        // Encryption Tests
        data_i = 8'h6C; encrypt_i = 1'b1; expected = 32'hB4_6C_6C_D8; #10;
        $display("%h    | %h      | %h", data_i, data_o, expected);
        `assert(data_o, expected);
        
        data_i = 8'h00; encrypt_i = 1'b1; expected = 32'h00_00_00_00; #10;
        $display("%h    | %h      | %h", data_i, data_o, expected);
        `assert(data_o, expected);

        data_i = 8'hFF; encrypt_i = 1'b1; expected = 32'h1A_FF_FF_E5; #10;
        $display("%h    | %h      | %h", data_i, data_o, expected);
        `assert(data_o, expected);

        // Decryption Tests
        data_i = 8'h6C; encrypt_i = 1'b0; expected = 32'hF9_8A_21_3E; #10;
        $display("%h    | %h      | %h", data_i, data_o, expected);
        `assert(data_o, expected);
        
        data_i = 8'h00; encrypt_i = 1'b0; expected = 32'h00_00_00_00; #10;
        $display("%h    | %h      | %h", data_i, data_o, expected);
        `assert(data_o, expected);

        data_i = 8'hFF; encrypt_i = 1'b0; expected = 32'hA3_97_46_8D; #10;
        $display("%h    | %h      | %h", data_i, data_o, expected);
        `assert(data_o, expected);

        $display("All tests passed");
        $finish;
    end

endmodule
