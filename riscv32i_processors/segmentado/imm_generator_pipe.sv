// Generador de inmediatos para procesador segmentado
module imm_generator_pipe (
    input  logic [31:0] instruction,
    input  logic [6:0]  opcode,
    output logic [31:0] immediate
);

    always_comb begin
        case (opcode)
            7'b0010011,
            7'b0000011:
                immediate = {{20{instruction[31]}}, instruction[31:20]};

            7'b0100011: begin
                immediate = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            end

            7'b1100011: begin
                immediate = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0};
            end

            7'b1101111: begin
                immediate = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0};
            end

            7'b1100111: begin
                immediate = {{20{instruction[31]}}, instruction[31:20]};
            end

            7'b0110111,
            7'b0010111:
                immediate = {instruction[31:12], 12'b0};

            default:
                immediate = 32'b0;
        endcase
    end

endmodule
