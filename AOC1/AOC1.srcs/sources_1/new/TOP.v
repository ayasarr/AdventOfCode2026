`timescale 1ns / 1ps

module TOP(clk,rst,partSW,listIn,start,outTop3Num, done);

input clk,rst,start;
input [19829:0] listIn;
input partSW; //0: part 1, 1 part 2
output [29:0] outTop3Num; 
output done;

assign done = currentState == S_DONE;

reg [19829:0] list;
wire [9:0] firstNum;
wire [19819:0] rest;

wire done;
wire [10:0] numEqual;

assign firstNum = list[9:0];
assign rest = list[19829:10]; 

reg [1:0] currentState, nextState;
parameter S_IDLE = 0, S_LOAD = 1, S_RUN = 2, S_DONE = 3;

reg [10:0] counter;

reg [9:0] top3Num [2:0];
reg [9:0] top3Sum [2:0];

genvar i;
for(i=0;i<3;i=i+1)
begin
    assign outTop3Num[i*10+:10] = top3Num[i];
end

wire [19829:0] nextList;
EqualChecker EqualChecker(.firstNum(firstNum), .rest(rest), .numEqual(numEqual), .nextList(nextList));


assign topChange = partSW ? (top3Sum[2] > numEqual) : (top3Sum[2] < numEqual); 
assign midChange = partSW ? (top3Sum[1] > numEqual) : (top3Sum[1] < numEqual); 
assign botChange = partSW ? (top3Sum[0] > numEqual) : (top3Sum[0] < numEqual); 

always @ (posedge clk or posedge rst)
begin
    if(rst)
    begin
        list <= 0;
        counter <= 0;       
        top3Num[2] <= 0;
        top3Num[1] <= 0;
        top3Num[0] <= 0;
        top3Sum[2] <= 0;
        top3Sum[1] <= 0;
        top3Sum[0] <= 0;
    end
    
    else
    begin
        case(currentState)
            S_IDLE:
            begin
                counter <= 0;
                if(~partSW)
                begin
                    top3Num[2] <= 0;
                    top3Num[1] <= 0;
                    top3Num[0] <= 0;
                    top3Sum[2] <= 0;
                    top3Sum[1] <= 0;
                    top3Sum[0] <= 0;
                end
                else
                begin
                    top3Num[2] <= 1023;
                    top3Num[1] <= 1023;
                    top3Num[0] <= 1023;
                    top3Sum[2] <= 1023;
                    top3Sum[1] <= 1023;
                    top3Sum[0] <= 1023;                    
                end
            end
                
            S_LOAD:
                list <= listIn;
            
            S_RUN:
            begin
                counter <= counter + 1;
                if(firstNum == 0)
                    list <= nextList >> 10;
                else
                begin
                    list <= nextList >> 10;
                    
                    
                    if(topChange)
                    begin
                        top3Sum[2] <= numEqual;
                        top3Num[2] <= firstNum;
                        top3Sum[1] <= top3Sum[2];
                        top3Num[1] <= top3Num[2];
                        top3Sum[0] <= top3Sum[1];
                        top3Num[0] <= top3Num[1];
                    end
                    else if(midChange)
                    begin
                        top3Sum[1] <= numEqual;
                        top3Num[1] <= firstNum;
                        top3Sum[0] <= top3Sum[1];
                        top3Num[0] <= top3Num[1];
                    end    
                    else if(botChange)
                    begin
                        top3Sum[0] <= numEqual;
                        top3Num[0] <= firstNum;
                    end
                    
                    
                end
            end
        endcase
    end
end


///////////// FSM ////////////////////
always @ (*)
begin
    case(currentState)
    
    S_IDLE:
    begin
        if(start)
            nextState = S_LOAD;
        else
            nextState = S_IDLE;
    end
    
    S_LOAD:
        nextState = S_RUN;
    
    S_RUN:
        if(counter == 1982)
            nextState = S_DONE;
        else
            nextState = S_RUN;
            
    S_DONE:
        nextState = S_DONE;
        
    default:
        nextState = S_IDLE;
    
    endcase
end

always @ (posedge clk or posedge rst)
begin
    if(rst)
        currentState <= S_IDLE;
    else
        currentState <= nextState;
end

///////////// FSM ////////////////////


endmodule
