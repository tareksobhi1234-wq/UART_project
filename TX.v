module TX #(
    parameter BIT_N = 8,
    parameter TICK_N = 16
)(
    input  wire clk, rst_n, tick, tx_en, PRESETn,
    input  wire [BIT_N-1:0] tx_data_in,
    input  wire [31:0] BAUDIV,
    output reg  tx, done, busy
);

    reg [1:0] current_state, next_state;
    reg [3:0] bit_count, next_bit_count;
    reg [$clog2(TICK_N)-1:0] tick_count, next_tick_count;
    reg next_tx, next_done, next_busy;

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
            tx            <= 1;
            busy          <= 0;
            done          <= 0;
        end else begin
            current_state <= next_state;
            bit_count     <= next_bit_count;
            tick_count    <= next_tick_count;
            tx            <= next_tx;
            busy          <= next_busy;
            done          <= next_done;
        end
    end

    // Combinational block
    always @(*) begin
        // default assignments
        next_state     = current_state;
        next_bit_count = bit_count;
        next_tick_count= tick_count;
        next_tx        = tx;
        next_busy      = busy;
        next_done      = 0;  // usually pulsed

        case (current_state)
            IDLE: begin
                next_bit_count = 0;
                next_tick_count= 0;
                next_tx        = 1;
                next_busy      = 0;
                if (tx_en) next_state = START;
            end

            START: begin
                next_tx = 0;
                if (!tx_en) next_state = IDLE;
                else if (tick) begin
                    if (tick_count == TICK_N-1) begin
                        next_tick_count = 0;
                        next_state = DATA;
                    end else
                        next_tick_count = tick_count + 1;
                end
            end

            DATA: begin
                next_tx = tx_data_in[bit_count];
                next_busy = 1;
                if (!tx_en) next_state = IDLE;
                else if (tick) begin
                    if (tick_count == TICK_N-1) begin
                        next_tick_count = 0;
                        if (bit_count == BIT_N-1) begin
                            next_state = STOP;
                            next_done  = 1;
                        end else
                            next_bit_count = bit_count + 1;
                    end else
                        next_tick_count = tick_count + 1;
                end
            end

            STOP: begin
                next_tx = 1;
                if (!tx_en) next_state = IDLE;
                else if (tick) begin
                    if (tick_count == TICK_N-1) begin
                        next_state = IDLE;
                        next_busy  = 0;
                    end else
                        next_tick_count = tick_count + 1;
                end
            end

            default: next_state = IDLE;
        endcase
    end

endmodule
