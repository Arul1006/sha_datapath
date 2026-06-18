`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: sha256_core
// Description: Top-level SHA-256 Engine combining controller, datapath, and ROM.
//////////////////////////////////////////////////////////////////////////////////

module sha256_core (
    input  wire        clk,
    input  wire        rst_n,
    
    // Handshaking IO
    input  wire [31:0] data_in,
    input  wire        data_vld,
    output wire        data_rdy,
    input  wire        first_block,
    output wire        done,
    
    // Output Hash
    output wire [255:0] digest
);

    // --- Interconnect wires ---
    wire [3:0]  sel_A;
    wire [3:0]  sel_B;
    wire [3:0]  sel_C;
    wire [3:0]  sel_D;
    wire [1:0]  aluop;
    wire [1:0]  au_sel;
    wire        out_sel;
    wire [3:0]  wr_dst;
    wire        reg_we;
    
    wire        w_wr_en;
    wire [3:0]  w_wr_addr;
    wire [3:0]  w_rd_addr_A;
    wire [3:0]  w_rd_addr_B;
    wire [3:0]  w_rd_addr_C;
    wire [3:0]  w_rd_addr_D;
    
    wire        h_wr_en;
    wire [2:0]  h_wr_addr;
    wire [2:0]  h_rd_addr;
    
    wire        round_en;
    wire [5:0]  k_addr;
    
    wire        msg_wr_en;
    wire        h_load_en;
    wire [31:0] ext_data;
    
    wire [31:0] k_in;
    wire [31:0] data_out;
    wire [31:0] dbg_a;
    wire [31:0] dbg_e;

    // --- Controller ---
    sha256_controller u_ctrl (
        .clk         (clk),
        .rst_n       (rst_n),
        .data_in     (data_in),
        .data_vld    (data_vld),
        .data_rdy    (data_rdy),
        .first_block (first_block),
        .done        (done),
        .sel_A      (sel_A),
        .sel_B      (sel_B),
        .sel_C      (sel_C),
        .sel_D      (sel_D),
        .aluop      (aluop),
        .au_sel     (au_sel),
        .out_sel    (out_sel),
        .wr_dst     (wr_dst),
        .reg_we     (reg_we),
        .w_wr_en    (w_wr_en),
        .w_wr_addr  (w_wr_addr),
        .w_rd_addr_A(w_rd_addr_A),
        .w_rd_addr_B(w_rd_addr_B),
        .w_rd_addr_C(w_rd_addr_C),
        .w_rd_addr_D(w_rd_addr_D),
        .h_wr_en    (h_wr_en),
        .h_wr_addr  (h_wr_addr),
        .h_rd_addr  (h_rd_addr),
        .round_en   (round_en),
        .k_addr     (k_addr),
        .msg_wr_en  (msg_wr_en),
        .h_load_en  (h_load_en),
        .ext_data   (ext_data)
    );

    // --- Datapath ---
    garcia_datapath u_datapath (
        .clk        (clk),
        .rst_n      (rst_n),
        .round_en   (round_en),
        .sel_A      (sel_A),
        .sel_B      (sel_B),
        .sel_C      (sel_C),
        .sel_D      (sel_D),
        .aluop      (aluop),
        .au_sel     (au_sel),
        .out_sel    (out_sel),
        .wr_dst     (wr_dst),
        .reg_we     (reg_we),
        .w_wr_en    (w_wr_en),
        .w_wr_addr  (w_wr_addr),
        .w_rd_addr_A(w_rd_addr_A),
        .w_rd_addr_B(w_rd_addr_B),
        .w_rd_addr_C(w_rd_addr_C),
        .w_rd_addr_D(w_rd_addr_D),
        .h_wr_en    (h_wr_en),
        .h_wr_addr  (h_wr_addr),
        .h_rd_addr  (h_rd_addr),
        .k_in       (k_in),
        .ext_data   (ext_data),
        .msg_wr_en  (msg_wr_en),
        .h_load_en  (h_load_en),
        .data_out   (data_out),
        .dbg_a      (dbg_a),
        .dbg_e      (dbg_e),
        .digest     (digest)
    );

    // --- K Constants ROM ---
    k_rom u_k_rom (
        .clk   (clk),
        .addr  (k_addr),
        .k_out (k_in)
    );

endmodule
