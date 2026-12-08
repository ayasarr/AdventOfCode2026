`timescale 1ns / 1ps

module tableN(qIn,NOut,jOut);

input [10:0] qIn;
output reg [7:0] NOut;
output [10:0] jOut;

reg [10:0] lowerRange [56:0];

integer i;
initial begin
    lowerRange[0] = 0;
    for(i = 1; i < 57; i = i + 1)
    begin
        lowerRange[i] = i*(i-1) / 2;
    end
end  

reg [56:0] upperLower;

integer k;
always @ (*)
begin
    for(k = 0; k < 57; k = k+1)
    begin
        upperLower[k] = qIn > lowerRange[k];
    end
end


wire [56:0] oneHot;
assign oneHot = upperLower & ~{1'b0,upperLower[56:1]};

integer l;
always @ (*)
begin
    NOut = 0;
    for(l = 0; l < 57; l = l + 1)
        if(oneHot[l]) 
            NOut = NOut | l;
end

assign jOut = lowerRange[NOut];

endmodule


