
        // ================================================================
        // TEST 3: 1 block message (1 blocks)
        // ================================================================
        $display("\n================================================");
        $display("TEST 3: 1 block message");
        block_in = 512'h41414141_41414141_41414141_41414141_41414141_41414141_41414141_41414141_41414141_41414141_80000000_00000000_00000000_00000000_00000000_00000140;
        first_block = 1;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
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
        block_in = 512'h42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242;
        first_block = 1;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_42424242_80000000_00000000_00000000_00000000_00000000_00000000_00000320;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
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
        block_in = 512'h43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343;
        first_block = 1;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h43434343_43434343_43434343_43434343_43434343_43434343_43434343_43434343_80000000_00000000_00000000_00000000_00000000_00000000_00000000_00000500;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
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
        block_in = 512'h44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444;
        first_block = 1;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444_44444444;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h44444444_44444444_44444444_44444444_44444444_44444444_44444444_80000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_000006e0;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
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
        block_in = 512'h45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545;
        first_block = 1;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545_45454545;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        wait(done);
        #10;
        block_in = 512'h45454545_45454545_45454545_45454545_45454545_45454545_80000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_00000000_000008c0;
        first_block = 0;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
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
