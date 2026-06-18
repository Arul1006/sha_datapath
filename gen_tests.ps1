$tests = @(
    @{ len = 0; char = ''; desc = 'Input = ""' },
    @{ len = 3; char = 'abc'; desc = 'Input = "abc"' },
    @{ len = 40; char = 'A'; desc = '1 block message' },
    @{ len = 100; char = 'B'; desc = '2 block message' },
    @{ len = 160; char = 'C'; desc = '3 block message' },
    @{ len = 220; char = 'D'; desc = '4 block message' },
    @{ len = 280; char = 'E'; desc = '5 block message' }
)

$out = @"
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
        
"@

$testNum = 1
foreach ($t in $tests) {
    if ($t.len -eq 3 -and $t.char -eq 'abc') {
        $msg = [System.Text.Encoding]::ASCII.GetBytes("abc")
    } elseif ($t.len -eq 0) {
        $msg = [byte[]]@()
    } else {
        $msg = [System.Text.Encoding]::ASCII.GetBytes([string]::new($t.char, $t.len))
    }

    $sha256 = [System.Security.Cryptography.SHA256]::Create()
    $hashBytes = $sha256.ComputeHash($msg)
    $hash = ([System.BitConverter]::ToString($hashBytes) -replace '-', '').ToLower()

    $padded = [System.Collections.ArrayList]::new($msg)
    $padded.Add([byte]0x80) | Out-Null
    while ($padded.Count % 64 -ne 56) {
        $padded.Add([byte]0x00) | Out-Null
    }
    
    $lenBits = [uint64]($msg.Length * 8)
    $lenBytes = [System.BitConverter]::GetBytes($lenBits)
    if ([System.BitConverter]::IsLittleEndian) {
        [System.Array]::Reverse($lenBytes)
    }
    $padded.AddRange($lenBytes)
    
    $out += "`n        // ================================================================`n"
    $out += "        // TEST $($testNum): $($t.desc) ($($padded.Count / 64) blocks)`n"
    $out += "        // ================================================================`n"
    $out += "        `$display(`"\n================================================`");`n"
    $out += "        `$display(`"TEST $($testNum): $($t.desc)`");`n"
    
    for ($i = 0; $i -lt $padded.Count; $i += 64) {
        $block = $padded.GetRange($i, 64)
        $blockHex = ([System.BitConverter]::ToString($block.ToArray()) -replace '-', '').ToLower()
        $formatted = ""
        for ($j = 0; $j -lt 128; $j += 8) {
            $formatted += $blockHex.Substring($j, 8)
            if ($j -lt 120) { $formatted += "_" }
        }
        $first = if ($i -eq 0) { "1" } else { "0" }
        $out += "        send_block(512'h$formatted, $first);`n"
        $out += "        wait(done);`n"
        $out += "        #10;`n"
    }
    
    $formattedHash = ""
    for ($j = 0; $j -lt 64; $j += 8) {
        $formattedHash += $hash.Substring($j, 8)
        if ($j -lt 56) { $formattedHash += "_" }
    }
    
    $out += "        expected_digest = 256'h$formattedHash;`n"
    $out += "        `$display(`"Expected : %h`", expected_digest);`n"
    $out += "        `$display(`"Got      : %h`", digest);`n"
    $out += "        if (digest == expected_digest) begin`n"
    $out += "            `$display(`"PASS`");`n"
    $out += "        end else begin`n"
    $out += "            `$display(`"FAIL`");`n"
    $out += "            errors = errors + 1;`n"
    $out += "        end`n"
    $out += "        #50;`n"
    
    $testNum++
}

$out += @"
        if (errors == 0) `$display("ALL TESTS PASSED.");
        else `$display("%0d TESTS FAILED.", errors);
        `$finish;
    end
endmodule
"@

[System.IO.File]::WriteAllText("tb_sha256.v", $out, [System.Text.Encoding]::ASCII)
