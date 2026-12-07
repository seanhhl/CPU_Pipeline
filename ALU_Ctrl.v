// 112261014
module ALU_Ctrl(
        funct_i,
        ALUOp_i,
        ALUCtrl_o,
        shift_o,
        jr_o
        );
          
// I/O ports 
input      [5:0] funct_i;
input      [1:0] ALUOp_i;

output reg [3:0] ALUCtrl_o; 
output reg [2:0] shift_o; 
output reg jr_o; 
     
// Internal Signals


// Main function
always @(*) begin
        ALUCtrl_o = 4'b0000;
        shift_o = 3'b000;
        jr_o = 1'b0;
    case(ALUOp_i)
        2'b00: ALUCtrl_o = 4'b0010; // For lw, sw, addi → ADD
        2'b01: ALUCtrl_o = 4'b0110; // For beq, bne → SUB
        2'b10: begin // R-type instructions, use funct_i
            case(funct_i)
                6'b100010: ALUCtrl_o = 4'b0010; // add
                6'b100000: ALUCtrl_o = 4'b0110; // sub
                6'b100101: ALUCtrl_o = 4'b0000; // and
                6'b100100: ALUCtrl_o = 4'b0001; // or
                6'b101010: ALUCtrl_o = 4'b1100; // nor
                6'b100111: ALUCtrl_o = 4'b0111; // slt
                6'b000000: shift_o = 3'b110; // sll
                6'b000010: shift_o = 3'b111; // srl
                6'b000100: shift_o = 3'b100; // sllv
                6'b000110: shift_o = 3'b101; // srlv
                6'b001000: jr_o = 1'b1; // jr
                default:   ALUCtrl_o = 4'b0000; // undefined
            endcase
        end
        default: ALUCtrl_o = 4'b1111; // undefined ALUOp
    endcase
end  

endmodule
