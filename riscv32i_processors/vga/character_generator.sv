// Módulo de generación de caracteres (fuente 8x8)
module character_generator (
    input  logic [7:0]  char_code,     // Código ASCII (0-127)
    input  logic [2:0]  row,           // Fila dentro del carácter (0-7)
    input  logic [2:0]  col,           // Columna dentro del carácter (0-7)
    output logic        pixel          // Pixel del carácter
);

    // ROM de fuente 8x8 (caracteres básicos ASCII)
    // Cada carácter ocupa 8 bytes (8 filas de 8 bits)
    logic [7:0] font_rom [0:1023];

    initial begin
        // Fuente bitmap 8x8 para caracteres ASCII 0-127
        // Espacio (32)
        font_rom[32*8 + 0] = 8'b00000000;
        font_rom[32*8 + 1] = 8'b00000000;
        font_rom[32*8 + 2] = 8'b00000000;
        font_rom[32*8 + 3] = 8'b00000000;
        font_rom[32*8 + 4] = 8'b00000000;
        font_rom[32*8 + 5] = 8'b00000000;
        font_rom[32*8 + 6] = 8'b00000000;
        font_rom[32*8 + 7] = 8'b00000000;

        // '0' (48)
        font_rom[48*8 + 0] = 8'b00111100;
        font_rom[48*8 + 1] = 8'b01100110;
        font_rom[48*8 + 2] = 8'b01100110;
        font_rom[48*8 + 3] = 8'b01100110;
        font_rom[48*8 + 4] = 8'b01100110;
        font_rom[48*8 + 5] = 8'b01100110;
        font_rom[48*8 + 6] = 8'b00111100;
        font_rom[48*8 + 7] = 8'b00000000;

        // '1' (49)
        font_rom[49*8 + 0] = 8'b00011000;
        font_rom[49*8 + 1] = 8'b00111000;
        font_rom[49*8 + 2] = 8'b00011000;
        font_rom[49*8 + 3] = 8'b00011000;
        font_rom[49*8 + 4] = 8'b00011000;
        font_rom[49*8 + 5] = 8'b00011000;
        font_rom[49*8 + 6] = 8'b00111100;
        font_rom[49*8 + 7] = 8'b00000000;

        // 'A' (65)
        font_rom[65*8 + 0] = 8'b00111100;
        font_rom[65*8 + 1] = 8'b01100110;
        font_rom[65*8 + 2] = 8'b01100110;
        font_rom[65*8 + 3] = 8'b01111110;
        font_rom[65*8 + 4] = 8'b01100110;
        font_rom[65*8 + 5] = 8'b01100110;
        font_rom[65*8 + 6] = 8'b01100110;
        font_rom[65*8 + 7] = 8'b00000000;

        // 'B' (66)
        font_rom[66*8 + 0] = 8'b01111100;
        font_rom[66*8 + 1] = 8'b01100110;
        font_rom[66*8 + 2] = 8'b01111100;
        font_rom[66*8 + 3] = 8'b01100110;
        font_rom[66*8 + 4] = 8'b01100110;
        font_rom[66*8 + 5] = 8'b01100110;
        font_rom[66*8 + 6] = 8'b01111100;
        font_rom[66*8 + 7] = 8'b00000000;

        // 'P' (80)
        font_rom[80*8 + 0] = 8'b01111100;
        font_rom[80*8 + 1] = 8'b01100110;
        font_rom[80*8 + 2] = 8'b01100110;
        font_rom[80*8 + 3] = 8'b01111100;
        font_rom[80*8 + 4] = 8'b01100000;
        font_rom[80*8 + 5] = 8'b01100000;
        font_rom[80*8 + 6] = 8'b01110000;
        font_rom[80*8 + 7] = 8'b00000000;

        // Rellenar resto con espacios
        for (int i = 0; i < 1024; i++) begin
            if (i < 256 || (i >= 256 && i < 512)) begin
                // Caracteres no inicializados son espacios
                font_rom[i] = 8'b00000000;
            end
        end
    end

    // Lógica de lectura del carácter
    assign pixel = font_rom[char_code * 8 + row][7 - col];

endmodule
