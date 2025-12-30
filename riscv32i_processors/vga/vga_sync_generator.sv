// Generador de sincronización VGA
// Estándar VGA 640x480 @ 60Hz
// Reloj de entrada: 25.175 MHz

module vga_sync_generator (
    input  logic        clk,           // 25.175 MHz
    input  logic        rst,
    output logic [9:0]  hcount,        // Contador horizontal (0-799)
    output logic [9:0]  vcount,        // Contador vertical (0-524)
    output logic        hsync,         // Sincronización horizontal
    output logic        vsync,         // Sincronización vertical
    output logic        pixel_valid    // Pixel dentro del área visible
);

    // Parámetros VGA 640x480 @ 60Hz
    localparam H_VISIBLE = 640;
    localparam H_FRONT   = 656;
    localparam H_SYNC    = 752;
    localparam H_BACK    = 800;
    
    localparam V_VISIBLE = 480;
    localparam V_FRONT   = 490;
    localparam V_SYNC    = 492;
    localparam V_BACK    = 525;

    // Contador horizontal
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            hcount <= 10'b0;
        end else begin
            if (hcount == H_BACK - 1)
                hcount <= 10'b0;
            else
                hcount <= hcount + 1'b1;
        end
    end

    // Contador vertical
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            vcount <= 10'b0;
        end else begin
            if (hcount == H_BACK - 1) begin
                if (vcount == V_BACK - 1)
                    vcount <= 10'b0;
                else
                    vcount <= vcount + 1'b1;
            end
        end
    end

    // Sincronización horizontal (negativa)
    assign hsync = ~((hcount >= H_SYNC) && (hcount < H_BACK));
    
    // Sincronización vertical (negativa)
    assign vsync = ~((vcount >= V_SYNC) && (vcount < V_BACK));
    
    // Pixel válido (dentro del área visible)
    assign pixel_valid = (hcount < H_VISIBLE) && (vcount < V_VISIBLE);

endmodule
