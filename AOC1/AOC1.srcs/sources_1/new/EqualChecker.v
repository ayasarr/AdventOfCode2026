`timescale 1ns / 1ps

module EqualChecker(firstNum,rest, numEqual, nextList);

input [9:0] firstNum;
input [19819:0] rest;
output reg [10:0] numEqual;
output [19829:0] nextList;

wire [9:0] restNum [1981:0];
wire [1981:0] equalFlag;

reg [9:0] nextListWire [1982:0];

//Divide the input into numbers (wires) of 10 bits
genvar i;
for (i = 0; i < 1982; i=i+1)
begin
    assign restNum[i] = rest[i*10+:10];
end

//Check if the firstNum on the list is the same with others
for (i = 0; i < 1982; i=i+1)
begin
    assign equalFlag[i] = (restNum[i] == firstNum);
end

//Sum up how many of them are the same
integer k;
always @ (*)
begin
    numEqual = 0;
    for(k=0;k<1982;k=k+1)
    begin
        numEqual = numEqual + equalFlag[k];
    end
end

//Generate the next list
always @ (*)
begin
    nextListWire[0] = 0;
    for(k=0;k<1982;k=k+1)
    begin
        if(restNum[k] == firstNum)
            nextListWire[k+1] = 0;
        else
            nextListWire[k+1] = restNum[k]; 
    end
 end
 
 //Flatten next list
for (i = 0; i < 1983; i=i+1)
begin
    assign nextList[i*10+:10] = nextListWire[i];
end

endmodule
