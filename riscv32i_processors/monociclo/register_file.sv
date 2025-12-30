// Banco de registros para RV32I
module register_file (
    input  logic        clk,
    input  logic        rst,
    input  logic [4:0]  rs1,      // Puerto de lectura 1
    input  logic [4:0]  rs2,      // Puerto de lectura 2
    input  logic [4:0]  rd,       // Puerto de escritura
    input  logic [31:0] write_data,
    input  logic        write_en,
    output logic [31:0] read_data1,
    output logic [31:0] read_data2
);

    logic [31:0] registers [31:0];  // 32 registros de 32 bits

    // Lectura asincrónica
    assign read_data1 = (rs1 == 5'b0) ? 32'b0 : registers[rs1];
    assign read_data2 = (rs2 == 5'b0) ? 32'b0 : registers[rs2];

    // Escritura sincrónica
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            for (int i = 0; i < 32; i = i + 1)
                registers[i] <= 32'b0;
        end else if (write_en && rd != 5'b0) begin
            registers[rd] <= write_data;
        end
    end

endmodule
