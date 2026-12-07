// 112261014
`timescale 1ns/1ps
//`include "MUX_2to1.v"
//`include "MUX_4to1.v"

module ALU_1bit(
	input				src1,       //1 bit source 1  (input)
	input				src2,       //1 bit source 2  (input)
	input				less,       //1 bit less      (input)
	input 				Ainvert,    //1 bit A_invert  (input)
	input				Binvert,    //1 bit B_invert  (input)
	input 				cin,        //1 bit carry in  (input)
	input 	    [2-1:0] operation,  //2 bit operation (input)
	output reg          result,     //1 bit result    (output)
	output reg          cout        //1 bit carry out (output)
	);
		
/* Write your code HERE */
wire A, B, res;

MUX_2to1 A_invert(
	.data0_i(src1),
	.data1_i(~src1),
	.select_i(Ainvert),
	.data_o(A)
);
MUX_2to1 B_invert(
	.data0_i(src2),
	.data1_i(~src2),
	.select_i(Binvert),
	.data_o(B)
);
MUX_4to1 op (
    .data0_i(A & B),
    .data1_i(A | B),
    .data2_i(A ^ B ^ cin),
    .data3_i(less),
    .select_i(operation),
    .data_o(res)
);
always@(*) begin
	result <= res;
	cout <= (A & B) | (A & cin) | (B & cin);
end
endmodule