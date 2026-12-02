`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/02/2026 11:54:40 AM
// Design Name: 
// Module Name: DistanceLUT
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


module DistanceLUT(currentLoc,targetLoc,distance);

input [2:0] currentLoc, targetLoc;
output [2:0] distance;

assign distance = (targetLoc > currentLoc) ? targetLoc - currentLoc : 
                  (targetLoc == currentLoc) ? 6 :
                  (6 - currentLoc) + targetLoc;

endmodule
