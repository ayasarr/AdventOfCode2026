`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/02/2026 12:49:44 PM
// Design Name: 
// Module Name: programOptimizer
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


module programOptimizer(clk,rst,s_axis_tdata,s_axis_tvalid,s_axis_tready,s_axis_tlast, targetOut, targetValid);

input clk,rst;    
input [31:0] s_axis_tdata;    // the colour is in the low 3 bits
input s_axis_tvalid;   // 1 = tdata holds a program step
output reg s_axis_tready;   // 1 = Robot takes it this clock
input s_axis_tlast;    // 1 = this is the final step    
output reg [2:0] targetOut;
output reg targetValid;

reg [15:0] cR,cO,cY,cG,cB,cV;
reg parse;

wire [2:0] target;
assign target = s_axis_tdata[2:0];
parameter R=0,O=1,Y=2,G=3,B=4,V=5;

always @ (posedge clk or posedge rst)
begin
    if(rst)
    begin
        cR <= 0;
        cO <= 0;
        cY <= 0;
        cG <= 0;
        cB <= 0;
        cV <= 0;
        parse <= 0;
        targetValid <= 0;
        targetOut <= R;
    end
    else
    begin
        if(~parse)
        begin
            if(s_axis_tvalid)
            begin
                case(target)
                    R:
                        cR <= cR + 1;
                    O:
                        cO <= cO + 1;
                    Y:
                        cY <= cY + 1;
                    G:
                        cG <= cG + 1;
                    B:
                        cB <= cB + 1;
                    V:
                        cV <= cV + 1;
                endcase
            end
            if(s_axis_tvalid & s_axis_tlast)
                parse <= 1'b1;
        end
        else
        begin
            targetValid <= 1;
            if(cR > 0)
            begin
                targetOut <= R;
                cR <= cR - 1;
            end
            else if(cV > 0)
            begin
                targetOut <= V;
                cV <= cV - 1;
            end
            else if(cB > 0)
            begin
                targetOut <= B;
                cB <= cB - 1;
            end
            else if(cG > 0)
            begin
                targetOut <= G;
                cG <= cG - 1;
            end
            else if(cY > 0)
            begin
                targetOut <= Y;
                cY <= cY - 1;
            end
            else if(cO > 0)
            begin
                targetOut <= O;
                cO <= cO - 1;
            end
                     
            else
                targetValid <= 0;
        end
    end
end



endmodule
