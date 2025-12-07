`timescale 1ns / 1ps

module frequency_divider(clk100M,clk_seg,clk_de,reset);
    input clk100M,reset;
    output reg clk_seg,clk_de;
    reg [26:0]counter;
	
	always @(posedge clk100M or negedge reset) begin
        if (!reset) counter <= 27'b0;
        else begin 
        counter <= counter + 1'b1;
        clk_seg <= counter[18];
        clk_de <= counter[19];
        end
	end
	
endmodule
