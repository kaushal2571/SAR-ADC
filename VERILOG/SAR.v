
module sar_controller (
    input clk,
    input rst,
    input start,
    input comp_out,

    output reg [9:0] dac_code,
    output reg done
);

    reg [3:0] bit_count;
    reg busy;

    reg [9:0] trial_code;

    always @(posedge clk or posedge rst) begin

        if (rst) begin

            dac_code <= 10'b0;
            trial_code <= 10'b0;
            bit_count <= 4'd9;
            busy <= 1'b0;
            done <= 1'b0;

        end

        else if (start && !busy) begin

            dac_code <= 10'b0;
            trial_code <= 10'b0;
            bit_count <= 4'd9;
            busy <= 1'b1;
            done <= 1'b0;

        end

        else if (busy) begin

            // Set the bit currently being tested
            trial_code = dac_code | (10'b1 << bit_count);

            // Comparator decision
            if (comp_out)
                dac_code <= trial_code;

            // Move to the next bit
            if (bit_count == 0) begin

                busy <= 1'b0;
                done <= 1'b1;

            end
            else begin

                bit_count <= bit_count - 1'b1;

            end

        end

    end

endmodule
