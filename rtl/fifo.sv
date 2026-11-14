`timescale 1ns/1ps

module fifo #(
    parameter int DATA_WIDTH = 8,
    parameter int DEPTH = 16
)(
    input  logic clk,
    input  logic rst_n,

    input  logic wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,

    input  logic rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,

    output logic full,
    output logic empty,
    output logic [$clog2(DEPTH):0] count
);

    // Local parameters
    // Number of bits required for a memory address
    localparam int ADDR_WIDTH = $clog2(DEPTH);
    localparam int COUNT_WIDTH = $clog2(DEPTH) + 1;


    // FIFO storage: DEPTH entries, each DATA_WIDTH bits
    logic [DATA_WIDTH-1:0] memory [0:DEPTH-1];

    // Write and read pointers
    logic [ADDR_WIDTH-1:0] wr_ptr;
    logic [ADDR_WIDTH-1:0] rd_ptr;



    // FIFO is full when all entries are occupied
    assign full = (count == COUNT_WIDTH'(DEPTH));

    // FIFO is empty when no entries are occupied
    assign empty = (count == 0);

    // Write pointer and memory update
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr <= '0;
        end
        else if (wr_en && !full) begin
            memory[wr_ptr] <= wr_data;
            wr_ptr <= wr_ptr + 1'b1;
        end
    end


    // Read pointer and output data
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            rd_ptr  <= '0;
            rd_data <= '0;
        end
        else if (rd_en && !empty) begin
            rd_data <= memory[rd_ptr];
            rd_ptr  <= rd_ptr + 1'b1;
        end
    end



    // Track the number of occupied FIFO entries
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            count <= '0;
        end
        else begin
            case ({(wr_en && !full), (rd_en && !empty)})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end



endmodule
