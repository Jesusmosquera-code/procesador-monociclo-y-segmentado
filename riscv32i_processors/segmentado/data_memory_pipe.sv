// Data Memory para procesador segmentado
module data_memory_pipe (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] address,
    input  logic [31:0] write_data,
    input  logic        mem_read,
    input  logic        mem_write,
    input  logic [1:0]  mem_size,
    input  logic        sign_extend,
    output logic [31:0] read_data
);

    logic [31:0] memory [4095:0];

    always_comb begin
        case (mem_size)
            2'b00: begin
                if (sign_extend)
                    read_data = {{24{memory[address][7]}}, memory[address][7:0]};
                else
                    read_data = {24'b0, memory[address][7:0]};
            end
            2'b01: begin
                if (sign_extend)
                    read_data = {{16{memory[address][15]}}, memory[address][15:0]};
                else
                    read_data = {16'b0, memory[address][15:0]};
            end
            2'b10: begin
                read_data = memory[address];
            end
            default:
                read_data = 32'b0;
        endcase
    end

    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            for (int i = 0; i < 4096; i = i + 1)
                memory[i] <= 32'b0;
        end else if (mem_write) begin
            case (mem_size)
                2'b00: memory[address][7:0] <= write_data[7:0];
                2'b01: memory[address][15:0] <= write_data[15:0];
                2'b10: memory[address] <= write_data;
            endcase
        end
    end

endmodule
