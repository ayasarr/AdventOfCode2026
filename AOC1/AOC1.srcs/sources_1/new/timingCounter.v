`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 11:21:03 PM
// Design Name: 
// Module Name: timingCounter
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module timingCounter(clk,rst,start,stop,cnt);

input clk,rst,start,stop;
output reg [31:0] cnt;

reg run;

always @ (posedge clk or posedge rst)
begin
    if(rst)
    begin
        cnt <= 0;
        run <= 1'b0;
    end
    else
    begin
        if(start || (run & ~stop))
        begin
            run <= 1'b1;
            cnt <= cnt + 1;
        end
        else if(stop)
        begin
            run <= 1'b0;
        end
    end
end

endmodule
