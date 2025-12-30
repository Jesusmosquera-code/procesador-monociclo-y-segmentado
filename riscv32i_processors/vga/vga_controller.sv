// Controlador VGA completo
// Gestiona la salida de video en 640x480 @ 60Hz
// Soporta modo texto con caracteres 8x8

module vga_controller (
    input  logic        clk_vga,       // Reloj VGA 25.175 MHz
    input  logic        clk_sys,       // Reloj del sistema
    input  logic        rst,
    
    // Puertos VGA
    output logic        hsync,
    output logic        vsync,
    output logic [3:0]  red,
    output logic [3:0]  green,
    output logic [3:0]  blue,
    
    // Puerto de escritura de video (desde procesador/sistema)
    input  logic        video_write_en,
    input  logic [11:0] video_write_addr,
    input  logic [7:0]  video_write_char,
    input  logic [3:0]  video_write_color
);

    logic [9:0]  hcount;
    logic [9:0]  vcount;
    logic        pixel_valid;
    
    // Divisiones para obtener índices de carácter
    logic [6:0]  char_x;              // 0-79 (80 caracteres por línea)
    logic [5:0]  char_y;              // 0-59 (60 líneas)
    logic [2:0]  pixel_x;             // 0-7 (posición dentro del carácter)
    logic [2:0]  pixel_y;             // 0-7 (posición dentro del carácter)
    
    logic [11:0] char_addr;           // Dirección en video memory
    logic [7:0]  char_code;
    logic [3:0]  char_color;
    logic        char_pixel;
    
    logic [3:0]  rgb_out;

    // Generador de sincronización VGA
    vga_sync_generator sync_gen (
        .clk(clk_vga),
        .rst(rst),
        .hcount(hcount),
        .vcount(vcount),
        .hsync(hsync),
        .vsync(vsync),
        .pixel_valid(pixel_valid)
    );

    // Cálculo de direcciones
    assign char_x = hcount[9:3];      // hcount / 8
    assign char_y = vcount[9:3];      // vcount / 8
    assign pixel_x = hcount[2:0];     // hcount % 8
    assign pixel_y = vcount[2:0];     // vcount % 8
    assign char_addr = (char_y * 80) + char_x;

    // Memoria de video
    video_memory vmem (
        .clk(clk_sys),
        .rst(rst),
        .read_addr(char_addr),
        .char_out(char_code),
        .color_out(char_color),
        .write_en(video_write_en),
        .write_addr(video_write_addr),
        .write_char(video_write_char),
        .write_color(video_write_color)
    );

    // Generador de caracteres
    character_generator chargen (
        .char_code(char_code),
        .row(pixel_y),
        .col(pixel_x),
        .pixel(char_pixel)
    );

    // Generación de salida RGB
    always_comb begin
        if (pixel_valid) begin
            if (char_pixel) begin
                // Pixel del carácter activo: usar color del carácter
                {red, green, blue} = char_color;
            end else begin
                // Pixel del fondo: negro
                {red, green, blue} = 12'b0000_0000_0000;
            end
        end else begin
            // Fuera del área visible: negro
            {red, green, blue} = 12'b0000_0000_0000;
        end
    end

endmodule
