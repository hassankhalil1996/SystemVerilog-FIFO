
`timescale 1ns/1ps

module fifo_tb;

    localparam int DATA_WIDTH = 8;
    localparam int DEPTH = 16;

    logic clk = 0;
    logic rst_n = 0;

    logic wr_en = 0;
    logic [DATA_WIDTH-1:0] wr_data = 0;

    logic rd_en = 0;
    logic [DATA_WIDTH-1:0] rd_data;

    logic full;
    logic empty;
    logic [$clog2(DEPTH):0] count;

    // Generate a clock with a 10 ns period
    always #5 clk = ~clk;

    // Instantiate the FIFO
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
        // Reset the FIFO
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;

        repeat (2) @(negedge clk);
        rst_n = 1;

        // Check reset state
        if (!empty || full || count != 0)
            $fatal(1, "Reset test FAILED");

        $display("Reset test PASSED");

        // Write 0xA1
        @(negedge clk);
        wr_en = 1;
        wr_data = 8'hA1;

        @(negedge clk);
        wr_en = 0;

        if (count != 1)
            $fatal(1, "Write test FAILED");

        $display("Write test PASSED");

        // Read 0xA1
        rd_en = 1;

        @(negedge clk);
        rd_en = 0;

        if (rd_data !== 8'hA1)
            $fatal(1, "Read test FAILED");

        if (!empty || count != 0)
            $fatal(1, "Empty test FAILED");

        $display("Read test PASSED");
        $display("All basic FIFO tests PASSED");
        

        // Test: Fill the FIFO completely
        for (int i = 0; i < DEPTH; i++) begin
            @(negedge clk);
            wr_en = 1;
            wr_data = 8'(i + 1);
        end

        @(negedge clk);
        wr_en = 0;

        if (!full || empty || count != DEPTH)
            $fatal(1, "Full test FAILED");

        $display("Full test PASSED");

        // Test: Attempt to write when FIFO is full
        wr_en = 1;
        wr_data = 8'hFF;

        @(negedge clk);
        wr_en = 0;

        if (!full || count != DEPTH)
            $fatal(1, "Overflow test FAILED");

        $display("Overflow test PASSED");

        // Drain FIFO and verify all original values
        for (int i = 0; i < DEPTH; i++) begin
            rd_en = 1;

            @(negedge clk);
            rd_en = 0;

            if (rd_data !== 8'(i + 1))
                $fatal(1, "Data mismatch at index %0d", i);

            if (i < DEPTH - 1)
                @(negedge clk);
        end

        if (!empty || count != 0)
            $fatal(1, "FIFO not empty after draining");

        $display("Overflow data integrity test PASSED");


        // Test: Underflow protection
        // FIFO should already be empty

        if (!empty || count != 0)
            $fatal(1, "FIFO must be empty before underflow test");

        // Save the previous output value
        begin
            logic [DATA_WIDTH-1:0] previous_data;
            previous_data = rd_data;

            // Attempt to read from an empty FIFO
            @(negedge clk);
            rd_en = 1;

            @(negedge clk);
            rd_en = 0;

            // Verify FIFO state is unchanged
            if (!empty || full || count != 0)
                $fatal(1, "Underflow state test FAILED");

            if (rd_data !== previous_data)
                $fatal(1, "Underflow changed read data");

            $display("Underflow test PASSED");
        end

        

        // Test: Simultaneous read and write

        // First, insert one value
        @(negedge clk);
        wr_en = 1;
        wr_data = 8'hAA;

        @(negedge clk);
        wr_en = 0;

        if (count != 1)
            $fatal(1, "Setup for simultaneous test FAILED");

        // Read AA and write BB on the same clock edge
        wr_en = 1;
        rd_en = 1;
        wr_data = 8'hBB;

        @(negedge clk);
        wr_en = 0;
        rd_en = 0;

        // Count should remain 1
        if (count != 1)
            $fatal(1, "Simultaneous count test FAILED");

        if (rd_data !== 8'hAA)
            $fatal(1, "Simultaneous read data FAILED");

        $display("Simultaneous read/write test PASSED");

        // Verify that BB is now stored in the FIFO
        rd_en = 1;

        @(negedge clk);
        rd_en = 0;

        if (rd_data !== 8'hBB)
            $fatal(1, "Simultaneous write data FAILED");

        if (!empty || count != 0)
            $fatal(1, "FIFO should be empty");

        $display("Simultaneous data integrity test PASSED");


        // Test: Pointer wraparound
        // FIFO should be empty before starting

        if (!empty)
            $fatal(1, "FIFO must be empty before wraparound test");

        // Perform more than DEPTH write/read cycles
        for (int i = 0; i < DEPTH * 3; i++) begin

            // Write one value
            @(negedge clk);
            wr_en = 1;
            wr_data = 8'(i);

            @(negedge clk);
            wr_en = 0;

            // Read the value
            rd_en = 1;

            @(negedge clk);
            rd_en = 0;

            if (rd_data !== 8'(i))
                $fatal(1,
                    "Wraparound FAILED at iteration %0d", i);

            if (!empty || count != 0)
                $fatal(1,
                    "Wraparound count FAILED at iteration %0d", i);
        end

        $display("Pointer wraparound test PASSED");



        $finish;
    end

    


endmodule
