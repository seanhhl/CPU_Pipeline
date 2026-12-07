// 112261014

module Forwarding_Unit(
    regwrite_mem,
    regwrite_wb,
    idex_regs,
    idex_regt,
    exmem_regd,
    memwb_regd,
    forwarda,
    forwardb
);

input wire regwrite_mem;
input wire regwrite_wb;
input wire [4:0] idex_regs;
input wire [4:0] idex_regt;
input wire [4:0] exmem_regd;
input wire [4:0] memwb_regd;

output reg [1:0] forwarda;
output reg [1:0] forwardb;

always @(*) begin
    forwarda = 2'b00;
    forwardb = 2'b00;

    // forwardA（idex_regs）
    if (regwrite_mem && exmem_regd != 5'd0 && exmem_regd == idex_regs)
        forwarda = 2'b10;  // EX/MEM
    else if (regwrite_wb && memwb_regd != 5'd0 && memwb_regd == idex_regs)
        forwarda = 2'b01;  // MEM/WB

    // forwardB（idex_regt）
    if (regwrite_mem && exmem_regd != 5'd0 && exmem_regd == idex_regt)
        forwardb = 2'b10;  // EX/MEM
    else if (regwrite_wb && memwb_regd != 5'd0 && memwb_regd == idex_regt)
        forwardb = 2'b01;  // MEM/WB
end

endmodule
