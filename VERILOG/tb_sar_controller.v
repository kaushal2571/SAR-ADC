
`timescale 1ns/1ps

module tb_sar_controller;

    reg clk;
    reg rst;
    reg start;

    wire comp_out;
    wire [9:0] dac_code;
    wire done;

    integer vin_code;
    integer pass_count;
    integer fail_count;

    // --------------------------------
    // DUT INSTANTIATION
    // --------------------------------

    sar_controller #(
        .SETTLE_CYCLES(2)
    ) DUT (
        .clk(clk),
        .rst(rst),
        .start(start),
        .comp_out(comp_out),
        .dac_code(dac_code),
        .done(done)
    );

    // --------------------------------
    // CLOCK GENERATION
    // 10 ns clock period
    // --------------------------------

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // --------------------------------
    // BEHAVIOURAL COMPARATOR MODEL
    // --------------------------------

    // Comparator gives 1 when Vin >= trial DAC code.
    assign comp_out = (vin_code >= dac_code);

    // --------------------------------
    // RESET TASK
    // --------------------------------

    task apply_reset;
    begin
        @(negedge clk);
        rst = 1;
        start = 0;

        repeat(2) @(negedge clk);

        rst = 0;

        @(negedge clk);
    end
    endtask

    // --------------------------------
    // CONVERSION TEST TASK
    // --------------------------------

    task test_conversion;
        input integer input_code;
        input integer expected_code;

        integer cycle_count;

    begin
        vin_code = input_code;

        // Start conversion
        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait for conversion completion
        cycle_count = 0;

        while ((done !== 1'b1) && (cycle_count < 100)) begin
            @(posedge clk);
            #1;
            cycle_count = cycle_count + 1;
        end

        // Check conversion result
        if (done === 1'b1) begin

            if (dac_code === expected_code) begin
                $display("--------------------------------------");
                $display("PASS");
                $display("Input Code    = %0d", input_code);
                $display("Expected Code = %0d", expected_code);
                $display("Actual Code   = %0d", dac_code);
                $display("Binary Output = %b", dac_code);
                $display("Cycles        = %0d", cycle_count);

                pass_count = pass_count + 1;
            end
            else begin
                $display("--------------------------------------");
                $display("FAIL: Wrong DAC output");
                $display("Input Code    = %0d", input_code);
                $display("Expected Code = %0d", expected_code);
                $display("Actual Code   = %0d", dac_code);

                fail_count = fail_count + 1;
            end

        end
        else begin
            $display("FAIL: Conversion timeout for input %0d",
                     input_code);

            fail_count = fail_count + 1;
        end

        // Wait until done returns low before next conversion
        @(negedge clk);
        if (done !== 1'b0) begin
            $display("FAIL: Done signal did not return low");
            fail_count = fail_count + 1;
        end

    end
    endtask

    // --------------------------------
    // MAIN VERIFICATION
    // --------------------------------

    initial begin

        pass_count = 0;
        fail_count = 0;

        rst = 0;
        start = 0;
        vin_code = 0;

        $display("");
        $display("======================================");
        $display(" SAR ADC FSM CONTROLLER VERIFICATION ");
        $display("======================================");

        // Test 1: Reset operation
        apply_reset();

        if ((dac_code == 0) && (done == 0)) begin
            $display("PASS: Reset operation");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Reset operation");
            fail_count = fail_count + 1;
        end

        // Test 2: Minimum input
        test_conversion(0, 0);

        // Test 3: One LSB
        test_conversion(1, 1);

        // Test 4: Low input
        test_conversion(100, 100);

        // Test 5: Middle input
        test_conversion(341, 341);

        // Test 6: Half-scale input
        test_conversion(512, 512);

        // Test 7: Intermediate input
        test_conversion(700, 700);

        // Test 8: Near maximum input
        test_conversion(1022, 1022);

        // Test 9: Maximum input
        test_conversion(1023, 1023);

        // --------------------------------
        // FINAL REPORT
        // --------------------------------

        $display("");
        $display("======================================");
        $display("       FINAL VERIFICATION REPORT      ");
        $display("======================================");

        $display("Total Passed Tests = %0d", pass_count);
        $display("Total Failed Tests = %0d", fail_count);

        if (fail_count == 0)
            $display("OVERALL RESULT: ALL TESTS PASSED");
        else
            $display("OVERALL RESULT: VERIFICATION FAILED");

        $display("======================================");

        #20;
        $finish;

    end

    // --------------------------------
    // WAVEFORM MONITOR
    // --------------------------------

    initial begin
        $monitor(
            "TIME=%0t CLK=%b RST=%b START=%b VIN=%0d COMP=%b DAC=%0d DONE=%b",
            $time, clk, rst, start, vin_code,
            comp_out, dac_code, done
        );
    end

endmodule
