`timescale 1ns / 1ps

module frequency_divider(clk100M,clk_seg,clk_de,reset,clk_led,clk_easy,clk_drop);
    input clk100M,reset;
    output reg clk_seg,clk_de,clk_led,clk_easy,clk_drop;
    reg [27:0]counter;
	
	always @(posedge clk100M or negedge reset) begin
        if (!reset) counter <= 28'b0;
        else begin 
        counter <= counter + 1'b1;
        clk_seg <= counter[18];
        clk_de <= counter[19];
        clk_led <= counter[23];
        clk_easy <= counter[26];
        clk_drop <= counter[25];
        end
	end
	
endmodule
