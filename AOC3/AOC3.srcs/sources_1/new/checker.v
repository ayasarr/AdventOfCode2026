`timescale 1ns / 1ps

module checker(clk,rst,loadWe,loadAddr,loadData,loadTree,loadIdx,loadXY,numTrees,treeLocXI,treeLocYI,start,countOut,done,partSW);

input clk, rst,start;
input [7:0] treeLocXI;
input [7:0] treeLocYI;
input partSW;
input loadWe, loadData;
input [14:0] loadAddr;
input loadTree;
input [10:0] loadIdx;
input [15:0] loadXY;
input [11:0] numTrees;
output done;
output reg [15:0] countOut;


reg [11:0] searchAddr;
wire [7:0] searchLocX, searchLocY;
//141x141

parameter S_IDLE = 0, S_RUN = 1, S_DONE = 2;
reg [1:0] currentState, nextState;
reg [7:0] treeLocX, treeLocY;


reg [3:0] searchValid;      // [0],[1]: in the tree RAM, [2]: at distReg, [3]: at the corner registers
reg [2:0] validCoordReg;    // validCoord, waiting 3 clocks for the map RAMs

wire searchEnd, checkDone;
assign searchEnd = searchAddr == numTrees;      // the whole list has been given
assign checkDone = searchEnd && searchValid == 0 && validCoordReg == 0;     // and the stages are empty
assign done = currentState == S_DONE | currentState == S_IDLE;

treeRAM ramSearch (.clk(clk),.loadWe(loadTree),.loadAddr(loadIdx),.loadData(loadXY),.addr(searchAddr[10:0]),.q({searchLocX,searchLocY}));

wire [8:0] corner1X, corner1Y, corner2X, corner2Y;
wire [8:0] dist,distY;
assign dist = searchLocX - treeLocX;
assign distY = searchLocY - treeLocY;

reg [8:0] distReg, distYReg;
reg [7:0] searchLocXReg, searchLocYReg;

assign corner1X = partSW ? treeLocX - distYReg : treeLocX;
assign corner1Y = partSW ? treeLocY + distReg : treeLocY + distReg;
assign corner2X = partSW ? searchLocXReg - distYReg : searchLocXReg;
assign corner2Y = partSW ? searchLocYReg + distReg : treeLocY + distReg;//searchLocY + dist;

wire validSearch;
assign validSearch = searchLocXReg > treeLocX && (partSW ? searchLocYReg >= treeLocY : searchLocYReg == treeLocY);

// register after the corners
reg [8:0] corner1XReg, corner1YReg, corner2XReg, corner2YReg;
reg validSearchReg;

wire isSquare, isTree, validCoord;
assign validCoord = corner1YReg <= 140 && corner1XReg <= 140 && corner2YReg <= 140 && corner2XReg <= 140;


wire qCorner1, qCorner2;
mapRAM ramCorner1(.clk(clk),.load(rst),.loadWe(loadWe),.loadAddr(loadAddr),.loadData(loadData),.x(corner1XReg[7:0]),.y(corner1YReg[7:0]),.q(qCorner1));
mapRAM ramCorner2(.clk(clk),.load(rst),.loadWe(loadWe),.loadAddr(loadAddr),.loadData(loadData),.x(corner2XReg[7:0]),.y(corner2YReg[7:0]),.q(qCorner2));

assign isSquare = validCoordReg[2] ? qCorner1 & qCorner2 : 1'b0;

// the registers between the assign groups
always @ (posedge clk)
begin
    distReg <= dist;
    distYReg <= distY;
    searchLocXReg <= searchLocX;
    searchLocYReg <= searchLocY;

    corner1XReg <= corner1X;
    corner1YReg <= corner1Y;
    corner2XReg <= corner2X;
    corner2YReg <= corner2Y;
    validSearchReg <= validSearch;
end

always @ (posedge clk or posedge rst)
begin
    if(rst)
    begin
        searchValid <= 0;
        validCoordReg <= 0;
    end
    else
    begin
        searchValid <= {searchValid[2:0],currentState == S_RUN & ~searchEnd};
        validCoordReg <= {validCoordReg[1:0],searchValid[3] & validSearchReg & validCoord};
    end
end

always @ (posedge clk or posedge rst)
begin 
    if(rst)
    begin
        countOut <= 1'b0;
        searchAddr <= 0;
        treeLocX <= 0;
        treeLocY <= 0;
    end
    else
    begin
        case(currentState)
            S_IDLE:
            begin
                if(start)
                begin
                    treeLocX <= treeLocXI;
                    treeLocY <= treeLocYI;
                    searchAddr <= 0;
                end
            end
            S_RUN:
            begin
                countOut <= countOut + isSquare;
                if(~searchEnd)
                    searchAddr <= searchAddr + 1;
            end
            S_DONE:
            begin
                if(start)
                begin
                    countOut <= 0;
                    searchAddr <= 0;
                    treeLocX <= treeLocXI;
                    treeLocY <= treeLocYI;
                end
            end
        endcase
    end
end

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
            if(checkDone)
                nextState = S_DONE;
            else
                nextState = S_RUN;
        end
        S_DONE:
        begin
            if(start)
                nextState = S_RUN;
            else
                nextState = S_DONE;
        end  
        default:
            nextState = S_IDLE;
    endcase
end

endmodule
