`timescale 1ns / 1ps

module sqrtFinder(clk,rst, start, qIn, NOut, TOut, outValid);

input clk, rst, start;
input [46:0] qIn;
output reg [23:0] NOut;
output reg [46:0] TOut;
output outValid;

reg [7:0] counter;

reg state;
reg [46:0] C [23:0]; 

integer i;
initial begin
    C[0] = 0;
    for(i = 1; i < 24; i = i + 1)
    begin
        C[i] = (47'd1 << (2*i-1)) - (47'd1 << (i-1));
    end
end

wire [4:0] bitPos;
assign bitPos = 23 - counter;
assign outValid = state && counter == 24;

//This little (not so) trick allows us to calculate N(N-1)/2 without multiplication
//Check your notes for the arithmetics
wire [46:0] TTrial;
assign TTrial = TOut + (NOut << bitPos) + C[bitPos];

always @ (posedge clk or posedge rst)
begin
    if(rst)
        state <= 0;
    else
    begin
        if(outValid)
            state <= 1'b0;
        else if(start)
            state <= 1'b1; 
    end
end

always @ (posedge clk or posedge rst)
begin
    if(rst)
    begin
        counter <= 0;
        TOut <= 0;
        NOut <= 0;
    end
    else
    begin
        if(state)
        begin
            if(~outValid)
            begin
                counter <= counter + 1;
                if(TTrial < qIn)
                begin
                    NOut[bitPos] <= 1'b1;
                    TOut <= TTrial;
                end
            end
        end
        else if(start)
        begin
            counter <= 0;
            TOut <= 0;
            NOut <= 0;
        end
    end
end

endmodule