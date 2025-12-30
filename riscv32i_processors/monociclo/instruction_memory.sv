// Instruction Memory para RV32I
module instruction_memory (
    input  logic [31:0] address,
    output logic [31:0] instruction
);

    logic [31:0] memory [255:0];  // 1KB de instrucciones

    // Inicializar con programa de prueba
    initial begin
        // Programa ejemplo: suma dos números
        memory[0] = 32'h00500093;     // addi x1, x0, 5    (x1 = 5)
        memory[4] = 32'h00300113;     // addi x2, x0, 3    (x2 = 3)
        memory[8] = 32'h00208193;     // add x3, x1, x2    (x3 = 8)
        memory[12] = 32'h00018263;    // beq x3, x0, 20    (si x3==0 salta a PC+20)
        memory[16] = 32'h00001073;    // csrw mhartid, x0  (instrucción de pausa)
        
        // Rellenar el resto con nops (addi x0, x0, 0)
        for (int i = 20; i < 256; i = i + 4)
            memory[i/4] = 32'h00000013;  // nop
    end

    // Lectura asincrónica
    assign instruction = memory[address[9:2]];

endmodule
