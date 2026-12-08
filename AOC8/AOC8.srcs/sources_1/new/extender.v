`timescale 1ns / 1ps

module extender(clk,rst,start,seedIn,positionIn,passFlat,done);

input clk, rst, start;
input [46:0] positionIn;
input [(8*8)-1:0] seedIn;
output [127:0] passFlat;
output done;

reg [2:0] currentState, nextState;
parameter S_IDLE = 0, S_RUN = 1, S_DONE = 2, S_DONECHAR = 3;

reg [7:0] passOut [15:0]; 

reg [46:0] charPoss;
reg [7:0] length;
reg [7:0] seed [7:0];
reg startSearch;
reg [46:0] position, charPos, targetPos;

wire [46:0] distFromSeed, j, nextDist;
wire [23:0] N;
wire NValid;
wire charDone, passDone;

integer i;

always @ (posedge clk or posedge rst)
begin
    if(rst)
    begin
        length <= 0;
        for(i=0;i<8;i=i+1)
        begin
            seed[i] <= 0;
        end
        position <= 0;
        targetPos <= 0;
        charPos <= 0;
        startSearch <= 1'b0;
    end
    
    else
    begin
        case(currentState)
            S_IDLE:
            begin
                for(i=0;i<8;i=i+1)
                begin
                    seed[i] <= seedIn[8*i+:8];
                end
                position <= positionIn;              
                charPos <= positionIn;
                targetPos <= positionIn + 15;
                if(start)
                    startSearch <= 1'b1;
                else
                    startSearch <= 1'b0;
                    
            end
            
            S_RUN:
            begin
                if(NValid)
                begin
                    charPos <= nextDist;
                    
                    startSearch <= ~charDone;
                end
                else
                    startSearch <= 1'b0;
            end
            
            S_DONECHAR:
            begin
                for(i=1;i<16;i=i+1)
                begin
                    passOut[i] <= passOut[i-1]; 
                end
                passOut[0] <= seed[charPos-1];
                position <= position + 1;               
                charPos <= position + 1;
                startSearch <= ~passDone;
            end
            
        endcase
        
    end
    
end

assign charDone = nextDist <= 8;
assign passDone = position == targetPos;
assign done = currentState == S_DONE;

genvar g;
for(g=0;g<16;g=g+1)
begin
    assign passFlat[8*g+:8] = passOut[g];
end

wire [46:0] lowerOut; //N(N-1)/2

assign distFromSeed = charPos - 8;
assign j = distFromSeed - lowerOut;
assign nextDist = (N << 1) - j;

sqrtFinder sqrtFinder(.clk(clk),.rst(rst), .start(startSearch), .qIn(distFromSeed), .NOut(N), .TOut(lowerOut), .outValid(NValid));

always @ (posedge clk or posedge rst)
begin
    if(rst)
        currentState <= S_IDLE;
    else
        currentState <= nextState;
end

always @ (*)
begin
    case(currentState)
        S_IDLE:
        begin
            if(start)
                nextState = S_RUN;
            else
                nextState = S_IDLE;
        end
        
        S_RUN:
        begin
            if(charDone & NValid)
                nextState = S_DONECHAR;
            else
                nextState = S_RUN;
        end
        
        S_DONECHAR:
        begin
            if(passDone)
                nextState = S_DONE;
            else
                nextState = S_RUN;
        end
        
        S_DONE:
        begin
            nextState = S_IDLE;
        end
        
        default:
            nextState = S_IDLE;
        
    endcase
end

endmodule
