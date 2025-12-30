// ALU - Arithmetic Logic Unit para RV32I
module alu (
    input  logic [31:0] operand_a,
    input  logic [31:0] operand_b,
    input  logic [3:0]  alu_op,
    output logic [31:0] result,
    output logic        zero,
    output logic        less_than,
    output logic        less_than_unsigned
);

    logic [32:0] sum;
    logic [32:0] diff;
    logic signed [31:0] a_signed;
    logic signed [31:0] b_signed;
    
    assign a_signed = $signed(operand_a);
    assign b_signed = $signed(operand_b);
    
    // Calcular suma y resta
    assign sum  = operand_a + operand_b;
    assign diff = operand_a - operand_b;

    // Comparaciones
    assign less_than = (a_signed < b_signed) ? 1'b1 : 1'b0;
    assign less_than_unsigned = (operand_a < operand_b) ? 1'b1 : 1'b0;

    always_comb begin
        case (alu_op)
            4'b0000: result = sum[31:0];                           // ADD
            4'b0001: result = diff[31:0];                          // SUB
            4'b0010: result = operand_a & operand_b;               // AND
            4'b0011: result = operand_a | operand_b;               // OR
            4'b0100: result = operand_a ^ operand_b;               // XOR
            4'b0101: result = operand_a << operand_b[4:0];         // SLL
            4'b0110: result = operand_a >> operand_b[4:0];         // SRL
            4'b0111: result = $signed(operand_a) >>> operand_b[4:0]; // SRA
            4'b1000: result = {31'b0, less_than};                  // SLT
            4'b1001: result = {31'b0, less_than_unsigned};         // SLTU
            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0) ? 1'b1 : 1'b0;

endmodule
