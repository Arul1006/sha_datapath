`timescale 1ns / 1ps

module tb_sha256();

    reg clk;
    reg rst_n;
    
    reg [31:0] data_in;
    reg        data_vld;
    wire       data_rdy;
    reg        first_block;
    wire       done;
    
    wire [255:0] digest;
    
    sha256_core u_core (
        .clk        (clk),
        .rst_n      (rst_n),
        .data_in    (data_in),
        .data_vld   (data_vld),
        .data_rdy   (data_rdy),
        .first_block(first_block),
        .done       (done),
        .digest     (digest)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    task send_block;
        input [511:0] block;
        input is_first;
        integer i;
        begin
            first_block = is_first;
            for (i = 0; i < 16; i = i + 1) begin
                data_in = block[511 - i*32 -: 32];
                data_vld = 1;
                // Wait for data to be accepted
                @(posedge clk);
                while (!data_rdy) @(posedge clk);
            end
            data_vld = 0;
            data_in = 32'hx;
            first_block = 0;
        end
    endtask

    reg [255:0] expected_digest;
    integer errors = 0;

    initial begin
        rst_n = 0;
        data_in = 0;
        data_vld = 0;
        first_block = 0;
        #20;
        rst_n = 1;
        #10;
        
        // ================================================================
        // TEST 1: Input = "" (1 blocks)
        // ================================================================
        $display("\n================================================");
        $display("TEST 1: Input = (empty string)");
        send_block(512'h80000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000, 1);
        wait(done);
        #10;
        expected_digest = 256'he3b0c442_98fc1c14_9afbf4c8_996fb924_27ae41e4_649b934c_a495991b_7852b855;
        $display("Expected : %h", expected_digest);
        $display("Got      : %h", digest);
        if (digest == expected_digest) begin
            $display("PASS");
        end else begin
            $display("FAIL");
            errors = errors + 1;
        end
        #50;

        // ================================================================
        // TEST 2: Input = "abc" (1 blocks)
        // ================================================================
        $display("\n================================================");
        $display("TEST 2: Input = abc");
        send_block(512'h61626380_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000018, 1);
        wait(done);
        #10;
        expected_digest = 256'hba7816bf_8f01cfea_414140de_5dae2223_b00361a3_96177a9c_b410ff61_f20015ad;
        $display("Expected : %h", expected_digest);
        $display("Got      : %h", digest);
        if (digest == expected_digest) begin
            $display("PASS");
        end else begin
            $display("FAIL");
            errors = errors + 1;
        end
        #50;

        // ================================================================
        // TEST 3: 1 block message (1 blocks)
        // ================================================================
        $display("\n================================================");
        $display("TEST 3: 1 block message");
        send_block(512'h41414141_41414141_41414141_41414141_41414141_41414141_41414141_41414141_41414141_41414141_80000000_00000000_00000000_00000000_00000000_00000140, 1);
        wait(done);
        #10;
        expected_digest = 256'hf0a2fb80_ac069907_5fb6c7b0_ee2bcc20_4a1d909e_e3149571_216ec9cc_1d4b9f8e;
        $display("Expected : %h", expected_digest);
        $display("Got      : %h", digest);
        if (digest == expected_digest) begin
            $display("PASS");
        end else begin
            $display("FAIL");
            errors = errors + 1;
        end
        #50;

        // ================================================================
        // TEST 4: 2 block message (2 blocks)
        // ================================================================
        $display("\n================================================");
        $display("TEST 4: 2 block message");
        send_block(512'h42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242, 1);
        wait(done);
        #10;
        send_block(512'h42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_80000000_00000000_00000000_00000000_00000000_00000000_00000320, 0);
        wait(done);
        #10;
        expected_digest = 256'hcfbe7d2d_b2f3dcde_c7c2799f_0b7c611e_5bdfc145_a7639516_e8ec1e51_a65c70ac;
        $display("Expected : %h", expected_digest);
        $display("Got      : %h", digest);
        if (digest == expected_digest) begin
            $display("PASS");
        end else begin
            $display("FAIL");
            errors = errors + 1;
        end
        #50;

        // ================================================================
        // TEST 5: 3 block message (3 blocks)
        // ================================================================
        $display("\n================================================");
        $display("TEST 5: 3 block message");
        send_block(512'h43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343, 1);
        wait(done);
        #10;
        send_block(512'h43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343, 0);
        wait(done);
        #10;
        send_block(512'h43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_80000000_00000000_00000000_00000000_00000000_00000000_00000000_00000500, 0);
        wait(done);
        #10;
        expected_digest = 256'h679d12f9_caa465d5_9f19e61f_4e334c02_af319335_c6239ffa_bb031012_8df66af5;
        $display("Expected : %h", expected_digest);
        $display("Got      : %h", digest);
        if (digest == expected_digest) begin
            $display("PASS");
        end else begin
            $display("FAIL");
            errors = errors + 1;
        end
        #50;

        // ================================================================
        // TEST 6: 4 block message (4 blocks)
        // ================================================================
        $display("\n================================================");
        $display("TEST 6: 4 block message");
        send_block(512'h44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444, 1);
        wait(done);
        #10;
        send_block(512'h44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444, 0);
        wait(done);
        #10;
        send_block(512'h44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444, 0);
        wait(done);
        #10;
        send_block(512'h44444444_44444444_44444444_44444444_44444444_44444444_44444444_80000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_000006e0, 0);
        wait(done);
        #10;
        expected_digest = 256'h7477f3c4_16a255cb_d0227f6f_a5091875_1547663b_3d93e218_a5668a10_018316c0;
        $display("Expected : %h", expected_digest);
        $display("Got      : %h", digest);
        if (digest == expected_digest) begin
            $display("PASS");
        end else begin
            $display("FAIL");
            errors = errors + 1;
        end
        #50;

        // ================================================================
        // TEST 7: 5 block message (5 blocks)
        // ================================================================
        $display("\n================================================");
        $display("TEST 7: 5 block message");
        send_block(512'h45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545, 1);
        wait(done);
        #10;
        send_block(512'h45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545, 0);
        wait(done);
        #10;
        send_block(512'h45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545, 0);
        wait(done);
        #10;
        send_block(512'h45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545, 0);
        wait(done);
        #10;
        send_block(512'h45454545_45454545_45454545_45454545_45454545_45454545_80000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_000008c0, 0);
        wait(done);
        #10;
        expected_digest = 256'h6185dd05_710bec9f_963c9b15_e220f325_b47932af_ab8abe79_774c2a06_2308ee2b;
        $display("Expected : %h", expected_digest);
        $display("Got      : %h", digest);
        if (digest == expected_digest) begin
            $display("PASS");
        end else begin
            $display("FAIL");
            errors = errors + 1;
        end
        #50;
        if (errors == 0) $display("ALL TESTS PASSED.");
        else $display("%0d TESTS FAILED.", errors);
        $finish;
    end
endmodule