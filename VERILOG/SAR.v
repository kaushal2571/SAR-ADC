
module sar_controller #(
    parameter SETTLE_CYCLES = 2
)(
    input wire clk,
    input wire rst,
    input wire start,
    input wire comp_out,

    output reg [9:0] dac_code,
    output reg done
);

    reg [3:0] bit_count;
    reg [9:0] accepted_code;
    reg [9:0] trial_code;
    reg [15:0] wait_count;

    reg [1:0] state;

    localparam IDLE     = 2'd0;
    localparam SET_BIT  = 2'd1;
    localparam WAIT_COMP = 2'd2;
    localparam DECIDE   = 2'd3;

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            dac_code     <= 10'b0;
            accepted_code <= 10'b0;
            trial_code   <= 10'b0;
            bit_count    <= 4'd9;
            wait_count   <= 0;
            done         <= 1'b0;
            state        <= IDLE;
        end

        else begin

            case (state)

                IDLE: begin
                    done <= 1'b0;

                    if (start) begin
                        accepted_code <= 10'b0;
                        dac_code <= 10'b0;
                        bit_count <= 4'd9;
                        state <= SET_BIT;
                    end
                end

                SET_BIT: begin
                    trial_code <= accepted_code |
                                  (10'b1 << bit_count);

                    dac_code <= accepted_code |
                                (10'b1 << bit_count);

                    wait_count <= 0;
                    state <= WAIT_COMP;
                end

                WAIT_COMP: begin
                    if (wait_count >= SETTLE_CYCLES - 1)
                        state <= DECIDE;
                    else
                        wait_count <= wait_count + 1'b1;
                end

                DECIDE: begin

                    if (comp_out) begin
                        accepted_code <= trial_code;
                        dac_code <= trial_code;
                    end
                    else begin
                        dac_code <= accepted_code;
                    end

                    if (bit_count == 0) begin
                        done <= 1'b1;
                        state <= IDLE;
                    end
                    else begin
                        bit_count <= bit_count - 1'b1;
                        state <= SET_BIT;
                    end

                end

            endcase
        end
    end

endmodule
