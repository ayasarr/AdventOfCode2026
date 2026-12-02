`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/02/2026 12:04:27 PM
// Design Name: 
// Module Name: Robot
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


module Robot(clk,rst,s_axis_tdata,s_axis_tvalid,s_axis_tready,s_axis_tlast,totalDist,partSW,optIn,optValid);
    
input [31:0] s_axis_tdata;    // the colour is in the low 3 bits
input s_axis_tvalid;   // 1 = tdata holds a program step
output reg s_axis_tready;   // 1 = Robot takes it this clock
input s_axis_tlast;    // 1 = this is the final step    
input partSW,optValid;
input [2:0] optIn;
    
input clk,rst;
wire [2:0] targetLoc;
output reg [15:0] totalDist;

assign targetLoc = partSW ? optIn : s_axis_tdata[2:0];

parameter R=0,O=1,Y=2,G=3,B=4,V=5;

wire [2:0] distance;
reg [2:0] currentLoc;

DistanceLUT DistanceLUT(.currentLoc(currentLoc),.targetLoc(targetLoc),.distance(distance));

always @ (posedge clk or posedge rst)
begin
    if(rst)
    begin
        totalDist <= 0;
        currentLoc <= R;
        s_axis_tready <= 1'b1;
    end
    else
    begin
        s_axis_tready <= 1'b1;
        if((~partSW & s_axis_tvalid) || (partSW & optValid))
        begin
            totalDist <= totalDist + distance;
            currentLoc <= targetLoc;
        end
    end
end

endmodule
