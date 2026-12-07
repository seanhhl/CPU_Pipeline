// 112261014
module Hazard_Detection(
    memread,
    instr_i,
    idex_regt,
    branch,
    pcwrite,
    ifid_write,
    ifid_flush,
    idex_flush,
    exmem_flush
);

input wire memread;
input wire [31:0] instr_i;
input wire [4:0] idex_regt;
input wire branch;

output reg pcwrite;
output reg ifid_write;
output reg ifid_flush;
output reg idex_flush;
output reg exmem_flush;

// Internal signals
wire [4:0] ifid_rs = instr_i[25:21];
wire [4:0] ifid_rt = instr_i[20:16];

wire load_use_hazard = memread && ((idex_regt == ifid_rs) || (idex_regt == ifid_rt));

always @(*) begin
    pcwrite     = 1;
    ifid_write  = 1;
    ifid_flush  = 0;
    idex_flush  = 0;
    exmem_flush = 0;

    // Load-use hazard
    if (load_use_hazard) begin
        pcwrite     = 0;
        ifid_write  = 0;
        idex_flush  = 1; 
    end
    // Branch hazard
    else if (branch) begin
        ifid_flush  = 1;
        idex_flush  = 1;
        exmem_flush = 1;
    end
end

endmodule
