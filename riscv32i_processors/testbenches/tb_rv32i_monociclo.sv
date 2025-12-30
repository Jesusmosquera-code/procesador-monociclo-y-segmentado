// Testbench para procesador monociclo RV32I
`timescale 1ns / 1ps

module tb_rv32i_monociclo;

    logic clk;
    logic rst;

    // Instanciar el procesador
    rv32i_monociclo dut (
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
        $dumpfile("monociclo_dump.vcd");
        $dumpvars(0, tb_rv32i_monociclo);

        // Reset inicial
        rst = 0;
        #10 rst = 1;

        // Ejecutar 50 ciclos
        repeat(50) begin
            @(posedge clk);
        end

        $finish;
    end

    // Monitor de registros
    always @(posedge clk) begin
        if (rst) begin
            $display("Ciclo: %0d", $time/10);
            $display("  PC: 0x%08h", dut.pc);
            $display("  Instrucción: 0x%08h", dut.instruction);
            $display("  x1 (x1): 0x%08h", dut.regfile.registers[1]);
            $display("  x2 (x2): 0x%08h", dut.regfile.registers[2]);
            $display("  x3 (x3): 0x%08h", dut.regfile.registers[3]);
            $display("  ALU result: 0x%08h", dut.alu_result);
            $display("---");
        end
    end

endmodule
