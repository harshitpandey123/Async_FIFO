`timescale 1ns/1ps

module tb_async_fifo;

    parameter DATA_WIDTH = 8;
    parameter ADDR_SIZE  = 4;

    reg                     wr_clk;
    reg                     rd_clk;
    reg                     rst_n;
    reg                     wr_en;
    reg                     rd_en;
    reg  [DATA_WIDTH-1:0]   wr_data;

    wire [DATA_WIDTH-1:0]   rd_data;
    wire                    full;
    wire                    empty;

    // Instantiate DUT
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_SIZE(ADDR_SIZE)
    ) dut (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .wr_data(wr_data),
        .rd_data(rd_data),
        .full(full),
        .empty(empty)
    );

    //=================================================
    // WRITE CLOCK : 10ns period
    //=================================================
    initial
    begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    //=================================================
    // READ CLOCK : 14ns period
    //=================================================
    initial
    begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end

    //=================================================
    // TEST SEQUENCE
    //=================================================
    initial
    begin

        // Initialize signals
        rst_n   = 0;
        wr_en   = 0;
        rd_en   = 0;
        wr_data = 0;

        // Apply reset
        #20;
        rst_n = 1;

        //=============================================
        // WRITE DATA INTO FIFO
        //=============================================

        repeat (8)
        begin
            @(posedge wr_clk);

            if (!full)
            begin
                wr_en   = 1;
                wr_data = wr_data + 1;
            end
        end

        @(posedge wr_clk);
        wr_en = 0;

        //=============================================
        // READ DATA FROM FIFO
        //=============================================

        #30;

        repeat (8)
        begin
            @(posedge rd_clk);

            if (!empty)
                rd_en = 1;
        end

        @(posedge rd_clk);
        rd_en = 0;

        //=============================================
        // FINISH SIMULATION
        //=============================================

        #50;
        $finish;

    end

    //=================================================
    // MONITOR
    //=================================================

    initial
    begin
        $monitor(
            "TIME=%0t | wr_en=%b | rd_en=%b | wr_data=%d | rd_data=%d | full=%b | empty=%b",
            $time, wr_en, rd_en, wr_data, rd_data, full, empty
        );
    end

endmodule