`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: sha256_controller
// Description: State machine to drive Garcia Datapath
//////////////////////////////////////////////////////////////////////////////////

module sha256_controller (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        data_vld,
    output reg         data_rdy,
    
    // External block input
    input  wire [31:0] data_in,
    input  wire        first_block,
    output reg         done,

    // Datapath controls
    output reg [3:0]  sel_A,
    output reg [3:0]  sel_B,
    output reg [3:0]  sel_C,
    output reg [3:0]  sel_D,
    output reg [1:0]  aluop,
    output reg [1:0]  au_sel,
    output reg        out_sel,
    output reg [3:0]  wr_dst,
    output reg        reg_we,
    
    output reg        w_wr_en,
    output reg [3:0]  w_wr_addr,
    output reg [3:0]  w_rd_addr_A,
    output reg [3:0]  w_rd_addr_B,
    output reg [3:0]  w_rd_addr_C,
    output reg [3:0]  w_rd_addr_D,
    
    output reg        h_wr_en,
    output reg [2:0]  h_wr_addr,
    output reg [2:0]  h_rd_addr,
    
    output reg        round_en,
    output reg [5:0]  k_addr,
    
    output reg        msg_wr_en,
    output reg        h_load_en,
    output reg [31:0] ext_data
);

    // States
    localparam S_IDLE        = 4'd0;
    localparam S_LOAD_IV     = 4'd1;
    localparam S_LOAD_MSG    = 4'd2;
    localparam S_INIT_VARS   = 4'd3;
    localparam S_COMPRESS_WT = 4'd4;
    localparam S_COMPRESS_TX = 4'd5;
    localparam S_COMPRESS_TY = 4'd6;
    localparam S_COMPRESS_TZ = 4'd7;
    localparam S_UPDATE_H    = 4'd8;
    localparam S_DONE        = 4'd9;

    reg [3:0] state, next_state;
    reg [6:0] round_ctr, next_round_ctr;
    reg [3:0] sub_ctr, next_sub_ctr;
    
    // Rotating pointers for working variables a..h
    reg [2:0] p_start;
    wire [2:0] p_a = p_start;
    wire [2:0] p_b = p_start + 1;
    wire [2:0] p_c = p_start + 2;
    wire [2:0] p_d = p_start + 3;
    wire [2:0] p_e = p_start + 4;
    wire [2:0] p_f = p_start + 5;
    wire [2:0] p_g = p_start + 6;
    wire [2:0] p_h = p_start + 7;

    // IV ROM
    wire [31:0] IV [0:7];
    assign IV[0] = 32'h6a09e667;
    assign IV[1] = 32'hbb67ae85;
    assign IV[2] = 32'h3c6ef372;
    assign IV[3] = 32'ha54ff53a;
    assign IV[4] = 32'h510e527f;
    assign IV[5] = 32'h9b05688c;
    assign IV[6] = 32'h1f83d9ab;
    assign IV[7] = 32'h5be0cd19;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE;
            round_ctr <= 0;
            sub_ctr <= 0;
            p_start <= 0;
        end else begin
            state <= next_state;
            round_ctr <= next_round_ctr;
            sub_ctr <= next_sub_ctr;
            if (state == S_COMPRESS_TZ) p_start <= p_start - 1;
            else if (state == S_IDLE)   p_start <= 0;
        end
    end

    always @(*) begin
        // Default values
        next_state = state;
        next_round_ctr = round_ctr;
        next_sub_ctr = sub_ctr;
        
        sel_A = 4'd11; sel_B = 4'd11; sel_C = 4'd11; sel_D = 4'd11;
        aluop = 2'b00; au_sel = 2'b11; out_sel = 0; wr_dst = 4'd8; reg_we = 0;
        w_wr_en = 0; w_wr_addr = 0;
        w_rd_addr_A = 0; w_rd_addr_B = 0; w_rd_addr_C = 0; w_rd_addr_D = 0;
        h_wr_en = 0; h_wr_addr = 0; h_rd_addr = 0;
        round_en = 0; k_addr = round_ctr[5:0]; // Default to current round
        msg_wr_en = 0; h_load_en = 0; ext_data = 0;
        done = 0;
        data_rdy = 0;

        case (state)
            S_IDLE: begin
                if (data_vld) begin
                    if (first_block) next_state = S_LOAD_IV;
                    else next_state = S_LOAD_MSG;
                    next_sub_ctr = 0;
                end
            end
            
            S_LOAD_IV: begin
                h_load_en = 1;
                h_wr_addr = sub_ctr[2:0];
                ext_data = IV[sub_ctr[2:0]];
                if (sub_ctr == 7) begin
                    next_state = S_LOAD_MSG;
                    next_sub_ctr = 0;
                end else begin
                    next_sub_ctr = sub_ctr + 1;
                end
            end
            
            S_LOAD_MSG: begin
                data_rdy = 1;
                if (data_vld) begin
                    msg_wr_en = 1;
                    w_wr_addr = sub_ctr[3:0];
                    ext_data = data_in;
                    if (sub_ctr == 15) begin
                        next_state = S_INIT_VARS;
                        next_sub_ctr = 0;
                    end else begin
                        next_sub_ctr = sub_ctr + 1;
                    end
                end
            end
            
            S_INIT_VARS: begin
                sel_A = 4'd9; // H_prev
                h_rd_addr = sub_ctr[2:0];
                au_sel = 2'b01; // out = A
                out_sel = 1;    // AU
                reg_we = 1;
                case (sub_ctr)
                    0: wr_dst = {1'b0, p_a};
                    1: wr_dst = {1'b0, p_b};
                    2: wr_dst = {1'b0, p_c};
                    3: wr_dst = {1'b0, p_d};
                    4: wr_dst = {1'b0, p_e};
                    5: wr_dst = {1'b0, p_f};
                    6: wr_dst = {1'b0, p_g};
                    7: wr_dst = {1'b0, p_h};
                    default: wr_dst = 4'd8;
                endcase
                if (sub_ctr == 7) begin
                    next_state = S_COMPRESS_WT;
                    next_round_ctr = 0;
                end else begin
                    next_sub_ctr = sub_ctr + 1;
                end
            end
            
            S_COMPRESS_WT: begin
                round_en = 1;
                w_wr_addr = round_ctr[3:0];
                if (round_ctr >= 16) begin
                    aluop = 2'b11;
                    sel_A = 4'd8; sel_B = 4'd8; sel_C = 4'd8; sel_D = 4'd8;
                    w_rd_addr_A = round_ctr[3:0] - 4'd2;
                    w_rd_addr_B = round_ctr[3:0] - 4'd7;
                    w_rd_addr_C = round_ctr[3:0] - 4'd15;
                    w_rd_addr_D = round_ctr[3:0] - 4'd16;
                    out_sel = 0;
                    w_wr_en = 1; 
                end
                next_state = S_COMPRESS_TX;
            end
            
            S_COMPRESS_TX: begin
                round_en = 1;
                aluop = 2'b00;
                sel_A = {1'b0, p_e};
                sel_B = {1'b0, p_f};
                sel_C = {1'b0, p_g};
                sel_D = 4'd8; // Wt
                w_rd_addr_D = round_ctr[3:0];
                out_sel = 0; 
                next_state = S_COMPRESS_TY;
            end
            
            S_COMPRESS_TY: begin
                round_en = 1;
                aluop = 2'b01;
                sel_A = {1'b0, p_h};
                sel_B = 4'd10; // Kt
                sel_C = {1'b0, p_d};
                sel_D = 4'd11; // D' = Tx (from Reg1)
                out_sel = 0;
                
                reg_we = 1;
                wr_dst = {1'b0, p_d}; // write Ty to p_d (which becomes e)
                
                next_state = S_COMPRESS_TZ;
            end
            
            S_COMPRESS_TZ: begin
                round_en = 1;
                aluop = 2'b10;
                sel_A = {1'b0, p_a};
                sel_B = {1'b0, p_b};
                sel_C = {1'b0, p_c};
                sel_D = 4'd11; // D' = Ty - d (from Reg1 - Reg2)
                out_sel = 0;
                
                reg_we = 1;
                wr_dst = {1'b0, p_h}; // write Tz to p_h (which becomes a)
                
                if (round_ctr == 63) begin
                    next_state = S_UPDATE_H;
                    next_sub_ctr = 0;
                end else begin
                    next_state = S_COMPRESS_WT;
                    next_round_ctr = round_ctr + 1;
                end
            end
            
            S_UPDATE_H: begin
                sel_A = 4'd9; // H_prev
                h_rd_addr = sub_ctr[2:0];
                
                case(sub_ctr)
                    0: sel_B = {1'b0, p_a};
                    1: sel_B = {1'b0, p_b};
                    2: sel_B = {1'b0, p_c};
                    3: sel_B = {1'b0, p_d};
                    4: sel_B = {1'b0, p_e};
                    5: sel_B = {1'b0, p_f};
                    6: sel_B = {1'b0, p_g};
                    7: sel_B = {1'b0, p_h};
                    default: sel_B = 4'd11;
                endcase
                
                au_sel = 2'b00; // A + B
                out_sel = 1; // AU
                h_wr_en = 1;
                h_wr_addr = sub_ctr[2:0];
                
                if (sub_ctr == 7) begin
                    next_state = S_DONE;
                end else begin
                    next_sub_ctr = sub_ctr + 1;
                end
            end
            
            S_DONE: begin
                done = 1;
                // In streaming interface, return to IDLE automatically or wait until !data_vld.
                // We'll return to IDLE immediately so next block can start, or we can just go to IDLE.
                // Wait, if we return to IDLE, done only pulses for 1 cycle!
                // To keep handshake standard, we can return to IDLE unconditionally,
                // and the testbench looks for done == 1.
                next_state = S_IDLE;
            end
            
            default: next_state = S_IDLE;
        endcase
    end

endmodule
