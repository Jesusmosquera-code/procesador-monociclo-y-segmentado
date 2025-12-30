// Procesador RISC-V RV32I - Monociclo
module rv32i_monociclo (
    input  logic        clk,
    input  logic        rst
);

    // Signals
    logic [31:0] pc;
    logic [31:0] pc_next;
    logic [31:0] instruction;
    logic [4:0]  rs1, rs2, rd;
    logic [2:0]  funct3;
    logic [6:0]  funct7, opcode;
    logic [31:0] immediate;
    logic [31:0] reg_read_data1, reg_read_data2;
    logic [31:0] alu_operand_a, alu_operand_b;
    logic [31:0] alu_result;
    logic [3:0]  alu_op;
    logic [2:0]  branch_type;
    logic        reg_write, mem_read, mem_write;
    logic        alu_src_b, result_src, pc_src;
    logic [1:0]  mem_size;
    logic        sign_extend;
    logic        zero_flag;
    logic        branch_taken;
    logic [31:0] mem_read_data;
    logic [31:0] write_back_data;

    // PC Update
    always_ff @(posedge clk or negedge rst) begin
        if (!rst)
            pc <= 32'b0;
        else
            pc <= pc_next;
    end

    // Fetch stage
    instruction_memory im (
        .address(pc),
        .instruction(instruction)
    );

    // Decode stage
    assign opcode = instruction[6:0];
    assign rd = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];
    assign funct7 = instruction[31:25];

    imm_generator imm_gen (
        .instruction(instruction),
        .opcode(opcode),
        .immediate(immediate)
    );

    register_file regfile (
        .clk(clk),
        .rst(rst),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(write_back_data),
        .write_en(reg_write),
        .read_data1(reg_read_data1),
        .read_data2(reg_read_data2)
    );

    control_unit ctrl (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .alu_op(alu_op),
        .branch_type(branch_type),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_src_b(alu_src_b),
        .result_src(result_src),
        .pc_src(pc_src),
        .mem_size(mem_size),
        .sign_extend(sign_extend)
    );

    // Execute stage
    assign alu_operand_a = reg_read_data1;
    assign alu_operand_b = alu_src_b ? immediate : reg_read_data2;

    alu alu_unit (
        .operand_a(alu_operand_a),
        .operand_b(alu_operand_b),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(zero_flag),
        .less_than(),
        .less_than_unsigned()
    );

    // Branch evaluation
    always_comb begin
        branch_taken = 1'b0;
        case (branch_type)
            3'b000: branch_taken = zero_flag;           // BEQ
            3'b001: branch_taken = ~zero_flag;          // BNE
            3'b100: branch_taken = alu_result[0];       // BLT
            3'b101: branch_taken = ~alu_result[0];      // BGE
            3'b110: branch_taken = alu_result[0];       // BLTU
            3'b111: branch_taken = ~alu_result[0];      // BGEU
            default: branch_taken = 1'b0;
        endcase
    end

    // Memory stage
    data_memory dmem (
        .clk(clk),
        .rst(rst),
        .address(alu_result),
        .write_data(reg_read_data2),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_size(mem_size),
        .sign_extend(sign_extend),
        .read_data(mem_read_data)
    );

    // Write-back stage
    assign write_back_data = result_src ? mem_read_data : alu_result;

    // PC calculation
    always_comb begin
        if (pc_src && branch_taken)
            pc_next = pc + immediate;
        else
            pc_next = pc + 4;
    end

endmodule
