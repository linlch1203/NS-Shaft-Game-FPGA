`timescale 1ns / 1ps

module debounce(clk100M,de,get,reset);

    input clk100M,de,reset;
    output reg get;
    reg [23:0]counterd;
    
    always @(posedge clk100M or negedge reset) begin
        if(!reset)begin
            counterd<=0;
            get<=0;
        end
        else begin
            if(de==1)begin
                if(counterd==5000000)begin
                    counterd<=counterd+1;
                    get<=1;
                end
                else if(counterd==5000001)begin
                    counterd<=5000001;
                    get<=0;
                end
                else begin
                    counterd<=counterd+1;
                    get<=0;
                end
            end
            else begin
                counterd<=0;
                get<=0;
            end
        end
    end
    
endmodule
