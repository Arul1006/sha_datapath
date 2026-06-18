// au_unit.v  - García AU (Fig. 3b)
module au_unit (
    input  wire [1:0]  au_sel,
    input  wire [31:0] A,
    input  wire [31:0] B,
    output reg  [31:0] au_out
);

    always @(*) begin
        case (au_sel)
            2'b00:   au_out = A + B;
            2'b01:   au_out = A;
            2'b10:   au_out = B;
            default: au_out = 32'h0;
        endcase
    end

endmodule
