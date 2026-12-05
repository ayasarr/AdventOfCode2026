`timescale 1ns / 1ps
module top(clk,rst,loadWe,loadAddr,loadData,loadTree,loadIdx,loadXY,numTrees,partSWI,outValid,totalCount);

input clk,rst;
input loadWe, loadData;
input [14:0] loadAddr;
input loadTree;
input [10:0] loadIdx;
input [15:0] loadXY;
input [11:0] numTrees;
input partSWI;
output reg outValid;
output reg [31:0] totalCount;

genvar i;

wire [15:0] dataOut;
reg [7:0] treeLocX, treeLocY;
wire [7:0] nextTreeLocX, nextTreeLocY;
assign {nextTreeLocX,nextTreeLocY} = dataOut;

wire freeChecker;
wire [31:0] doneStat;
reg [31:0] startCheck;
reg searchDone,pop;
reg partSW;

assign freeChecker = doneStat[31] | doneStat[30] | doneStat[29] | doneStat[28] | doneStat[27] | doneStat[26] | doneStat[25] | doneStat[24] | doneStat[23] | doneStat[22] | 
doneStat[21] | doneStat[20] | doneStat[19] | doneStat[18] | doneStat[17] | doneStat[16] | doneStat[15] | doneStat[14] | doneStat[13] | doneStat[12] | doneStat[11] | doneStat[10] | doneStat[9] | doneStat[8] | doneStat[7] | doneStat[6] | 
doneStat[5] | doneStat[4] | doneStat[3] | doneStat[2] | doneStat[1] | doneStat[0];


// ramScan now answers 3 clocks after treeLocX/treeLocY are given (registers inside the RAM),
// so the location, ~full and searchDone of that clock wait 3 clocks to meet isTree
reg [47:0] scanLoc;     // the newest location in [15:0], the one isTree belongs to in [47:32]
reg [2:0] scanWrite, scanDone;

integer k;
always @ (posedge clk or posedge rst)
begin
    if(rst)
    begin
        treeLocX <= 0;
        treeLocY <= 0;
        searchDone <= 1'b0;
        partSW <= 0;
        scanLoc <= 0;
        scanWrite <= 0;
        scanDone <= 0;
    end
    else
    begin
        partSW <= partSWI;
        scanLoc <= {scanLoc[31:0],treeLocX,treeLocY};
        scanWrite <= {scanWrite[1:0],~full};
        scanDone <= {scanDone[1:0],searchDone};
        if(treeLocX < 139 & ~full)
            treeLocX <= treeLocX + 1;
        else if(treeLocY < 139 & ~full)
        begin
            treeLocX <= 0;
            treeLocY <= treeLocY + 1;
        end
        else if(treeLocX == 139 && treeLocY == 139)
            searchDone <= 1'b1;
            
    end
end

// map RAM for the scan: isTree is the map bit at (treeLocX, treeLocY) (rst = the map is loading)
wire isTree;
mapRAM ramScan(.clk(clk),.load(rst),.loadWe(loadWe),.loadAddr(loadAddr),.loadData(loadData),.x(treeLocX),.y(treeLocY),.q(isTree));

FIFO FIFO(.clk(clk),.rst(rst),.dataIn(scanLoc[47:32]),.write(scanWrite[2] & isTree),.pop(pop&~empty),.dataOut(dataOut),.full(full),.empty(empty));

wire [15:0] countOut [31:0];
for(i=0;i<32;i=i+1)
begin
    checker checker(.clk(clk),.rst(rst),.loadWe(loadWe),.loadAddr(loadAddr),.loadData(loadData),.loadTree(loadTree),.loadIdx(loadIdx),.loadXY(loadXY),.numTrees(numTrees),.treeLocXI(nextTreeLocX),.treeLocYI(nextTreeLocY),.start(startCheck[i]),.countOut(countOut[i]),.done(doneStat[i]),.partSW(partSW));
end

reg [4:0] sumCount;

always @ (posedge clk or posedge rst)
begin
    if(rst)
    begin
        totalCount <= 0;
        startCheck <= 0;
        outValid <= 1'b0;
        sumCount <= 0;
    end
    else
    begin
        startCheck <= 0;
        pop <= 0;
        
        if (scanDone[2] & empty && doneStat == 32'hFFFFFFFF)
        begin
            if(~outValid)
                totalCount <= totalCount + countOut[sumCount];
            if(sumCount < 31)
                sumCount <= sumCount + 1;
            else
                outValid <= 1'b1;
        end
        else if(empty | pop)
        begin
            startCheck <= 0;
        end
        else if(doneStat[31] & ~startCheck[31])
        begin
            startCheck[31] <= 1'b1;
            totalCount <= totalCount + countOut[31];
            pop <= 1'b1;
        end
        else if(doneStat[30] & ~startCheck[30])
        begin
            startCheck[30] <= 1'b1;
            totalCount <= totalCount + countOut[30];
            pop <= 1'b1;
        end
        else if(doneStat[29] & ~startCheck[29])
        begin
            startCheck[29] <= 1'b1;
            totalCount <= totalCount + countOut[29];
            pop <= 1'b1;
        end
        else if(doneStat[28] & ~startCheck[28])
        begin
            startCheck[28] <= 1'b1;
            totalCount <= totalCount + countOut[28];
            pop <= 1'b1;
        end
        else if(doneStat[27] & ~startCheck[27])
        begin
            startCheck[27] <= 1'b1;
            totalCount <= totalCount + countOut[27];
            pop <= 1'b1;
        end
        else if(doneStat[26] & ~startCheck[26])
        begin
            startCheck[26] <= 1'b1;
            totalCount <= totalCount + countOut[26];
            pop <= 1'b1;
        end
        else if(doneStat[25] & ~startCheck[25])
        begin
            startCheck[25] <= 1'b1;
            totalCount <= totalCount + countOut[25];
            pop <= 1'b1;
        end
        else if(doneStat[24] & ~startCheck[24])
        begin
            startCheck[24] <= 1'b1;
            totalCount <= totalCount + countOut[24];
            pop <= 1'b1;
        end
        else if(doneStat[23] & ~startCheck[23])
        begin
            startCheck[23] <= 1'b1;
            totalCount <= totalCount + countOut[23];
            pop <= 1'b1;
        end
        else if(doneStat[22] & ~startCheck[22])
        begin
            startCheck[22] <= 1'b1;
            totalCount <= totalCount + countOut[22];
            pop <= 1'b1;
        end
        else if(doneStat[21] & ~startCheck[21])
        begin
            startCheck[21] <= 1'b1;
            totalCount <= totalCount + countOut[21];
            pop <= 1'b1;
        end
        else if(doneStat[20] & ~startCheck[20])
        begin
            startCheck[20] <= 1'b1;
            totalCount <= totalCount + countOut[20];
            pop <= 1'b1;
        end
        else if(doneStat[19] & ~startCheck[19])
        begin
            startCheck[19] <= 1'b1;
            totalCount <= totalCount + countOut[19];
            pop <= 1'b1;
        end
        else if(doneStat[18] & ~startCheck[18])
        begin
            startCheck[18] <= 1'b1;
            totalCount <= totalCount + countOut[18];
            pop <= 1'b1;
        end
        else if(doneStat[17] & ~startCheck[17])
        begin
            startCheck[17] <= 1'b1;
            totalCount <= totalCount + countOut[17];
            pop <= 1'b1;
        end
        else if(doneStat[16] & ~startCheck[16])
        begin
            startCheck[16] <= 1'b1;
            totalCount <= totalCount + countOut[16];
            pop <= 1'b1;
        end
        else if(doneStat[15] & ~startCheck[15])
        begin
            startCheck[15] <= 1'b1;
            totalCount <= totalCount + countOut[15];
            pop <= 1'b1;
        end
        else if(doneStat[14]& ~startCheck[14])
        begin
            startCheck[14] <= 1'b1;
            totalCount <= totalCount + countOut[14];
            pop <= 1'b1;
        end
        else if(doneStat[13] & ~startCheck[13])
        begin
            startCheck[13] <= 1'b1;
            totalCount <= totalCount + countOut[13];
            pop <= 1'b1;
        end
        else if(doneStat[12] & ~startCheck[12])
        begin
            startCheck[12] <= 1'b1;
            totalCount <= totalCount + countOut[12];
            pop <= 1'b1;
        end
        else if(doneStat[11] & ~startCheck[11])
        begin
            startCheck[11] <= 1'b1;
            totalCount <= totalCount + countOut[11];
            pop <= 1'b1;
        end
        else if(doneStat[10] & ~startCheck[10])
        begin
            startCheck[10] <= 1'b1;
            totalCount <= totalCount + countOut[10];
            pop <= 1'b1;
        end
        else if(doneStat[9] & ~startCheck[9])
        begin
            startCheck[9] <= 1'b1;
            totalCount <= totalCount + countOut[9];
            pop <= 1'b1;
        end
        else if(doneStat[8] & ~startCheck[8])
        begin
            startCheck[8] <= 1'b1;
            totalCount <= totalCount + countOut[8];
            pop <= 1'b1;
        end
        else if(doneStat[7] & ~startCheck[7])
        begin
            startCheck[7] <= 1'b1;
            totalCount <= totalCount + countOut[7];
            pop <= 1'b1;
        end
        else if(doneStat[6] & ~startCheck[6])
        begin
            startCheck[6] <= 1'b1;
            totalCount <= totalCount + countOut[6];
            pop <= 1'b1;
        end
        else if(doneStat[5] & ~startCheck[5])
        begin
            startCheck[5] <= 1'b1;
            totalCount <= totalCount + countOut[5];
            pop <= 1'b1;
        end
        else if(doneStat[4] & ~startCheck[4])
        begin
            startCheck[4] <= 1'b1;
            totalCount <= totalCount + countOut[4];
            pop <= 1'b1;
        end
        else if(doneStat[3] & ~startCheck[3])
        begin
            startCheck[3] <= 1'b1;
            totalCount <= totalCount + countOut[3];
            pop <= 1'b1;
        end
        else if(doneStat[2] & ~startCheck[2])
        begin
            startCheck[2] <= 1'b1;
            totalCount <= totalCount + countOut[2];
            pop <= 1'b1;
        end
        else if(doneStat[1] & ~startCheck[1])
        begin
            startCheck[1] <= 1'b1;
            totalCount <= totalCount + countOut[1];
            pop <= 1'b1;
        end
        else if(doneStat[0] & ~startCheck[0])
        begin
            startCheck[0] <= 1'b1;
            totalCount <= totalCount + countOut[0];
            pop <= 1'b1;
        end
    end
end

endmodule
