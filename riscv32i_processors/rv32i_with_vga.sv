// Sistema completo: Procesador RV32I + VGA
// Integración del procesador segmentado con salida VGA

module rv32i_with_vga (
    input  logic        clk_100MHz,    // Reloj del sistema 100 MHz
    input  logic        rst,
    
    // Salida VGA
    output logic        hsync,
    output logic        vsync,
    output logic [3:0]  red,
    output logic [3:0]  green,
    output logic [3:0]  blue
);

    logic clk_vga;

    // Divisor de frecuencia para generar 25 MHz
    clock_divider_vga clk_div (
        .clk_in(clk_100MHz),
        .rst(rst),
        .clk_out(clk_vga)
    );

    // Procesador segmentado RV32I
    rv32i_segmentado processor (
        .clk(clk_100MHz),
        .rst(rst)
    );

    // Adaptador VGA
    processor_vga_adapter vga_adapter (
        .clk_vga(clk_vga),
        .clk_sys(clk_100MHz),
        .rst(rst),
        .processor_pc(processor.pc),
        .processor_instruction(processor.if_id_instruction),
        .processor_alu_result(processor.alu_result),
        .processor_regs(processor.regfile.registers),
        .hsync(hsync),
        .vsync(vsync),
        .red(red),
        .green(green),
        .blue(blue)
    );

endmodule
