
`timescale 1ns/1ps

module fifo_random_tb;

    localparam int DATA_WIDTH = 8;
    localparam int DEPTH = 16;
    localparam int NUM_TESTS = 1000;

    logic clk = 0;
    logic rst_n = 0;

    logic wr_en = 0;
    logic [DATA_WIDTH-1:0] wr_data = 0;

    logic rd_en = 0;
    logic [DATA_WIDTH-1:0] rd_data;

    logic full;
    logic empty;
    logic [$clog2(DEPTH):0] count;

    // Reference model: expected FIFO contents
    logic [DATA_WIDTH-1:0] expected_queue[$];

    // Clock: 10 ns period
    always #5 clk = ~clk;

    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .wr_data(wr_data),
        .rd_en(rd_en),
        .rd_data(rd_data),
        .full(full),
        .empty(empty),
        .count(count)
    );


    initial begin
        logic expected_write;
        logic expected_read;
        logic [DATA_WIDTH-1:0] expected_data;

        // Reset FIFO
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;

        repeat (2) @(negedge clk);
        rst_n = 1;

        // Verify initial state
        if (!empty || full || count != 0)
            $fatal(1, "Reset FAILED");

        // Run randomized operations
        for (int i = 0; i < NUM_TESTS; i++) begin

            // Generate random inputs on falling edge
            @(negedge clk);
            wr_en = 1'($urandom_range(0, 1));
            rd_en = 1'($urandom_range(0, 1));
            wr_data = DATA_WIDTH'($urandom);

            // Determine accepted operations using
            // the reference queue's current occupancy
            expected_write = wr_en && (expected_queue.size() < DEPTH);
            expected_read  = rd_en && (expected_queue.size() > 0);

            // Update the reference model
            if (expected_read)
                expected_data = expected_queue.pop_front();

            if (expected_write)
                expected_queue.push_back(wr_data);

            // Wait until the DUT processes the requests
            @(negedge clk);

            // Check the data returned by an accepted read
            if (expected_read && rd_data !== expected_data)
                $fatal(1,
                    "Read mismatch at cycle %0d: expected=%h actual=%h",
                    i, expected_data, rd_data);

            // Check occupancy
            if (count != expected_queue.size())
                $fatal(1,
                    "Count mismatch at cycle %0d: expected=%0d actual=%0d",
                    i, expected_queue.size(), count);

            // Check status flags
            if (empty !== (expected_queue.size() == 0))
                $fatal(1, "Empty flag mismatch at cycle %0d", i);

            if (full !== (expected_queue.size() == DEPTH))
                $fatal(1, "Full flag mismatch at cycle %0d", i);

            // Disable requests before the next rising edge
            wr_en = 0;
            rd_en = 0;
        end

        $display("Randomized FIFO verification PASSED (%0d cycles)", NUM_TESTS);
        $finish;
    end


endmodule
