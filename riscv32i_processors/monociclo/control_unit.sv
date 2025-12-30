// Control unit para RV32I monociclo
module control_unit (
    input  logic [6:0]  opcode,
    input  logic [2:0]  funct3,
    input  logic [6:0]  funct7,
    output logic [3:0]  alu_op,
    output logic [2:0]  branch_type,
    output logic        reg_write,
    output logic        mem_read,
    output logic        mem_write,
    output logic        alu_src_b,      // 0: registro, 1: inmediato
    output logic        result_src,     // 0: ALU, 1: memoria
    output logic        pc_src,         // 0: PC+4, 1: branch target
    output logic [1:0]  mem_size,
    output logic        sign_extend
);

    always_comb begin
        // Valores por defecto
        alu_op = 4'b0;
        branch_type = 3'b0;
        reg_write = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;
        alu_src_b = 1'b0;
        result_src = 1'b0;
        pc_src = 1'b0;
        mem_size = 2'b10;  // word por defecto
        sign_extend = 1'b1;

        case (opcode)
            7'b0110111: begin  // LUI
                alu_op = 4'b0;
                reg_write = 1'b1;
                alu_src_b = 1'b1;
            end

            7'b0010111: begin  // AUIPC
                alu_op = 4'b0;
                reg_write = 1'b1;
                alu_src_b = 1'b1;
            end

            7'b1101111: begin  // JAL
                alu_op = 4'b0;
                reg_write = 1'b1;
                pc_src = 1'b1;
            end

            7'b1100111: begin  // JALR
                alu_op = 4'b0;
                reg_write = 1'b1;
                pc_src = 1'b1;
            end

            7'b1100011: begin  // BRANCH (BEQ, BNE, BLT, BGE, BLTU, BGEU)
                branch_type = funct3;
                alu_op = 4'b0001;  // SUB para comparar
                pc_src = 1'b1;
            end

            7'b0000011: begin  // LOAD (LB, LH, LW, LBU, LHU)
                mem_size = funct3[1:0];
                sign_extend = ~funct3[2];
                reg_write = 1'b1;
                mem_read = 1'b1;
                alu_src_b = 1'b1;
                result_src = 1'b1;
            end

            7'b0100011: begin  // STORE (SB, SH, SW)
                mem_size = funct3[1:0];
                mem_write = 1'b1;
                alu_src_b = 1'b1;
            end

            7'b0010011: begin  // ARITH_IMM (ADDI, SLTI, SLTIU, ANDI, ORI, XORI, SLLI, SRLI, SRAI)
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                case (funct3)
                    3'b000: alu_op = 4'b0000;  // ADDI
                    3'b001: alu_op = 4'b0101;  // SLLI
                    3'b010: alu_op = 4'b1000;  // SLTI
                    3'b011: alu_op = 4'b1001;  // SLTIU
                    3'b100: alu_op = 4'b0100;  // XORI
                    3'b101: alu_op = (funct7[5] ? 4'b0111 : 4'b0110);  // SRAI / SRLI
                    3'b110: alu_op = 4'b0011;  // ORI
                    3'b111: alu_op = 4'b0010;  // ANDI
                endcase
            end

            7'b0110011: begin  // ARITH (ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND)
                reg_write = 1'b1;
                case (funct3)
                    3'b000: alu_op = (funct7[5] ? 4'b0001 : 4'b0000);  // ADD / SUB
                    3'b001: alu_op = 4'b0101;  // SLL
                    3'b010: alu_op = 4'b1000;  // SLT
                    3'b011: alu_op = 4'b1001;  // SLTU
                    3'b100: alu_op = 4'b0100;  // XOR
                    3'b101: alu_op = (funct7[5] ? 4'b0111 : 4'b0110);  // SRA / SRL
                    3'b110: alu_op = 4'b0011;  // OR
                    3'b111: alu_op = 4'b0010;  // AND
                endcase
            end

            default: begin
                // Instrucción desconocida
            end
        endcase
    end

endmodule
