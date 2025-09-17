module uart_regs #(parameter BIT_N=8)
(
    input          clk,
    input          rstn,
    input          write_enable,
    input          read_enable,
    input          [3:0]  addr,    
    input          [31:0] wdata,
    output reg     [31:0] rdata,

    // control register outputs
    output    tx_en,
    output    rx_en,
    output    tx_rst,
    output    rx_rst,

    // status register inputs
    input     rx_busy,
    input     tx_busy,
    input     rx_done,
    input     tx_done,
    input     rx_error,

    input     [BIT_N-1:0] rx_data,
    output    [BIT_N-1:0] tx_data_in,
    output reg  [31:0] BAUDIV    

);
    reg  [31:0] TX_DATA;
    reg  [31:0] RX_DATA;
    reg  [31:0] STATS_REG;
    reg  [31:0] CTRL_REG;

    // Write operation
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            CTRL_REG <= 32'b0;
            TX_DATA  <= 32'b0;
            BAUDIV     <= 32'd10; 
        end else if (write_enable) begin
            case (addr)
                4'h0: CTRL_REG <= wdata;   
                4'h2: TX_DATA  <= wdata;
                4'h4: BAUDIV   <= wdata;  
                default: ; 
            endcase
        end
    end

   
    always @(*) begin
        STATS_REG = {27'b0, rx_error, tx_done, rx_done, tx_busy, rx_busy};
        RX_DATA = {24'b0 , rx_data};
    end

    // Read operation
    always @(*) begin
        if (read_enable) begin
            case (addr)
                4'h0:    rdata = CTRL_REG;
                4'h1:    rdata = STATS_REG;
                4'h2:    rdata = TX_DATA;
                4'h3:    rdata = RX_DATA;
                4'h4:    rdata = BAUDIV  ;
                default: rdata = 32'b0;
            endcase
        end else begin
            rdata = 32'b0;
        end
    end


    assign tx_en  = CTRL_REG[0];
    assign rx_en  = CTRL_REG[1];
    assign tx_rst = CTRL_REG[2];
    assign rx_rst = CTRL_REG[3];
    assign tx_data_in = TX_DATA[BIT_N-1:0] ;

endmodule