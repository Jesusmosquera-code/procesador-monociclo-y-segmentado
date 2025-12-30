// Memoria de video para almacenar caracteres y colores
// 80x60 caracteres en pantalla
module video_memory (
    input  logic        clk,
    input  logic        rst,
    // Puerto de lectura (para display)
    input  logic [11:0] read_addr,     // Dirección de lectura (0-4799)
    output logic [7:0]  char_out,      // Carácter
    output logic [3:0]  color_out,     // Color (4 bits RGB)
    // Puerto de escritura (desde procesador)
    input  logic        write_en,
    input  logic [11:0] write_addr,
    input  logic [7:0]  write_char,
    input  logic [3:0]  write_color
);

    logic [11:0] char_memory  [0:4799];  // 80x60 caracteres
    logic [3:0]  color_memory [0:4799];  // Colores

    initial begin
        // Inicializar con mensaje de bienvenida
        for (int i = 0; i < 4800; i++) begin
            char_memory[i] = 8'h20;    // Espacio
            color_memory[i] = 4'b0111; // Blanco
        end
        
        // Escribir "RISC-V RV32I" en la parte superior
        char_memory[0] = 8'h52;        // 'R'
        char_memory[1] = 8'h49;        // 'I'
        char_memory[2] = 8'h53;        // 'S'
        char_memory[3] = 8'h43;        // 'C'
        char_memory[4] = 8'h2D;        // '-'
        char_memory[5] = 8'h56;        // 'V'
        char_memory[6] = 8'h20;        // ' '
        char_memory[7] = 8'h52;        // 'R'
        char_memory[8] = 8'h56;        // 'V'
        char_memory[9] = 8'h33;        // '3'
        char_memory[10] = 8'h32;       // '2'
        char_memory[11] = 8'h49;       // 'I'
    end

    // Lectura asincrónica
    assign char_out = char_memory[read_addr];
    assign color_out = color_memory[read_addr];

    // Escritura sincrónica
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            for (int i = 0; i < 4800; i++) begin
                char_memory[i] <= 8'h20;
                color_memory[i] <= 4'b0111;
            end
        end else if (write_en) begin
            char_memory[write_addr] <= write_char;
            color_memory[write_addr] <= write_color;
        end
    end

endmodule
