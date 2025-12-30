// Procesador RISC-V RV32I - Segmentado (5 etapas)
// Etapas: Fetch -> Decode -> Execute -> Memory -> Write-back

module rv32i_segmentado (
    input  logic        clk,
    input  logic        rst
);

    // ============ Registros de pipeline ============
    
    // IF/ID Pipeline Register
    logic [31:0] if_id_pc;
    logic [31:0] if_id_instruction;
    
    // ID/EX Pipeline Register
    logic [31:0] id_ex_pc;
    logic [31:0] id_ex_operand_a;
    logic [31:0] id_ex_operand_b;
    logic [31:0] id_ex_immediate;
    logic [4:0]  id_ex_rd;
    logic [3:0]  id_ex_alu_op;
    logic [2:0]  id_ex_branch_type;
    logic        id_ex_reg_write;
    logic        id_ex_mem_read;
    logic        id_ex_mem_write;
    logic        id_ex_result_src;
    logic        id_ex_pc_src;
    logic [1:0]  id_ex_mem_size;
    logic        id_ex_sign_extend;
    logic [31:0] id_ex_write_value;

    // EX/MEM Pipeline Register
    logic [31:0] ex_mem_alu_result;
    logic [31:0] ex_mem_write_value;
    logic [4:0]  ex_mem_rd;
    logic        ex_mem_reg_write;
    logic        ex_mem_mem_read;
    logic        ex_mem_mem_write;
    logic        ex_mem_result_src;
    logic [1:0]  ex_mem_mem_size;
    logic        ex_mem_sign_extend;

    // MEM/WB Pipeline Register
    logic [31:0] mem_wb_alu_result;
    logic [31:0] mem_wb_mem_data;
    logic [4:0]  mem_wb_rd;
    logic        mem_wb_reg_write;
    logic        mem_wb_result_src;

    // ============ Señales de control ============
    logic [6:0]  opcode;
    logic [2:0]  funct3;
    logic [6:0]  funct7;
    logic [4:0]  rs1, rs2, rd;
    logic [31:0] immediate;
    logic [31:0] reg_read_data1, reg_read_data2;
    logic [3:0]  alu_op;
    logic [2:0]  branch_type;
    logic        reg_write, mem_read, mem_write;
    logic        alu_src_b, result_src, pc_src;
    logic [1:0]  mem_size;
    logic        sign_extend;
    
    // ============ Señales ALU ============
    logic [31:0] alu_operand_a, alu_operand_b;
    logic [31:0] alu_result;
    logic        zero_flag;
    
    // ============ Señales de memoria ============
    logic [31:0] mem_read_data;
    logic [31:0] write_back_data;
    
    // ============ PC y control de flujo ============
    logic [31:0] pc;
    logic [31:0] pc_next;
    logic [31:0] instruction;
    logic        branch_taken;

    // ============ ETAPA 1: FETCH ============
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            pc <= 32'b0;
        end else begin
            pc <= pc_next;
        end
    end

    instruction_memory_pipe im (
        .address(pc),
        .instruction(instruction)
    );

    // Pipeline register IF/ID
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            if_id_pc <= 32'b0;
            if_id_instruction <= 32'h00000013;  // nop
        end else begin
            if_id_pc <= pc;
            if_id_instruction <= instruction;
        end
    end

    // ============ ETAPA 2: DECODE ============
    assign opcode = if_id_instruction[6:0];
    assign rd = if_id_instruction[11:7];
    assign funct3 = if_id_instruction[14:12];
    assign rs1 = if_id_instruction[19:15];
    assign rs2 = if_id_instruction[24:20];
    assign funct7 = if_id_instruction[31:25];

    imm_generator_pipe imm_gen (
        .instruction(if_id_instruction),
        .opcode(opcode),
        .immediate(immediate)
    );

    register_file_pipe regfile (
        .clk(clk),
        .rst(rst),
        .rs1(rs1),
        .rs2(rs2),
        .rd(mem_wb_rd),
        .write_data(write_back_data),
        .write_en(mem_wb_reg_write),
        .read_data1(reg_read_data1),
        .read_data2(reg_read_data2)
    );

    control_unit_pipe ctrl (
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

    // Pipeline register ID/EX
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            id_ex_pc <= 32'b0;
            id_ex_operand_a <= 32'b0;
            id_ex_operand_b <= 32'b0;
            id_ex_immediate <= 32'b0;
            id_ex_rd <= 5'b0;
            id_ex_alu_op <= 4'b0;
            id_ex_branch_type <= 3'b0;
            id_ex_reg_write <= 1'b0;
            id_ex_mem_read <= 1'b0;
            id_ex_mem_write <= 1'b0;
            id_ex_result_src <= 1'b0;
            id_ex_pc_src <= 1'b0;
            id_ex_mem_size <= 2'b0;
            id_ex_sign_extend <= 1'b0;
            id_ex_write_value <= 32'b0;
        end else begin
            id_ex_pc <= if_id_pc;
            id_ex_operand_a <= reg_read_data1;
            id_ex_operand_b <= reg_read_data2;
            id_ex_immediate <= immediate;
            id_ex_rd <= rd;
            id_ex_alu_op <= alu_op;
            id_ex_branch_type <= branch_type;
            id_ex_reg_write <= reg_write;
            id_ex_mem_read <= mem_read;
            id_ex_mem_write <= mem_write;
            id_ex_result_src <= result_src;
            id_ex_pc_src <= pc_src;
            id_ex_mem_size <= mem_size;
            id_ex_sign_extend <= sign_extend;
            id_ex_write_value <= reg_read_data2;
        end
    end

    // ============ ETAPA 3: EXECUTE ============
    assign alu_operand_a = id_ex_operand_a;
    assign alu_operand_b = id_ex_alu_op[3] ? id_ex_immediate : id_ex_operand_b;

    alu_pipe alu_unit (
        .operand_a(alu_operand_a),
        .operand_b(alu_operand_b),
        .alu_op(id_ex_alu_op),
        .result(alu_result),
        .zero(zero_flag),
        .less_than(),
        .less_than_unsigned()
    );

    // Evaluación de branches
    always_comb begin
        branch_taken = 1'b0;
        case (id_ex_branch_type)
            3'b000: branch_taken = zero_flag;
            3'b001: branch_taken = ~zero_flag;
            3'b100: branch_taken = alu_result[0];
            3'b101: branch_taken = ~alu_result[0];
            3'b110: branch_taken = alu_result[0];
            3'b111: branch_taken = ~alu_result[0];
            default: branch_taken = 1'b0;
        endcase
    end

    // Pipeline register EX/MEM
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            ex_mem_alu_result <= 32'b0;
            ex_mem_write_value <= 32'b0;
            ex_mem_rd <= 5'b0;
            ex_mem_reg_write <= 1'b0;
            ex_mem_mem_read <= 1'b0;
            ex_mem_mem_write <= 1'b0;
            ex_mem_result_src <= 1'b0;
            ex_mem_mem_size <= 2'b0;
            ex_mem_sign_extend <= 1'b0;
        end else begin
            ex_mem_alu_result <= alu_result;
            ex_mem_write_value <= id_ex_write_value;
            ex_mem_rd <= id_ex_rd;
            ex_mem_reg_write <= id_ex_reg_write;
            ex_mem_mem_read <= id_ex_mem_read;
            ex_mem_mem_write <= id_ex_mem_write;
            ex_mem_result_src <= id_ex_result_src;
            ex_mem_mem_size <= id_ex_mem_size;
            ex_mem_sign_extend <= id_ex_sign_extend;
        end
    end

    // ============ ETAPA 4: MEMORY ============
    data_memory_pipe dmem (
        .clk(clk),
        .rst(rst),
        .address(ex_mem_alu_result),
        .write_data(ex_mem_write_value),
        .mem_read(ex_mem_mem_read),
        .mem_write(ex_mem_mem_write),
        .mem_size(ex_mem_mem_size),
        .sign_extend(ex_mem_sign_extend),
        .read_data(mem_read_data)
    );

    // Pipeline register MEM/WB
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            mem_wb_alu_result <= 32'b0;
            mem_wb_mem_data <= 32'b0;
            mem_wb_rd <= 5'b0;
            mem_wb_reg_write <= 1'b0;
            mem_wb_result_src <= 1'b0;
        end else begin
            mem_wb_alu_result <= ex_mem_alu_result;
            mem_wb_mem_data <= mem_read_data;
            mem_wb_rd <= ex_mem_rd;
            mem_wb_reg_write <= ex_mem_reg_write;
            mem_wb_result_src <= ex_mem_result_src;
        end
    end

    // ============ ETAPA 5: WRITE-BACK ============
    assign write_back_data = mem_wb_result_src ? mem_wb_mem_data : mem_wb_alu_result;

    // ============ PC Control ============
    always_comb begin
        if (id_ex_pc_src && branch_taken)
            pc_next = id_ex_pc + id_ex_immediate;
        else
            pc_next = pc + 4;
    end

endmodule
