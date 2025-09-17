module TOP#(parameter BIT_N=8 ,parameter TICK_N=16 ,parameter ADDR_WIDTH = 4)

    (
    input                  PCLK,
    input                  PRESETn,
    input                  PSEL,
    input                  PENABLE,
    input                  PWRITE,
    input  [ADDR_WIDTH-1:0]PADDR,
    input  [31:0]          PWDATA,
    output [31:0]          PRDATA,
    output reg             PREADY
    );

    wire rx_error;
	wire  tx_en;
	wire  rx_en;
	wire  [BIT_N-1:0] tx_data_in;
	wire  rx_valid;
	wire  tx_busy;
	wire  rx_busy;
	wire  tx_done;
	wire  rx_done; 
	wire  [BIT_N-1:0] rx_data_out;
	wire  wr_en, re_en;
	wire  rstn_tx, rstn_rx;
	wire  [31:0] BAUDIV;

	assign wr_en = PSEL && PENABLE && PWRITE;
	assign re_en = PSEL && PENABLE && !PWRITE;

	always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PREADY <= 1'b0;
        end else begin
            if (wr_en || re_en)
                PREADY <= 1'b1;
            else
                PREADY <= 1'b0;
        end
    end



	uart_regs #(.BIT_N(BIT_N))
	    ss(.clk(PCLK), .rstn(PRESETn), .write_enable(wr_en), .read_enable(re_en), .addr(PADDR),
		.wdata(PWDATA), .rdata(PRDATA), .rx_busy(rx_busy), .tx_busy(tx_busy), .rx_done(rx_done),
		.tx_done(tx_done), .rx_error(rx_error), .tx_en(tx_en), .rx_en(rx_en), .tx_rst(rstn_tx), .rx_rst(rstn_rx)
		, .tx_data_in(tx_data_in), .rx_data(rx_data_out), .BAUDIV(BAUDIV));

	wire tick, tx;
	baud_generator d0(PCLK , PRESETn, BAUDIV, tick);

	TX #(.BIT_N(BIT_N), .TICK_N(TICK_N)) 
	d1(.clk(PCLK), .rst_n(rstn_tx), .tx_en(tx_en), .BAUDIV(BAUDIV), .tx_data_in(tx_data_in), .PRESETn(PRESETn),
	 .tick(tick), .tx(tx), .busy(tx_busy), .done(tx_done));

	RX #(.BIT_N(BIT_N), .TICK_N(TICK_N)) 
	d2 (.clk(PCLK), .rst_n(rstn_rx), .rx(tx), .enable(rx_en), .BAUDIV(BAUDIV), .tick(tick), .busy(rx_busy), .PRESETn(PRESETn),
	 .rx_valid(rx_valid), .rx_data_out(rx_data_out), .done(rx_done), .err(rx_error));


endmodule