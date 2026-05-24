// 8-bit ALU
// Supports 8 operations selected by a 4-bit opcode
// Outputs 8-bit result plus zero and carry flags

module alu (
    input wire [7:0]  a,      // first operand
    input wire [7:0]  b,      // second operand
    input wire [3:0]  opcode, // selects which operation to perform
    output reg [7:0]  result, // 8-bit output
    output reg        zero,   // goes high when result is 0
    output reg        carry   // goes high when result overflows 8 bits
);

    // 9-bit temp register to catch carry/overflow
    // we need 9 bits because 255+255=510 which needs 9 bits to represent
    reg [8:0] temp;

    // combinational block - no clock needed, result updates instantly with inputs
    always @(*) begin
        temp  = 9'd0;
        carry = 0;

        case (opcode)
            4'b0000: temp = a + b;           // ADD - carry goes high if result > 255
            4'b0001: temp = a - b;           // SUB
            4'b0010: temp = a & b;           // AND - bitwise
            4'b0011: temp = a | b;           // OR  - bitwise
            4'b0100: temp = a ^ b;           // XOR - bitwise
            4'b0101: temp = a << 1;          // LEFT SHIFT by 1 (same as multiply by 2)
            4'b0110: temp = (a > b) ? (a - b) : (b - a); // ABS DIFF - always positive
            4'b0111: temp = ((a + b) > 9'h0FF) ? 9'h0FF : a + b; // SAT ADD - caps at 255
            default: temp = 9'd0;            // unknown opcode, output 0
        endcase

        result = temp[7:0]; // bottom 8 bits are the actual result
        carry  = temp[8];   // 9th bit is the carry/overflow flag
        zero   = (result == 8'd0) ? 1 : 0; // zero flag - high when result is 0
    end

endmodule