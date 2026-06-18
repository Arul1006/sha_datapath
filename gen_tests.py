import hashlib
import struct

def pad_message(msg):
    l = len(msg) * 8
    msg += b'\x80'
    while (len(msg) % 64) != 56:
        msg += b'\x00'
    msg += struct.pack('>Q', l)
    return msg

def format_verilog_blocks(msg_bytes):
    blocks = []
    for i in range(0, len(msg_bytes), 64):
        block = msg_bytes[i:i+64]
        # format as 512'h...
        hex_str = block.hex()
        # chunk into 32-bit (8 char) words with underscores for readability
        chunks = [hex_str[j:j+8] for j in range(0, 128, 8)]
        blocks.append("512'h" + "_".join(chunks))
    return blocks

def generate_test(test_num, msg, desc):
    h = hashlib.sha256(msg).hexdigest()
    padded = pad_message(msg)
    blocks = format_verilog_blocks(padded)
    
    code = f"""
        // ================================================================
        // TEST {test_num}: {desc} ({len(blocks)} blocks)
        // ================================================================
        $display("\\n================================================");
        $display("TEST {test_num}: {desc}");
"""
    for idx, b in enumerate(blocks):
        code += f"""
        block_in = {b};
        first_block = {"1" if idx == 0 else "0"};
        start = 1;
        #10 start = 0;
        wait(done);
        #10;
"""
    
    code += f"""
        expected_digest = 256'h{h[:8]}_{h[8:16]}_{h[16:24]}_{h[24:32]}_{h[32:40]}_{h[40:48]}_{h[48:56]}_{h[56:64]};
        $display("Expected : %h", expected_digest);
        $display("Got      : %h", digest);
        
        if (digest == expected_digest) begin
            $display("PASS");
        end else begin
            $display("FAIL");
            errors = errors + 1;
        end
        #50;
"""
    return code

with open('tb_tests.vh', 'w') as f:
    f.write(generate_test(3, b'A' * 40, "1 block message"))
    f.write(generate_test(4, b'B' * 100, "2 block message"))
    f.write(generate_test(5, b'C' * 160, "3 block message"))
    f.write(generate_test(6, b'D' * 220, "4 block message"))
    f.write(generate_test(7, b'E' * 280, "5 block message"))
