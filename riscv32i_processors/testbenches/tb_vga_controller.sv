// Testbench para módulo VGA
`timescale 1ns / 1ps

module tb_vga_controller;

    logic        clk_vga;
    logic        clk_sys;
    logic        rst;
    logic        hsync;
    logic        vsync;
    logic [3:0]  red;
    logic [3:0]  green;
    logic [3:0]  blue;
    
    logic [31:0] processor_pc;
    logic [31:0] processor_instruction;
    logic [31:0] processor_alu_result;
    logic [31:0] processor_regs [31:0];

    // Instanciar el controlador VGA
    processor_vga_adapter vga_adapter (
        .clk_vga(clk_vga),
        .clk_sys(clk_sys),
        .rst(rst),
        .processor_pc(processor_pc),
        .processor_instruction(processor_instruction),
        .processor_alu_result(processor_alu_result),
        .processor_regs(processor_regs),
        .hsync(hsync),
        .vsync(vsync),
        .red(red),
        .green(green),
        .blue(blue)
    );

    // Generar reloj del sistema (100 MHz)
    initial begin
        clk_sys = 0;
        forever #5 clk_sys = ~clk_sys;
    end

    // Generar reloj VGA (~25 MHz)
    initial begin
        clk_vga = 0;
        forever #20 clk_vga = ~clk_vga;
    end

    // Estímulos de prueba
    initial begin
        $dumpfile("vga_dump.vcd");
        $dumpvars(0, tb_vga_controller);

        // Inicialización
        rst = 0;
        processor_pc = 32'h00000000;
        processor_instruction = 32'h00000000;
        processor_alu_result = 32'h00000000;
        
        // Inicializar registros
        for (int i = 0; i < 32; i = i + 1) begin
            processor_regs[i] = 32'h00000000;
        end
        
        #100 rst = 1;

        // Simular valores del procesador
        #500
        processor_pc = 32'h00000004;
        processor_instruction = 32'h00500093;  // addi x1, x0, 5
        processor_alu_result = 32'h00000005;
        processor_regs[1] = 32'h00000005;

        #1000
        processor_pc = 32'h00000008;
        processor_instruction = 32'h00300113;  // addi x2, x0, 3
        processor_alu_result = 32'h00000003;
        processor_regs[2] = 32'h00000003;

        #1000
        processor_pc = 32'h0000000C;
        processor_instruction = 32'h00208193;  // add x3, x1, x2
        processor_alu_result = 32'h00000008;
        processor_regs[3] = 32'h00000008;

        // Ejecutar por 5 ms (suficiente para ver varios frames VGA)
        #5000000
        $finish;
    end

    // Monitoreo de sincronización
    always @(posedge hsync) begin
        $display("HSYNC en tiempo %0t", $time);
    end

endmodule
