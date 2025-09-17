`timescale 1ns/1ps

module tb_TOP;

    parameter BIT_N = 8;
    parameter TICK_N = 16;
    parameter ADDR_WIDTH = 4;
    parameter CLK_PERIOD = 10;

    reg PCLK, PRESETn, PSEL, PENABLE, PWRITE;
    reg [ADDR_WIDTH-1:0] PADDR;
    reg [31:0] PWDATA ;
    wire [31:0] PRDATA;
    wire PREADY;

    TOP #(.BIT_N(BIT_N), .TICK_N(TICK_N), .ADDR_WIDTH(ADDR_WIDTH)) dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY)
    );

    always #(CLK_PERIOD/2) PCLK = ~PCLK;

    task apb_write(input [ADDR_WIDTH-1:0] addr, input [31:0] data);
    begin
        @(negedge PCLK);
        PSEL    = 1;
        PENABLE = 1;
        PWRITE  = 1;
        PADDR   = addr;
        PWDATA  = data;
        @(negedge PCLK);

    end
    endtask

    task apb_read(input [ADDR_WIDTH-1:0] addr, output [31:0] data);
    begin
        @(negedge PCLK);
        PSEL    = 1;
        PENABLE = 1;
        PWRITE  = 0;
        PADDR   = addr;
        @(negedge PCLK);
        data = PRDATA;
        PSEL    = 0;
        PENABLE = 0;

    end
    endtask

    task send_and_check(input [BIT_N-1:0] tx_val);
        reg [31:0] rdata;
    begin
        $display("\n=== Sending 0x%0h ===", tx_val);
        apb_write(4'h0, 32'b1111); 
        apb_write(4'h2, {24'b0, tx_val});   
        wait(dut.rx_done);

        apb_read(4'h3, rdata);

        if (rdata[BIT_N-1:0] === tx_val)
            $display(" PASS: TX=0x%0h RX=0x%0h", tx_val, rdata[BIT_N-1:0]);
        else
            $display(" FAIL: TX=0x%0h RX=0x%0h", tx_val, rdata[BIT_N-1:0]);
    end
    endtask

    initial begin
        PCLK = 0;
        PRESETn = 0;
        PSEL = 0;
        PENABLE = 0;
        PWRITE = 0;
        PADDR = 0;
        PWDATA = 0;

        #(CLK_PERIOD*5);
        PRESETn = 1;

        send_and_check(8'hA5);
        #(CLK_PERIOD*50);
        send_and_check(8'h3C);
        #(CLK_PERIOD*50);
        send_and_check(8'hFF);
        #(CLK_PERIOD*50);

        $display("\nAll tests completed.");
        $stop;
    end

endmodule
