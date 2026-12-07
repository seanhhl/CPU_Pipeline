// 112261014
module Decoder( 
	instr_op_i,
	ALU_op_o,
	ALUSrc_o,
	RegWrite_o,
	RegDst_o,
	Branch_o,
	Jump_o,
	MemRead_o,
	MemWrite_o,
	MemtoReg_o
);

// I/O ports
input	[5:0] instr_op_i;  // 6-bit opcode

output	reg [1:0] ALU_op_o;
output	reg [1:0] RegDst_o, MemtoReg_o;
output	reg [1:0] Branch_o;
output	reg ALUSrc_o, RegWrite_o, Jump_o, MemRead_o, MemWrite_o;

// Internal Signals


// Main function
always@(*) begin
	// default values
	ALU_op_o    = 2'b00;
	RegDst_o    = 2'b00;
	MemtoReg_o  = 2'b00;
	Branch_o    = 2'b00;
	ALUSrc_o    = 1'b0;
	RegWrite_o  = 1'b0;
	Jump_o      = 1'b0;
	MemRead_o   = 1'b0;
	MemWrite_o  = 1'b0;

	case(instr_op_i)
		6'b000000: begin // R-type (add, sub, AND, OR, NOR, etc.)
			RegDst_o    = 2'b01;
			RegWrite_o  = 1'b1;
			ALU_op_o    = 2'b10;  // ALU決定運算類型（add, sub, etc.）
		end
		6'b101011: begin // lw (Load Word)
			ALUSrc_o    = 1'b1;   
			MemtoReg_o  = 2'b01;  
			RegWrite_o  = 1'b1;   
			MemRead_o   = 1'b1;   
			ALU_op_o    = 2'b00;  
		end
		6'b100011: begin // sw (Store Word)
			ALUSrc_o    = 1'b1;   
			MemWrite_o  = 1'b1;   
			ALU_op_o    = 2'b00;  
		end
		6'b000101: begin // beq
			Branch_o    = 2'b01;  // 分支條件
			ALU_op_o    = 2'b01;  // 比較運算
		end
		6'b000100: begin // bne
			Branch_o    = 2'b10;  // 分支條件（不等）
			ALU_op_o    = 2'b01;  // 比較運算
		end
		6'b001000: begin // addi
			ALUSrc_o    = 1'b1;   // 使用立即數
			RegWrite_o  = 1'b1;
			ALU_op_o    = 2'b00;  // 進行加法運算
		end
		6'b000011: begin // jump
			Jump_o      = 1'b1;
		end
		6'b000010: begin // jal
			Jump_o      = 1'b1;
			RegWrite_o  = 1'b1;
			RegDst_o    = 2'b10;  // 將返回地址寫入 $ra
			MemtoReg_o  = 2'b10;  // 來自 PC
		end
		default: begin
			// 預設為全關
		end
	endcase
end

endmodule
