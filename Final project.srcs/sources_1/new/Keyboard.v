`timescale 1ns / 1ps
module Keyboard(clk_in,rst_n_in,key_clk,key_data,Key_A,Key_S,Key_D);

input	clk_in,rst_n_in,key_clk,key_data;			
reg	key_state;
output reg Key_A,Key_S,Key_D;			
		
reg		key_clk_r0 = 1'b1,key_clk_r1 = 1'b1; 
reg		key_data_r0 = 1'b1,key_data_r1 = 1'b1;
always @ (posedge clk_in or negedge rst_n_in) begin
	if(!rst_n_in) begin
		key_clk_r0 <= 1'b1;
		key_clk_r1 <= 1'b1;
		key_data_r0 <= 1'b1;
		key_data_r1 <= 1'b1;
	end else begin
		key_clk_r0 <= key_clk;
		key_clk_r1 <= key_clk_r0;
		key_data_r0 <= key_data;
		key_data_r1 <= key_data_r0;
	end
end

wire	key_clk_neg = key_clk_r1 & (~key_clk_r0); 
reg				[3:0]	cnt; 
reg				[7:0]	temp_data;

always @ (posedge clk_in or negedge rst_n_in) begin
	if(!rst_n_in) begin
		cnt <= 4'd0;
		temp_data <= 8'd0;
	end else if(key_clk_neg) begin 
		if(cnt >= 4'd10) cnt <= 4'd0;
		else cnt <= cnt + 1'b1;
		case (cnt)
			4'd0: ;	
			4'd1: temp_data[0] <= key_data_r1;  
			4'd2: temp_data[1] <= key_data_r1;  
			4'd3: temp_data[2] <= key_data_r1;  
			4'd4: temp_data[3] <= key_data_r1;  
			4'd5: temp_data[4] <= key_data_r1;  
			4'd6: temp_data[5] <= key_data_r1;  
			4'd7: temp_data[6] <= key_data_r1;  
			4'd8: temp_data[7] <= key_data_r1;  
			4'd9: ;	
			4'd10:;	
			default: ;
		endcase
	end
end
 
reg						key_break = 1'b0;   
reg				[7:0]	key_byte = 1'b0;

always @ (posedge clk_in or negedge rst_n_in) begin 
	if(!rst_n_in) begin
		key_break <= 1'b0;
		key_state <= 1'b0;
		key_byte <= 1'b0;
	end else if(cnt==4'd10 && key_clk_neg) begin 
		if(temp_data == 8'hf0) key_break <= 1'b1;	
		else if(!key_break) begin 	
			key_state <= 1'b1;
			key_byte <= temp_data; 
		end else begin	
			key_state <= 1'b0;
			key_break <= 1'b0;
		end
	end
end

always @ (key_byte,key_state) begin
	if(key_byte == 8'h1c && key_state) begin Key_A = 1; Key_S = 0;Key_D = 0;end //A
	else if(key_byte == 8'h1b && key_state) begin Key_A = 0; Key_S = 1;Key_D = 0;end //S
	else if(key_byte == 8'h23 && key_state) begin Key_A = 0; Key_S = 0;Key_D = 1;end //D
	else begin Key_A = 0; Key_S = 0;Key_D = 0;end
end                                                          
endmodule