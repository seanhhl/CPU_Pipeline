// 112261014

`include "MUX_2to1.v"
`include "MUX_3to1.v"
`include "MUX_4to1.v"
`include "Adder.v"
`include "ALU.v"
`include "ALU_Ctrl.v"
`include "Reg_File.v"
`include "Data_Memory.v"
`include "Decoder.v"
`include "Instruction_Memory.v"
`include "Pipe_Reg.v"
`include "ProgramCounter.v"
`include "Shift_Left_Two_32.v"
`include "Sign_Extend.v"
`include "Forwarding_Unit.v"
`include "Hazard_Detection.v"


`timescale 1ns / 1ps

module Pipe_CPU_PRO(
    clk_i,
    rst_i
);
    
input clk_i;
input rst_i;

// TO DO

// Internal signal
wire [31:0] next_ins_addr, pc_out, pc_plus4, instr, extended, after_branch_mux, branch_addr, 
        after_jump_mux, reg_data1, reg_data2, alu_data1, alu_data2, alu_result, mem_result, 
        write_back;

wire [1:0] ALU_op; //decoder
wire [1:0] RegDst, MemtoReg;
wire [1:0] Branch;
wire ALUSrc, RegWrite, Jump, MemRead, MemWrite;
wire [5-1:0] write_reg_mux;

wire [3:0] ALUCtrl; //alu ctrl
wire alu_zero;
wire pc_src;

wire [1:0] forward_rs, forward_rt;
wire [31:0] fwd_data1, fwd_data2;
wire pc_write, ifid_write;
wire ifid_flush, idex_flush, exmem_flush;

assign pc_plus4 = pc_out + 32'd4;
// IF stage
reg [31:0] ifid_pc_plus4, ifid_instr;

always @(posedge clk_i) begin
    if (~rst_i || ifid_flush) begin
        ifid_pc_plus4 <= 0;
        ifid_instr <= 0;
    end else if (ifid_write) begin
        ifid_pc_plus4 <= pc_plus4;
        ifid_instr <= instr;
    end
end

// ID stage
reg idex_RegWrite,
    idex_MemtoReg,
    idex_MemRead,
    idex_MemWrite,
    idex_ALUSrc,
    idex_RegDst;
reg [1:0] idex_ALU_op, idex_Branch;
reg [31:0] idex_pc_plus4, idex_reg_data1, idex_reg_data2, idex_extended;
reg [4:0] idex_rs, idex_rt, idex_rd;

always @(posedge clk_i) begin
    if (~rst_i || idex_flush) begin
        idex_RegWrite <= 0;
        idex_MemtoReg <= 0;
        idex_Branch <= 0;
        idex_MemRead <= 0;
        idex_MemWrite <= 0;
        idex_ALU_op <= 0;
        idex_ALUSrc <= 0;
        idex_RegDst <= 0;
        idex_pc_plus4 <= 0;
        idex_reg_data1 <= 0;
        idex_reg_data2 <= 0;
        idex_extended <= 0;
        idex_rs <= 0;
        idex_rt <= 0;
        idex_rd <= 0;
    end else begin
        idex_RegWrite <= RegWrite;
        idex_MemtoReg <= MemtoReg;
        idex_Branch <= Branch;
        idex_MemRead <= MemRead;
        idex_MemWrite <= MemWrite;
        idex_ALU_op <= ALU_op;
        idex_ALUSrc <= ALUSrc;
        idex_RegDst <= RegDst;
        idex_pc_plus4 <= ifid_pc_plus4;
        idex_reg_data1 <= reg_data1;
        idex_reg_data2 <= reg_data2;
        idex_extended <= extended;
        idex_rs <= ifid_instr[25:21];
        idex_rt <= ifid_instr[20:16];
        idex_rd <= ifid_instr[15:11];
    end
end

// EX stage
reg exmem_RegWrite,
    exmem_MemtoReg,
    exmem_MemRead,
    exmem_MemWrite,
    exmem_alu_zero;
reg [1:0] exmem_Branch;
reg [31:0] exmem_branch_addr, exmem_alu_result, exmem_reg_data2;
reg [4:0] exmem_addr_towrite;
reg [4:0] exmem_rs, exmem_rt, exmem_rd;
assign branch_addr = idex_pc_plus4 + (idex_extended << 2);

always @(posedge clk_i) begin
    if (~rst_i || exmem_flush) begin
        exmem_RegWrite <= 0;
        exmem_MemtoReg <= 0;
        exmem_Branch <= 0;
        exmem_MemRead <= 0;
        exmem_MemWrite <= 0;
        exmem_alu_zero <= 0;
        exmem_branch_addr <= 0;
        exmem_alu_result <= 0;
        exmem_reg_data2 <= 0;
        exmem_addr_towrite <= 0;
        exmem_rs <= 0;
        exmem_rt <= 0;
        exmem_rd <= 0;
    end else begin
        exmem_RegWrite <= idex_RegWrite;
        exmem_MemtoReg <= idex_MemtoReg;
        exmem_Branch <= idex_Branch;
        exmem_MemRead <= idex_MemRead;
        exmem_MemWrite <= idex_MemWrite;
        exmem_alu_zero <= alu_zero;
        exmem_branch_addr <= branch_addr;
        exmem_alu_result <= alu_result;
        exmem_reg_data2 <= fwd_data2;
        exmem_addr_towrite <= idex_RegDst ? idex_rd : idex_rt;
        exmem_rs <= idex_rs;
        exmem_rt <= idex_rt;
        exmem_rd <= idex_rd;
    end 
end

// MEM stage
reg memwb_RegWrite,
    memwb_MemtoReg;
reg [31:0] memwb_memdata, memwb_alu_result;
reg [4:0] memwb_addr_towrite;
reg [4:0] memwb_rs, memwb_rt, memwb_rd;

always @(posedge clk_i) begin
    if (~rst_i) begin
        memwb_RegWrite <= 0;
        memwb_MemtoReg <= 0;
        memwb_memdata <= 0;
        memwb_alu_result <= 0;
        memwb_addr_towrite <= 0;
        memwb_rs <= 0;
        memwb_rt <= 0;
        memwb_rd <= 0;
    end else begin
        memwb_RegWrite <= exmem_RegWrite;
        memwb_MemtoReg <= exmem_MemtoReg;
        memwb_memdata <= mem_result;
        memwb_alu_result <= exmem_alu_result;
        memwb_addr_towrite <= exmem_addr_towrite;
        memwb_rs <= exmem_rs;
        memwb_rt <= exmem_rt;
        memwb_rd <= exmem_rd;
    end
end

// WB stage

// Components

Forwarding_Unit fwd_unit(
    .regwrite_mem(exmem_RegWrite),
    .regwrite_wb(memwb_RegWrite),
    .idex_regs(idex_rs),
    .idex_regt(idex_rt),
    .exmem_regd(exmem_addr_towrite),
    .memwb_regd(memwb_addr_towrite),
    .forwarda(forward_rs),
    .forwardb(forward_rt)
);

Hazard_Detection hazard_unit(
    .memread(idex_MemRead),
    .instr_i(ifid_instr),
    .idex_regt(idex_rt),
    .branch(pc_src),
    .pcwrite(pc_write),
    .ifid_write(ifid_write),
    .ifid_flush(ifid_flush),
    .idex_flush(idex_flush),
    .exmem_flush(exmem_flush) // 如果你有分支誤判處理
);

Decoder dec( 
	.instr_op_i(ifid_instr[31:26]),
	.ALU_op_o(ALU_op),
	.ALUSrc_o(ALUSrc),
	.RegWrite_o(RegWrite),
	.RegDst_o(RegDst),
	.Branch_o(Branch),
	.MemRead_o(MemRead),
	.MemWrite_o(MemWrite),
	.MemtoReg_o(MemtoReg)
);

ALU_Ctrl ac(
        .funct_i(idex_extended[5:0]),
        .ALUOp_i(idex_ALU_op),
        .ALUCtrl_o(ALUCtrl)
);

Sign_Extend sex(
        .data_i(ifid_instr[15:0]),
        .data_o(extended)
);

MUX_3to1 #(.size(32)) fwd_mux1(
        .data0_i(idex_reg_data1),
        .data1_i(memwb_MemtoReg ? memwb_memdata : memwb_alu_result),
        .data2_i(exmem_alu_result),
        .select_i(forward_rs),
        .data_o(fwd_data1)
);

MUX_3to1 #(.size(32)) fwd_mux2(
        .data0_i(idex_reg_data2),
        .data1_i(memwb_MemtoReg ? memwb_memdata : memwb_alu_result),
        .data2_i(exmem_alu_result),
        .select_i(forward_rt),
        .data_o(fwd_data2)
);

MUX_2to1 #(.size(32)) data2_src(
        .data0_i(fwd_data2),
        .data1_i(idex_extended),
        .select_i(idex_ALUSrc),
        .data_o(alu_data2)
);

ALU alu(
        .rst_n(rst_i),        
        .src1(fwd_data1),
        .src2(alu_data2),         
        .ALU_control(ALUCtrl),  
        .result(alu_result),       
        .zero(alu_zero)
);

assign pc_src = (exmem_Branch[0] & exmem_alu_zero) | (exmem_Branch[1] & ~exmem_alu_zero);

ProgramCounter PC(
        .clk_i(clk_i),      
        .rst_i(rst_i),
        .pc_write(pc_write),
        .pc_in_i(pc_src ? exmem_branch_addr : pc_plus4),   
        .pc_out_o(pc_out) 
);

Instruction_Memory IM(
        .addr_i(pc_out),  
        .instr_o(instr)    
);

Reg_File RF(
        .clk_i(clk_i),
        .rst_i(rst_i) ,     
        .RSaddr_i(ifid_instr[25:21]),
        .RTaddr_i(ifid_instr[20:16]),
        .RDaddr_i(memwb_addr_towrite), 
        .RDdata_i(memwb_MemtoReg ? memwb_memdata : memwb_alu_result),
        .RegWrite_i(memwb_RegWrite),
        .RSdata_o(reg_data1),  
        .RTdata_o(reg_data2) 
);
	
Data_Memory DM(
	.clk_i(clk_i), 
	.addr_i(exmem_alu_result), 
	.data_i(exmem_reg_data2), 
	.MemRead_i(exmem_MemRead), 
	.MemWrite_i(exmem_MemWrite), 
	.data_o(mem_result)
);

endmodule