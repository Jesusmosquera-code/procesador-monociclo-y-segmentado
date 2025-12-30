// Unidad de extracción de inmediatos
module imm_generator (
    input  logic [31:0] instruction,
    input  logic [6:0]  opcode,
    output logic [31:0] immediate
);

    always_comb begin
        case (opcode)
            7'b0010011,      // ARITH_IMM
            7'b0000011:      // LOAD
                immediate = {{20{instruction[31]}}, instruction[31:20]};

            7'b0100011: begin  // STORE
                immediate = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            end

            7'b1100011: begin  // BRANCH
                immediate = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0};
            end

            7'b1101111: begin  // JAL
                immediate = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0};
            end

            7'b1100111: begin  // JALR
                immediate = {{20{instruction[31]}}, instruction[31:20]};
            end

            7'b0110111,      // LUI
            7'b0010111:      // AUIPC
                immediate = {instruction[31:12], 12'b0};

            default:
                immediate = 32'b0;
        endcase
    end

endmodule
