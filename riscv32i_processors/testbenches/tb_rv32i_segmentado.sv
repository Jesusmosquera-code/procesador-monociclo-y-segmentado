// Testbench para procesador segmentado RV32I
`timescale 1ns / 1ps

module tb_rv32i_segmentado;

    logic clk;
    logic rst;

    // Instanciar el procesador
    rv32i_segmentado dut (
        .clk(clk),
        .rst(rst)
    );

    // Generar reloj
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // Período de 10ns
    end

    // Estímulos de prueba
    initial begin
        $dumpfile("segmentado_dump.vcd");
        $dumpvars(0, tb_rv32i_segmentado);

        // Reset inicial
        rst = 0;
        #10 rst = 1;

        // Ejecutar 100 ciclos para ver todos los datos en el pipeline
        repeat(100) begin
            @(posedge clk);
        end

        $finish;
    end

    // Monitor detallado del pipeline
    always @(posedge clk) begin
        if (rst) begin
            $display("=== Ciclo: %0d ===", $time/10);
            $display("FETCH: PC=0x%08h, Instr=0x%08h", 
                dut.pc, dut.instruction);
            $display("DECODE: IF/ID_PC=0x%08h, IF/ID_Instr=0x%08h", 
                dut.if_id_pc, dut.if_id_instruction);
            $display("EXECUTE: ID/EX_rd=%d, ALU_result=0x%08h, Branch_taken=%b", 
                dut.id_ex_rd, dut.alu_result, dut.branch_taken);
            $display("MEMORY: EX/MEM_alu=0x%08h, MEM_read_data=0x%08h", 
                dut.ex_mem_alu_result, dut.mem_read_data);
            $display("W-BACK: MEM/WB_rd=%d, Write_data=0x%08h", 
                dut.mem_wb_rd, dut.write_back_data);
            $display("Registros: x1=0x%08h, x2=0x%08h, x3=0x%08h", 
                dut.regfile.registers[1], dut.regfile.registers[2], dut.regfile.registers[3]);
            $display("");
        end
    end

endmodule
