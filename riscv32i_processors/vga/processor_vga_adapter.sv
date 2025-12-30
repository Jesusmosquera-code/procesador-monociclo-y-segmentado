// Adaptador para conectar el procesador con VGA
// Muestra el estado del procesador en pantalla

module processor_vga_adapter (
    input  logic        clk_vga,
    input  logic        clk_sys,
    input  logic        rst,
    
    // Datos del procesador (monociclo o segmentado)
    input  logic [31:0] processor_pc,
    input  logic [31:0] processor_instruction,
    input  logic [31:0] processor_alu_result,
    input  logic [31:0] processor_regs [31:0],
    
    // Salida VGA
    output logic        hsync,
    output logic        vsync,
    output logic [3:0]  red,
    output logic [3:0]  green,
    output logic [3:0]  blue
);

    logic        video_write_en;
    logic [11:0] video_write_addr;
    logic [7:0]  video_write_char;
    logic [3:0]  video_write_color;
    
    logic [3:0]  nibble;
    logic [7:0]  hex_char;
    logic [11:0] write_pos;
    logic [4:0]  state;
    logic [4:0]  reg_idx;
    logic [2:0]  nibble_idx;

    vga_controller vga (
        .clk_vga(clk_vga),
        .clk_sys(clk_sys),
        .rst(rst),
        .hsync(hsync),
        .vsync(vsync),
        .red(red),
        .green(green),
        .blue(blue),
        .video_write_en(video_write_en),
        .video_write_addr(video_write_addr),
        .video_write_char(video_write_char),
        .video_write_color(video_write_color)
    );

    // Convertir valor hexadecimal a carácter ASCII
    function automatic logic [7:0] hex_to_ascii(logic [3:0] hex_val);
        if (hex_val < 10)
            return (8'h30 + hex_val);  // '0'-'9'
        else
            return (8'h41 + hex_val - 4'd10);  // 'A'-'F'
    endfunction

    // Lógica de escritura en video memory
    always_ff @(posedge clk_sys or negedge rst) begin
        if (!rst) begin
            state <= 5'b0;
            video_write_en <= 1'b0;
        end else begin
            case (state)
                // Línea 0: "PC: "
                5'd0: begin
                    write_pos = 12'd0;
                    video_write_char = 8'h50;  // 'P'
                    video_write_color = 4'b0111;  // Blanco
                    video_write_addr = write_pos;
                    video_write_en = 1'b1;
                    state = 5'd1;
                end
                
                5'd1: begin
                    write_pos = 12'd1;
                    video_write_char = 8'h43;  // 'C'
                    video_write_addr = write_pos;
                    state = 5'd2;
                end
                
                5'd2: begin
                    write_pos = 12'd2;
                    video_write_char = 8'h3A;  // ':'
                    video_write_addr = write_pos;
                    state = 5'd3;
                end
                
                5'd3: begin
                    write_pos = 12'd3;
                    video_write_char = 8'h20;  // ' '
                    video_write_addr = write_pos;
                    state = 5'd4;
                end
                
                // Mostrar PC en hexadecimal (8 dígitos)
                5'd4, 5'd5, 5'd6, 5'd7, 5'd8, 5'd9, 5'd10, 5'd11: begin
                    nibble_idx = 5'd11 - state;
                    nibble = processor_pc[(nibble_idx * 4) +: 4];
                    write_pos = 12'd4 + (5'd11 - nibble_idx);
                    video_write_char = hex_to_ascii(nibble);
                    video_write_addr = write_pos;
                    state = state + 1'b1;
                end
                
                // Línea 1: "INSTR: "
                5'd12: begin
                    write_pos = 12'd80;  // Siguiente línea
                    video_write_char = 8'h49;  // 'I'
                    video_write_addr = write_pos;
                    state = 5'd13;
                end
                
                5'd13: begin
                    write_pos = 12'd81;
                    video_write_char = 8'h4E;  // 'N'
                    video_write_addr = write_pos;
                    state = 5'd14;
                end
                
                5'd14: begin
                    write_pos = 12'd82;
                    video_write_char = 8'h53;  // 'S'
                    video_write_addr = write_pos;
                    state = 5'd15;
                end
                
                5'd15: begin
                    write_pos = 12'd83;
                    video_write_char = 8'h54;  // 'T'
                    video_write_addr = write_pos;
                    state = 5'd16;
                end
                
                5'd16: begin
                    write_pos = 12'd84;
                    video_write_char = 8'h52;  // 'R'
                    video_write_addr = write_pos;
                    state = 5'd17;
                end
                
                5'd17: begin
                    write_pos = 12'd85;
                    video_write_char = 8'h3A;  // ':'
                    video_write_addr = write_pos;
                    state = 5'd18;
                end
                
                5'd18: begin
                    write_pos = 12'd86;
                    video_write_char = 8'h20;  // ' '
                    video_write_addr = write_pos;
                    video_write_en = 1'b0;
                    state = 5'd0;  // Reiniciar
                end
                
                default: begin
                    video_write_en = 1'b0;
                    state = 5'd0;
                end
            endcase
        end
    end

endmodule
