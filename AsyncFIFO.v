module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_SIZE  = 4
)(
    input  wire                     wr_clk,
    input  wire                     rd_clk,
    input  wire                     rst_n,
    input  wire                     wr_en,
    input  wire                     rd_en,
    input  wire [DATA_WIDTH-1:0]    wr_data,
    output reg  [DATA_WIDTH-1:0]    rd_data,
    output wire                     full,
    output wire                     empty
);

    // FIFO Memory
    reg [DATA_WIDTH-1:0] mem [0:(1<<ADDR_SIZE)-1];

    // Binary and Gray pointers
    reg [ADDR_SIZE:0] wr_ptr_bin, rd_ptr_bin;
    reg [ADDR_SIZE:0] wr_ptr_gray, rd_ptr_gray;

    // Synchronized Gray pointers
    reg [ADDR_SIZE:0] wr_ptr_gray_sync1, wr_ptr_gray_sync2;
    reg [ADDR_SIZE:0] rd_ptr_gray_sync1, rd_ptr_gray_sync2;

    // Binary to Gray conversion
    function [ADDR_SIZE:0] bin2gray;
        input [ADDR_SIZE:0] bin;
        begin
            bin2gray = (bin >> 1) ^ bin;
        end
    endfunction

    // Next write pointers
    wire [ADDR_SIZE:0] wr_ptr_bin_next;
    wire [ADDR_SIZE:0] wr_ptr_gray_next;

    assign wr_ptr_bin_next  = wr_ptr_bin + (wr_en && !full);
    assign wr_ptr_gray_next = bin2gray(wr_ptr_bin_next);

    // Next read pointers
    wire [ADDR_SIZE:0] rd_ptr_bin_next;
    wire [ADDR_SIZE:0] rd_ptr_gray_next;

    assign rd_ptr_bin_next  = rd_ptr_bin + (rd_en && !empty);
    assign rd_ptr_gray_next = bin2gray(rd_ptr_bin_next);

    // Write logic
    always @(posedge wr_clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            wr_ptr_bin  <= 0;
            wr_ptr_gray <= 0;
        end
        else
        begin
            wr_ptr_bin  <= wr_ptr_bin_next;
            wr_ptr_gray <= wr_ptr_gray_next;

            if (wr_en && !full)
                mem[wr_ptr_bin[ADDR_SIZE-1:0]] <= wr_data;
        end
    end

    // Read logic
    always @(posedge rd_clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            rd_ptr_bin  <= 0;
            rd_ptr_gray <= 0;
            rd_data     <= 0;
        end
        else
        begin
            rd_ptr_bin  <= rd_ptr_bin_next;
            rd_ptr_gray <= rd_ptr_gray_next;

            if (rd_en && !empty)
                rd_data <= mem[rd_ptr_bin[ADDR_SIZE-1:0]];
        end
    end

    // Synchronize read pointer into write clock domain
    always @(posedge wr_clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            rd_ptr_gray_sync1 <= 0;
            rd_ptr_gray_sync2 <= 0;
        end
        else
        begin
            rd_ptr_gray_sync1 <= rd_ptr_gray;
            rd_ptr_gray_sync2 <= rd_ptr_gray_sync1;
        end
    end

    // Synchronize write pointer into read clock domain
    always @(posedge rd_clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            wr_ptr_gray_sync1 <= 0;
            wr_ptr_gray_sync2 <= 0;
        end
        else
        begin
            wr_ptr_gray_sync1 <= wr_ptr_gray;
            wr_ptr_gray_sync2 <= wr_ptr_gray_sync1;
        end
    end

    // Full condition
    assign full =
        (wr_ptr_gray_next ==
        {~rd_ptr_gray_sync2[ADDR_SIZE:ADDR_SIZE-1],
          rd_ptr_gray_sync2[ADDR_SIZE-2:0]});

    // Empty condition
    assign empty =
        (rd_ptr_gray_next == wr_ptr_gray_sync2);

endmodule