// Divisor de frecuencia para generar 25.175 MHz desde reloj del sistema
// Entrada típica: 100 MHz
// Salida: ~25.175 MHz (aproximado con FPGA)

module clock_divider_vga (
    input  logic        clk_in,        // Reloj de entrada
    input  logic        rst,
    output logic        clk_out        // Reloj VGA ~25.175 MHz
);

    // Para 100 MHz -> 25.175 MHz: dividir por 4 (aproximado)
    // Reloj real sería 25 MHz, pero es cercano a 25.175 MHz
    
    logic [1:0] counter;

    always_ff @(posedge clk_in or negedge rst) begin
        if (!rst) begin
            counter <= 2'b0;
        end else begin
            counter <= counter + 1'b1;
        end
    end

    assign clk_out = counter[1];

endmodule
