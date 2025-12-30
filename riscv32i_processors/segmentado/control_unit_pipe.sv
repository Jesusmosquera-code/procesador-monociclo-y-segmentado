// Unidad de control para procesador segmentado
module control_unit_pipe (
    input  logic [6:0]  opcode,
    input  logic [2:0]  funct3,
    input  logic [6:0]  funct7,
    output logic [3:0]  alu_op,
    output logic [2:0]  branch_type,
    output logic        reg_write,
    output logic        mem_read,
    output logic        mem_write,
    output logic        alu_src_b,
    output logic        result_src,
    output logic        pc_src,
    output logic [1:0]  mem_size,
    output logic        sign_extend
);

    always_comb begin
        alu_op = 4'b0;
        branch_type = 3'b0;
        reg_write = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;
        alu_src_b = 1'b0;
        result_src = 1'b0;
        pc_src = 1'b0;
        mem_size = 2'b10;
        sign_extend = 1'b1;

        case (opcode)
            7'b0110111: begin
                alu_op = 4'b0;
                reg_write = 1'b1;
                alu_src_b = 1'b1;
            end

            7'b0010111: begin
                alu_op = 4'b0;
                reg_write = 1'b1;
                alu_src_b = 1'b1;
            end

            7'b1101111: begin
                alu_op = 4'b0;
                reg_write = 1'b1;
                pc_src = 1'b1;
            end

            7'b1100111: begin
                alu_op = 4'b0;
                reg_write = 1'b1;
                pc_src = 1'b1;
            end

            7'b1100011: begin
                branch_type = funct3;
                alu_op = 4'b0001;
                pc_src = 1'b1;
            end

            7'b0000011: begin
                mem_size = funct3[1:0];
                sign_extend = ~funct3[2];
                reg_write = 1'b1;
                mem_read = 1'b1;
                alu_src_b = 1'b1;
                result_src = 1'b1;
            end

            7'b0100011: begin
                mem_size = funct3[1:0];
                mem_write = 1'b1;
                alu_src_b = 1'b1;
            end

            7'b0010011: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                case (funct3)
                    3'b000: alu_op = 4'b0000;
                    3'b001: alu_op = 4'b0101;
                    3'b010: alu_op = 4'b1000;
                    3'b011: alu_op = 4'b1001;
                    3'b100: alu_op = 4'b0100;
                    3'b101: alu_op = (funct7[5] ? 4'b0111 : 4'b0110);
                    3'b110: alu_op = 4'b0011;
                    3'b111: alu_op = 4'b0010;
                endcase
            end

            7'b0110011: begin
                reg_write = 1'b1;
                case (funct3)
                    3'b000: alu_op = (funct7[5] ? 4'b0001 : 4'b0000);
                    3'b001: alu_op = 4'b0101;
                    3'b010: alu_op = 4'b1000;
                    3'b011: alu_op = 4'b1001;
                    3'b100: alu_op = 4'b0100;
                    3'b101: alu_op = (funct7[5] ? 4'b0111 : 4'b0110);
                    3'b110: alu_op = 4'b0011;
                    3'b111: alu_op = 4'b0010;
                endcase
            end

            default: begin
            end
        endcase
    end

endmodule
