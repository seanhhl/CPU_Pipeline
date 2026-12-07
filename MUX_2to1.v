// 112261014
module MUX_2to1(
               data0_i,
               data1_i,
               select_i,
               data_o
               );

parameter size = 1;			   
			
// I/O ports               
input   [size-1:0] data0_i;          
input   [size-1:0] data1_i;
input              select_i;

output  [size-1:0] data_o; 
reg     [size-1:0] data_o; 

// Internal Signals


// Main function
always@(*) begin
    if (select_i == 0)
        data_o = data0_i;
    else
        data_o = data1_i;
end

endmodule

          
          