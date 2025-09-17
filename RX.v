module RX #(
    parameter BIT_N  = 8,
    parameter TICK_N = 16
)(
    input  wire clk, rst_n, tick, rx, enable, PRESETn,
    input  wire [31:0] BAUDIV,
    output reg  rx_valid, busy, done, err,
    output reg  [BIT_N-1:0] rx_data_out
);
    

    reg [1:0] current_state, next_state;
    reg [3:0] bit_count, next_bit_count;
    reg [$clog2(TICK_N)-1:0] tick_count, next_tick_count;
    reg [BIT_N-1:0] rx_reg, next_rx_reg;

    // next versions of outputs
    reg next_rx_valid, next_busy, next_done, next_err;
    reg [BIT_N-1:0] next_rx_data_out;

    localparam IDLE  = 0;
    localparam START = 1;
    localparam DATA  = 2;
    localparam STOP  = 3;

    // Sequential block
    always @(posedge clk or negedge rst_n or negedge PRESETn) begin
        if (!rst_n || !PRESETn) begin
            current_state <= IDLE;
            bit_count     <= 0;
            tick_count    <= 0;
            rx_reg        <= 0;
            rx_valid      <= 0;
            busy          <= 0;
            done          <= 0;
            err           <= 0;
            rx_data_out   <= 0;
        end else begin
            current_state <= next_state;
            bit_count     <= next_bit_count;
            tick_count    <= next_tick_count;
            rx_reg        <= next_rx_reg;
            rx_valid      <= next_rx_valid;
            busy          <= next_busy;
            done          <= next_done;
            err           <= next_err;
            rx_data_out   <= next_rx_data_out;
        end
    end

    // Combinational block
    always @(*) begin
        next_state      = current_state;
        next_bit_count  = bit_count;
        next_tick_count = tick_count;
        next_rx_reg     = rx_reg;

        next_rx_valid   = 0;   
        next_busy       = busy;
        next_done       = 0;   
        next_err        = 0;
        next_rx_data_out= rx_data_out;

        case (current_state)
            IDLE: begin
                next_bit_count  = 0;
                next_tick_count = 0;
                next_rx_reg     = 0;
                next_busy       = 0;
                if (~rx && enable) begin
                    next_state = START;
                end
            end

            START: begin
                if (!enable) next_state = IDLE;
                else if (tick) begin
                    if (tick_count == (TICK_N/2 - 1)) begin 
                        next_tick_count = 0;
                        next_state = DATA;
                    end else
                        next_tick_count = tick_count + 1;
                end
            end

            DATA: begin
                next_busy = 1;
                if (!enable) next_state = IDLE;
                else if (tick) begin
                    if (tick_count == TICK_N-1) begin
                        next_tick_count = 0;
                        next_rx_reg = {rx, rx_reg[BIT_N-1:1]};
                        if (bit_count == BIT_N-1) begin
                            next_state = STOP;
                            next_bit_count = 0;
                        end else
                            next_bit_count = bit_count + 1;
                    end else
                        next_tick_count = tick_count + 1;
                end
            end

            STOP: begin
                if (!enable) next_state = IDLE;
                else if (tick) begin
                    if (tick_count == TICK_N-1) begin
                        if (rx) begin
                            next_rx_valid   = 1;
                            next_rx_data_out= rx_reg;
                            next_done       = 1;
                            next_busy       = 0;
                            next_err        = 0;
                            next_state      = IDLE;
                        end else begin
                            next_err   = 1; 
                            next_state = IDLE;
                        end
                        next_tick_count = 0;
                    end else
                        next_tick_count = tick_count + 1;
                end
            end

            default: next_state = IDLE;
        endcase
    end

endmodule
