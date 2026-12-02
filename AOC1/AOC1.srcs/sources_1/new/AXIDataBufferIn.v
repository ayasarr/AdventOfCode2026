`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 10:59:29 PM
// Design Name: 
// Module Name: AXIDataBufferIn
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


module AXIDataBufferIn(rst,tClk,tData,tValid,tReady,tLast,outBuf,outValid);

input tClk,tValid,tLast,rst;
input [31:0] tData;
output reg tReady,outValid;
output reg [19829:0] outBuf;

always @ (posedge tClk or posedge rst)
begin
    if(rst)
    begin
        outBuf <= 0;
        tReady <= 1;
        outValid <= 1'b0;
    end
    else
    begin
        if(tValid & tReady)
            outBuf <= {outBuf[19819:0],tData[9:0]};
        if(tValid & tReady & tLast)        
        begin
            tReady <= 1'b0;
            outValid <= 1'b1;
        end
        if(outValid)
            outValid <= 1'b0; 
    end
end



endmodule
