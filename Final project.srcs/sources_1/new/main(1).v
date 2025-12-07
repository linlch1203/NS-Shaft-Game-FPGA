`timescale 1ns / 1ps

module main(clk,rst,hsync,vsync,vga_r,vga_g,vga_b,s0,s2,s3,right_en,right_seg,left_en,left_seg,switch,Led);
input clk,rst,s0,s2,s3,switch;
output hsync,vsync;
output [3:0]vga_r, vga_g, vga_b;
output reg [3:0]right_en,left_en;
output reg [7:0]right_seg,left_seg;
output reg [15:0]Led;

wire ctrlclk;
wire valid;
wire [9:0]h_cnt,v_cnt;
wire  [11:0]rom_dout_upspike,rom_dout_twospike,rom_dout_threespike,rom_dout_fourspike;
wire  [11:0]rom_dout_twospike1,rom_dout_threespike1,rom_dout_fourspike1;
wire  [11:0]rom_dout_twostair,rom_dout_threestair,rom_dout_fourstair;
wire  [11:0]rom_dout_player;
wire upspike_area,twospike_area,threespike_area,fourspike_area;
wire twostair_area,threestair_area,fourstair_area;
wire twospike_area1,threespike_area1,fourspike_area1;
wire twostair_area1,threestair_area1,fourstair_area1;
wire twostair_area2;
wire player_area;
wire de_s0,de_s2,de_s3;
wire clk_seg,clk_de;

reg  [11:0]vga_data;
reg  [1:0]ns,cs,counter_seg;
reg  [14:0]rom_addr_upspike,rom_addr_twospike,rom_addr_threespike,rom_addr_fourspike;
reg  [14:0]rom_addr_twospike1,rom_addr_threespike1,rom_addr_fourspike1;
reg  [14:0]rom_addr_twostair,rom_addr_threestair,rom_addr_fourstair;
reg  [14:0]rom_addr_player;
reg  [9:0]upspike_x=10'd5,upspike_y=10'd0;

reg  [9:0]twospike_x,twospike_y;
reg  [9:0]threespike_x,threespike_y;
reg  [9:0]fourspike_x,fourspike_y;
reg  [9:0]twostair_x,twostair_y;
reg  [9:0]threestair_x,threestair_y;
reg  [9:0]fourstair_x,fourstair_y;
reg  [9:0]player_x,player_y;

reg  [9:0]twospike_x1,twospike_y1;
reg  [9:0]threespike_x1,threespike_y1;
reg  [9:0]fourspike_x1,fourspike_y1;
reg  [9:0]twostair_x1,twostair_y1;
reg  [9:0]threestair_x1,threestair_y1;
reg  [9:0]fourstair_x1,fourstair_y1;
reg  [9:0]twostair_x2,twostair_y2;

reg  [9:0]score;
reg  [2:0]life;
reg  [4:0]counter_easy;
reg  onstair;
reg clk_difficulty; 
reg clk_stair;
reg [1:0]clk_drop2;
reg [3:0]score1,score2,score3;
wire [7:0]Score1,Score2,Score3;
wire [7:0]mode;

parameter [9:0]upspike_length = 10'd310; 
parameter [9:0]upspike_height = 10'd60;
parameter [9:0]twospike_length = 10'd80; 
parameter [9:0]twospike_height = 10'd60;
parameter [9:0]threespike_length = 10'd120; 
parameter [9:0]threespike_height = 10'd60;
parameter [9:0]fourspike_length = 10'd160; 
parameter [9:0]fourspike_height = 10'd60;
parameter [9:0]fourstair_length = 10'd160; 
parameter [9:0]fourstair_height = 10'd10;
parameter [9:0]threestair_length = 10'd120; 
parameter [9:0]threestair_height = 10'd10;
parameter [9:0]twostair_length = 10'd80; 
parameter [9:0]twostair_height = 10'd10;
parameter [9:0]player_length = 10'd30; 
parameter [9:0]player_height = 10'd50;
parameter stop=2'b00,playing=2'b01,win=2'b10,dead=2'b11;

frequency_divider(.clk100M(clk),.clk_seg(clk_seg),.clk_de(clk_de),.reset(rst));
dsm_25M u0(.clk_in1(clk),.clk_out1(ctrlclk),.resetn(rst));
upspike_rom u1(.clka(ctrlclk),.addra(rom_addr_upspike),.douta(rom_dout_upspike));
twospike_rom u2(.clka(ctrlclk),.addra(rom_addr_twospike),.douta(rom_dout_twospike));
threespike_rom u3(.clka(ctrlclk),.addra(rom_addr_threespike),.douta(rom_dout_threespike));
fourspike_rom u4(.clka(ctrlclk),.addra(rom_addr_fourspike),.douta(rom_dout_fourspike));
twospike_rom1 u10(.clka(ctrlclk),.addra(rom_addr_twospike1),.douta(rom_dout_twospike1));
threespike_rom1 u11(.clka(ctrlclk),.addra(rom_addr_threespike1),.douta(rom_dout_threespike1));
fourspike_rom1 u12(.clka(ctrlclk),.addra(rom_addr_fourspike1),.douta(rom_dout_fourspike1));
twostair_rom u5(.clka(ctrlclk),.addra(rom_addr_twostair),.douta(rom_dout_twostair));
threestair_rom u6(.clka(ctrlclk),.addra(rom_addr_threestair),.douta(rom_dout_threestair));
fourstair_rom u7(.clka(ctrlclk),.addra(rom_addr_fourstair),.douta(rom_dout_fourstair));
player_rom u8(.clka(ctrlclk),.addra(rom_addr_player),.douta(rom_dout_player));
SyncGeneration u9(.pclk(ctrlclk),.reset(rst),.hSync(hsync),.vSync(vsync),.dataValid(valid),.hDataCnt(h_cnt),.vDataCnt(v_cnt));
debounce de1(clk,s2,de_s2,rst);
debounce de0(clk,s0,de_s0,rst);
debounce de3(clk,s3,de_s3,rst);
segment sg1(score1,Score1);
segment sg2(score2,Score2);
segment sg3(score3,Score3);
segment sg4(switch,mode);

reg clk_easy,clk_drop,clk_led;
assign {vga_r,vga_g,vga_b} = vga_data;
assign upspike_area = ((v_cnt >= upspike_y) & (v_cnt <= upspike_y + upspike_height - 1) & (h_cnt >= upspike_x) & (h_cnt <= upspike_x + upspike_length - 1)) ? 1'b1 : 1'b0;
assign twospike_area = ((v_cnt >= twospike_y) & (v_cnt <= twospike_y + twospike_height - 1) & (h_cnt >= twospike_x) & (h_cnt <= twospike_x + twospike_length - 1)) ? 1'b1 : 1'b0;
assign threespike_area = ((v_cnt >= threespike_y) & (v_cnt <= threespike_y + threespike_height - 1) & (h_cnt >= threespike_x) & (h_cnt <= threespike_x + threespike_length - 1)) ? 1'b1 : 1'b0;
assign fourspike_area = ((v_cnt >= fourspike_y) & (v_cnt <= fourspike_y + fourspike_height - 1) & (h_cnt >= fourspike_x) & (h_cnt <= fourspike_x + fourspike_length - 1)) ? 1'b1 : 1'b0;
assign twostair_area = ((v_cnt >= twostair_y) & (v_cnt <= twostair_y + twostair_height - 1) & (h_cnt >= twostair_x) & (h_cnt <= twostair_x + twostair_length - 1)) ? 1'b1 : 1'b0;
assign threestair_area = ((v_cnt >= threestair_y) & (v_cnt <= threestair_y + threestair_height - 1) & (h_cnt >= threestair_x) & (h_cnt <= threestair_x + threestair_length - 1)) ? 1'b1 : 1'b0;
assign fourstair_area = ((v_cnt >= fourstair_y) & (v_cnt <= fourstair_y + fourstair_height - 1) & (h_cnt >= fourstair_x) & (h_cnt <= fourstair_x + fourstair_length - 1)) ? 1'b1 : 1'b0;
assign player_area = ((v_cnt >= player_y) & (v_cnt <= player_y + player_height - 1) & (h_cnt >= player_x) & (h_cnt <= player_x + player_length - 1)) ? 1'b1 : 1'b0;

assign twospike_area1 = ((v_cnt >= twospike_y1) & (v_cnt <= twospike_y1 + twospike_height - 1) & (h_cnt >= twospike_x1) & (h_cnt <= twospike_x1 + twospike_length - 1)) ? 1'b1 : 1'b0;
assign threespike_area1 = ((v_cnt >= threespike_y1) & (v_cnt <= threespike_y1 + threespike_height - 1) & (h_cnt >= threespike_x1) & (h_cnt <= threespike_x1 + threespike_length - 1)) ? 1'b1 : 1'b0;
assign fourspike_area1 = ((v_cnt >= fourspike_y1) & (v_cnt <= fourspike_y1 + fourspike_height - 1) & (h_cnt >= fourspike_x1) & (h_cnt <= fourspike_x1 + fourspike_length - 1)) ? 1'b1 : 1'b0;
assign twostair_area1 = ((v_cnt >= twostair_y1) & (v_cnt <= twostair_y1 + twostair_height - 1) & (h_cnt >= twostair_x1) & (h_cnt <= twostair_x1 + twostair_length - 1)) ? 1'b1 : 1'b0;
assign threestair_area1 = ((v_cnt >= threestair_y1) & (v_cnt <= threestair_y1 + threestair_height - 1) & (h_cnt >= threestair_x1) & (h_cnt <= threestair_x1 + threestair_length - 1)) ? 1'b1 : 1'b0;
assign fourstair_area1 = ((v_cnt >= fourstair_y1) & (v_cnt <= fourstair_y1 + fourstair_height - 1) & (h_cnt >= fourstair_x1) & (h_cnt <= fourstair_x1 + fourstair_length - 1)) ? 1'b1 : 1'b0;

assign twostair_area2 = ((v_cnt >= twostair_y2) & (v_cnt <= twostair_y2 + twostair_height - 1) & (h_cnt >= twostair_x2) & (h_cnt <= twostair_x2 + twostair_length - 1)) ? 1'b1 : 1'b0;

reg [3:0]cnt_led;
reg [3:0]cnt_life_3;
reg [3:0]cnt_life_2;
reg [3:0]cnt_life_1;
reg [3:0]cnt_win;

always @(posedge clk_led or negedge rst) begin
    if(!rst) begin cnt_led <= 4'd0; cnt_life_3 <= 4'd0; cnt_life_2 <= 4'd0; cnt_life_1 <= 4'd0; cnt_win <= 4'd0;end
    else begin
        if(cs == dead) cnt_led <= cnt_led + 1'b1;
        else cnt_led <= cnt_led;
        if(life == 3'd3)  cnt_life_3 <=  cnt_life_3 + 1;
        else cnt_life_3 <=  cnt_life_3;
        if(life == 3'd2)  cnt_life_2 <=  cnt_life_2 + 1;
        else cnt_life_2 <=  cnt_life_2;
        if(life == 3'd1)  cnt_life_1 <=  cnt_life_1 + 1;
        else cnt_life_1 <=  cnt_life_1;
        if(cs == win) cnt_win <= cnt_win + 1;
        else cnt_win <= cnt_win;
    end
end
always @(*)begin   
    if(cs == playing) begin
        if(life == 3'd3) begin
            if(cnt_life_3 == 4'd0) Led = 16'b0;
            else if(cnt_life_3 == 4'd1) Led = 16'b1111111111111111;
            else Led = 16'b0;
        end
        else if(life == 3'd2) begin
            if(cnt_life_2 == 4'd0) Led = 16'b0;
            else if(cnt_life_2 == 4'd1) Led = 16'b1111111111111111;
            else Led = 16'b0;
        end
        else if(life == 3'd1) begin
            if(cnt_life_1 == 4'd0) Led = 16'b0;
            else if(cnt_life_1 == 4'd1) Led = 16'b1111111111111111;
            else Led = 16'b0;       
        end
        else Led = 16'b0;
    end
    else if(cs == dead) begin 
        if(cnt_led == 4'd0) Led = 16'b0;
        else if(cnt_led == 4'd1) Led = 16'b1111111111111111;
        else if(cnt_led == 4'd2) Led = 16'b0;
        else if(cnt_led == 4'd3) Led = 16'b1111111111111111;
        else if(cnt_led == 4'd4) Led = 16'b0;
        else if(cnt_led == 4'd5) Led = 16'b1111111111111111;
        else Led = 16'b0;
    end
    else if(cs == win) begin
        if(cnt_win == 4'd0) Led = 16'b0;
        else if(cnt_win == 4'd1) Led = 16'b1000000110000001;
        else if(cnt_win == 4'd2) Led = 16'b0100001001000010;
        else if(cnt_win == 4'd3) Led = 16'b0010010000100100;
        else if(cnt_win == 4'd4) Led = 16'b0001100000011000;
        else if(cnt_win == 4'd5) Led = 16'b1000000110000001;
        else if(cnt_win == 4'd6) Led = 16'b0100001001000010;
        else if(cnt_win == 4'd7) Led = 16'b0010010000100100;
        else if(cnt_win == 4'd8) Led = 16'b0001100000011000;
        else Led = 16'b0;
    end 
    else Led = 16'b0;
end

 always @(posedge clk or negedge rst) begin
       if (!rst) cs <= stop;
       else cs <= ns;
end

always @(posedge clk_led or negedge rst) begin
       if (!rst) clk_drop2 <= 0;
       else if (clk_drop2 == 2'b11) clk_drop2 <= 0;
       else clk_drop2 <= clk_drop2 + 1;
end

always @(posedge clk_seg or negedge rst) begin
       if (!rst) counter_seg <= 0;
       else if (counter_seg == 2'b11) counter_seg <= 0;
       else counter_seg <= counter_seg + 1;
end

always @(*)begin
    if(switch == 1'b1)begin
        clk_difficulty <= clk_drop;
        clk_stair <= clk_drop2[1];
    end
    else begin
        clk_difficulty <= clk_easy;
        clk_stair <= clk_drop;
    end
end

always @(posedge clk_stair or negedge rst) begin
       if (!rst) counter_easy <= 1;
       else if (counter_easy == 5'b01111) counter_easy <= 1;
       else if(cs == playing)counter_easy <= counter_easy + 1;
end

always @(posedge clk_easy or negedge rst)begin
    if(!rst)score <= 0;
    else if(cs == playing)score <= score + 20;
end

always @(*)begin
    score1 = score/100;
    score2 = score/10 - (score/100)*10;
    score3 = score - (score/10)*10;
end

always @(posedge clk_led or negedge rst) begin
       if (!rst) clk_drop2 <= 0;
       else if (clk_drop2 == 2'b11) clk_drop2 <= 0;
       else clk_drop2 <= clk_drop2 + 1;
end

always @(posedge clk)
    case(switch)
    1'b0:begin
        case(counter_seg)
        2'b00:begin
            left_en <= 4'b1000;
            left_seg <= 8'b01111110;
        end
        2'b01:begin
            left_en <= 4'b0100;
            if(Score1 == 8'b01111110)left_seg <= 8'b00000000;
            else left_seg <= Score1;
        end
        2'b10:begin
            left_en <= 4'b0010;
            if(Score1 == 8'b01111110 && Score2 == 8'b01111110)left_seg <= 8'b00000000;
            else left_seg <= Score2;
        end
        2'b11:begin
            left_en <= 4'b0001;
            left_seg <= Score3;
        end
        endcase
    end
    1'b1:begin
        case(counter_seg)
        2'b00:begin
            left_en <= 4'b1000;
            left_seg <= 8'b00110000;
        end
        2'b01:begin
            left_en <= 4'b0100;
            if(Score1 == 8'b01111110)left_seg <= 8'b00000000;
            else left_seg <= Score1;        
        end
        2'b10:begin
            left_en <= 4'b0010;
            if(Score1 == 8'b01111110 && Score2 == 8'b01111110)left_seg <= 8'b00000000;
            else left_seg <= Score2;
        end
        2'b11:begin
            left_en <= 4'b0001;
            left_seg <= Score3;
        end
        endcase
    end
    endcase
    
always @(posedge clk)
    case(life)
    3'b001:begin
        case(counter_seg)
        2'b00:begin
            right_en <= 4'b1000;
            right_seg <= 8'b00000000;
        end
        2'b01:begin
            right_en <= 4'b0100;
            right_seg <= 8'b00000000;
        end
        2'b10:begin
            right_en <= 4'b0010;
            right_seg <= 8'b00000000;
        end
        2'b11:begin
            right_en <= 4'b0001;
            right_seg <= 8'b01111110;
        end
        endcase
    end
    3'b010:begin
        case(counter_seg)
        2'b00:begin
            right_en <= 4'b1000;
            right_seg <= 8'b00000000;
        end
        2'b01:begin
            right_en <= 4'b0100;
            right_seg <= 8'b00000000;
        end
        2'b10:begin
            right_en <= 4'b0010;
            right_seg <= 8'b01111110;
        end
        2'b11:begin
            right_en <= 4'b0001;
            right_seg <= 8'b01111110;
        end
        endcase
    end
    3'b011:begin
        case(counter_seg)
        2'b00:begin
            right_en <= 4'b1000;
            right_seg <= 8'b00000000;
        end
        2'b01:begin
            right_en <= 4'b0100;
            right_seg <= 8'b01111110;
        end
        2'b10:begin
            right_en <= 4'b0010;
            right_seg <= 8'b01111110;
        end
        2'b11:begin
            right_en <= 4'b0001;
            right_seg <= 8'b01111110;
        end
        endcase
    end
    3'b100:begin
        case(counter_seg)
        2'b00:begin
            right_en <= 4'b1000;
            right_seg <= 8'b01111110;
        end
        2'b01:begin
            right_en <= 4'b0100;
            right_seg <= 8'b01111110;
        end
        2'b10:begin
            right_en <= 4'b0010;
            right_seg <= 8'b01111110;
        end
        2'b11:begin
            right_en <= 4'b0001;
            right_seg <= 8'b01111110;
        end
        endcase
    end
    default:begin
        case(counter_seg)
        2'b00:begin
            right_en <= 4'b1000;
            right_seg <= 8'b00000000;
        end
        2'b01:begin
            right_en <= 4'b0100;
            right_seg <= 8'b00000000;
        end
        2'b10:begin
            right_en <= 4'b0010;
            right_seg <= 8'b00000000;
        end
        2'b11:begin
            right_en <= 4'b0001;
            right_seg <= 8'b00000000;
        end
        endcase
    end
    endcase

always @(*)begin
        case(cs)
        stop:begin
            if (de_s2 == 1)ns=playing;
            else ns=stop;
        end
        playing:begin
            if(score >= 200)ns = win;
            else if(life == 0)ns = dead;
            else ns = playing;
        end
        win:ns=win;
        dead:ns=dead;
        endcase
    end

always @(posedge ctrlclk or negedge rst)
begin
    if(!rst) begin
        rom_addr_upspike <= 15'd0;
        rom_addr_twospike <= 15'd0;
        rom_addr_threespike <= 15'd0;
        rom_addr_fourspike <= 15'd0;
        rom_addr_twospike1 <= 15'd0;
        rom_addr_threespike1 <= 15'd0;
        rom_addr_fourspike1 <= 15'd0;
        rom_addr_twostair <= 15'd0;
        rom_addr_threestair <= 15'd0;
        rom_addr_fourstair <= 15'd0;
        rom_addr_player <= 15'd0;
        vga_data <= 12'd0;
    end
    else begin
       if(valid == 1'b1) begin
            if(h_cnt <= 10'd4 || (h_cnt >= 10'd315 && h_cnt <= 10'd319)) vga_data <= 12'h000;     
            else if(upspike_area == 1'b1) begin
                if(player_area == 1'b1)begin
                    rom_addr_upspike <= rom_addr_upspike + 15'd1;
                    rom_addr_player <= rom_addr_player + 15'd1;
                    vga_data <= rom_dout_player; 
                end
                else begin
                    rom_addr_upspike <= rom_addr_upspike + 15'd1;
                    vga_data <= rom_dout_upspike;
                end
            end
            else if(twospike_area == 1'b1)begin
                if(player_area == 1'b1)begin
                    rom_addr_twospike <= rom_addr_twospike + 15'd1;
                    rom_addr_player <= rom_addr_player + 15'd1;
                    vga_data <= rom_dout_player; 
                end
                else begin
                    rom_addr_twospike <= rom_addr_twospike + 15'd1;
                    vga_data <= rom_dout_twospike;
                end
            end
            else if(threespike_area == 1'b1) begin
                if(player_area == 1'b1)begin
                    rom_addr_threespike <= rom_addr_threespike + 15'd1;
                    rom_addr_player <= rom_addr_player + 15'd1;
                    vga_data <= rom_dout_player; 
                end
                else begin
                    rom_addr_threespike <= rom_addr_threespike + 15'd1;
                    vga_data <= rom_dout_threespike;
                end
            end
            else if(fourspike_area == 1'b1) begin
                if(player_area == 1'b1)begin
                    rom_addr_fourspike <= rom_addr_fourspike + 15'd1;
                    rom_addr_player <= rom_addr_player + 15'd1;
                    vga_data <= rom_dout_player; 
                end
                else begin
                    rom_addr_fourspike <= rom_addr_fourspike + 15'd1;
                    vga_data <= rom_dout_fourspike;
                end
            end
            else if(twospike_area1 == 1'b1)begin
                if(player_area == 1'b1)begin
                    rom_addr_twospike1 <= rom_addr_twospike1 + 15'd1;
                    rom_addr_player <= rom_addr_player + 15'd1;
                    vga_data <= rom_dout_player; 
                end
                else begin
                    rom_addr_twospike1 <= rom_addr_twospike1 + 15'd1;
                    vga_data <= rom_dout_twospike1;
                end
            end
            else if(threespike_area1 == 1'b1) begin
                if(player_area == 1'b1)begin
                    rom_addr_threespike1 <= rom_addr_threespike1 + 15'd1;
                    rom_addr_player <= rom_addr_player + 15'd1;
                    vga_data <= rom_dout_player; 
                end
                else begin
                    rom_addr_threespike1 <= rom_addr_threespike1 + 15'd1;
                    vga_data <= rom_dout_threespike1;
                end
            end
            else if(fourspike_area1 == 1'b1) begin
                if(player_area == 1'b1)begin
                    rom_addr_fourspike1 <= rom_addr_fourspike1 + 15'd1;
                    rom_addr_player <= rom_addr_player + 15'd1;
                    vga_data <= rom_dout_player; 
                end
                else begin
                    rom_addr_fourspike1 <= rom_addr_fourspike1 + 15'd1;
                    vga_data <= rom_dout_fourspike1;
                end
            end
            else if(twostair_area == 1'b1 || twostair_area1 == 1'b1 || twostair_area2 == 1'b1) begin
                rom_addr_twostair <= rom_addr_twostair + 15'd1;
                vga_data <= rom_dout_twostair;
            end
            else if(threestair_area == 1'b1 || threestair_area1 == 1'b1) begin
                rom_addr_threestair <= rom_addr_threestair + 15'd1;
                vga_data <= rom_dout_threestair;
            end
            else if(fourstair_area == 1'b1 || fourstair_area1 == 1'b1) begin
                rom_addr_fourstair <= rom_addr_fourstair + 15'd1;
                vga_data <= rom_dout_fourstair;
            end
            else if(player_area == 1'b1) begin
                rom_addr_player <= rom_addr_player + 15'd1;
                vga_data <= rom_dout_player;
            end
            else begin
                rom_addr_upspike <= rom_addr_upspike;
                rom_addr_twospike <= rom_addr_twospike;
                rom_addr_threespike <= rom_addr_threespike;
                rom_addr_fourspike <= rom_addr_fourspike;
                rom_addr_twospike1 <= rom_addr_twospike1;
                rom_addr_threespike1 <= rom_addr_threespike1;
                rom_addr_fourspike1 <= rom_addr_fourspike1;
                rom_addr_twostair <= rom_addr_twostair;
                rom_addr_threestair <= rom_addr_threestair;
                rom_addr_fourstair <= rom_addr_fourstair;
                rom_addr_player <= rom_addr_player;
                vga_data <= 12'hfff;
            end
        end
        else begin
            vga_data <= 12'h000;
            if(v_cnt == 0) begin
                rom_addr_upspike <= 15'd0;
                rom_addr_twospike <= 15'd0;
                rom_addr_threespike <= 15'd0;
                rom_addr_fourspike <= 15'd0;
                rom_addr_twospike1 <= 15'd0;
                rom_addr_threespike1 <= 15'd0;
                rom_addr_fourspike1 <= 15'd0;
                rom_addr_twostair <= 15'd0;
                rom_addr_threestair <= 15'd0;
                rom_addr_fourstair <= 15'd0;
                rom_addr_player <= 15'd0;
            end
            else begin
                rom_addr_upspike <= rom_addr_upspike;
                rom_addr_twospike <= rom_addr_twospike;
                rom_addr_threespike <= rom_addr_threespike;
                rom_addr_fourspike <= rom_addr_fourspike;
                rom_addr_twospike1 <= rom_addr_twospike1;
                rom_addr_threespike1 <= rom_addr_threespike1;
                rom_addr_fourspike1 <= rom_addr_fourspike1;
                rom_addr_twostair <= rom_addr_twostair;
                rom_addr_threestair <= rom_addr_threestair;
                rom_addr_fourstair <= rom_addr_fourstair;
                rom_addr_player <= rom_addr_player;
            end    
        end
    end   
end

always @(posedge clk_easy or negedge rst)begin
    if(!rst)life <= 3'd4;
    else if ((player_y == twospike_y) && (player_x == twospike_x + 10'd5 || player_x == twospike_x + 10'd45) && cs == playing)life <= life - 1;
    else if (player_y == twospike_y1 &&(player_x == twospike_x1 || player_x == twospike_x1 + 10'd40) && cs == playing)life <= life - 1;
    else if ((player_y == threespike_y) && (player_x == threespike_x || player_x == threespike_x + 10'd40 || player_x == threespike_x + 10'd80) && cs == playing)life <= life - 1;
    else if ((player_y == fourspike_y) && (player_x == fourspike_x || player_x == fourspike_x + 10'd40 || player_x == fourspike_x + 10'd80 || player_x == fourspike_x + 10'd120) && cs == playing)life <= life - 1;
    else if ((player_y == threespike_y1) && (player_x == threespike_x1 + 10'd10 || player_x == threespike_x1 + 10'd50 || player_x == threespike_x1 + 10'd90) && cs == playing)life <= life - 1;
    else if (player_y == 10'd421 && onstair == 0 && cs == playing)life <= 0;
    else if (player_y == 10'd61 && onstair && cs == playing)life <= 0;
    else life <= life;
end
/*
always @(posedge clk or negedge rst)begin
    if(!rst)onstair <= 1;
    else if (player_y == (twostair_y - 10'd40) && (player_x == twostair_x + 10'd5 || player_x == twostair_x + 10'd45))onstair <= 1;
    else if (player_y == (threestair_y - 10'd40) && (player_x == threestair_x + 10'd5 || player_x == threestair_x + 10'd45 || player_x == threestair_x + 10'd85))onstair <= 1;
    else if (player_y == (fourstair_y - 10'd40) && (player_x == fourstair_x + 10'd5 || player_x == fourstair_x + 10'd45 || player_x == fourstair_x + 10'd85 || player_x == fourstair_x + 10'd125))onstair <= 1;
    else if (player_y == (twospike_y - 10'd40) && (player_x == twospike_x + 10'd5 || player_x == twospike_x + 10'd45))onstair <= 1;
    else if (player_y == (threespike_y - 10'd40) && (player_x == threespike_x + 10'd5 || player_x == threespike_x + 10'd45 || player_x == threespike_x + 10'd85))onstair <= 1;
    else if (player_y == (fourspike_y - 10'd40) && (player_x == fourspike_x + 10'd5 || player_x == fourspike_x + 10'd45 || player_x == fourspike_x + 10'd85 || player_x == fourspike_x + 10'd125))onstair <= 1;
    else if (player_y == (twostair_y1 - 10'd40) && (player_x == twostair_x1 + 10'd5 || player_x == twostair_x1 + 10'd45))onstair <= 1;
    else if (player_y == (threestair_y1 - 10'd40) && (player_x == threestair_x1 + 10'd5 || player_x == threestair_x1 + 10'd45 || player_x == threestair_x1 + 10'd85))onstair <= 1;
    else if (player_y == (fourstair_y1 - 10'd40) && (player_x == fourstair_x1 + 10'd5 || player_x == fourstair_x1 + 10'd45 || player_x == fourstair_x1 + 10'd85 || player_x == fourstair_x1 + 10'd125))onstair <= 1;
    else if (player_y == (twospike_y1 - 10'd40) && (player_x == twospike_x1 + 10'd5 || player_x == twospike_x1 + 10'd45))onstair <= 1;
    else if (player_y == (threespike_y1 - 10'd40) && (player_x == threespike_x1 + 10'd5 || player_x == threespike_x1 + 10'd45 || player_x == threespike_x1 + 10'd85))onstair <= 1;
    else if (player_y == (fourspike_y1 - 10'd40) && (player_x == fourspike_x1 + 10'd5 || player_x == fourspike_x1 + 10'd45 || player_x == fourspike_x1 + 10'd85 || player_x == fourspike_x1 + 10'd125))onstair <= 1;
    else if (player_y == (twostair_y2 - 10'd40) && (player_x == twostair_x2 + 10'd5 || player_x == twostair_x2 + 10'd45))onstair <= 1;
    else onstair <= 0;
end
*/
reg [26:0]cnt;
reg [26:0]counter;
reg on;

always @(posedge clk or negedge rst) begin
    if(!rst)cnt<=27'd0;
    else begin
        if(switch==0)begin
            if(cnt > 27'b010000000000000000000000000)cnt <= 27'd0;
            else if(!onstair)cnt <= cnt + 1;
            else cnt <= 0;
        end
        else begin
            if(cnt > 27'b001000000000000000000000000)cnt <= 27'd0;
            else if(!onstair)cnt <= cnt + 1;
            else cnt <= 0;
         end
	end
end

always @(posedge clk or negedge rst) begin
    if(!rst)counter<=27'd0;
    else if (cs == playing)counter <= counter + 1;
    else;
    clk_led <= counter[23];
    clk_easy <= counter[26];
    clk_drop <= counter[25];
end

always @(*) begin
    if(switch==0)begin
        if(cnt == 27'b010000000000000000000000000) on = 1;
        else on = 0;
     end
     else begin
        if(cnt == 27'b001000000000000000000000000) on = 1;
        else on = 0;
     end
end

reg threestair_on;
reg twostair_on;
reg twostair_on1;
reg twostair_on2;
reg threestair_on1;
reg fourstair_on;
reg fourspike_on;
reg threespike_on;
reg threespike_on1;
reg twospike_on;
reg twospike_on1;

always @(posedge clk or negedge rst) begin
    if(!rst) player_y <= 10'd181;
    else begin
        if(cs == playing) begin
            if(onstair && threestair_on) player_y <= threestair_y  - 10'd50;
            else if(onstair && twostair_on) player_y <= twostair_y  - 10'd50;
            else if(onstair && twostair_on1) player_y <= twostair_y1  - 10'd50;
            else if(onstair && twostair_on2) player_y <= twostair_y2  - 10'd50;
            else if(onstair && threestair_on1) player_y <= threestair_y1  - 10'd50;
            else if(onstair && fourstair_on)  player_y <= fourstair_y  - 10'd50;
            else if(onstair && fourspike_on)  player_y <= fourspike_y;
            else if(onstair && threespike_on) player_y <= threespike_y;
            else if(onstair && threespike_on1) player_y <= threespike_y1;
            else if(onstair && twospike_on) player_y <= twospike_y;
            else if(onstair && twospike_on1) player_y <= twospike_y1;
            else if(on) player_y <= player_y + 10'd60;
            else player_y <= player_y;
        end
        else player_y <= player_y ;
    end
end  /* 3str*/

always @(posedge clk or negedge rst)begin
    if(!rst) begin onstair <= 1; threestair_on <= 1; twostair_on <= 0;twostair_on2<=0;twostair_on1<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
    else begin
/* 3str*/  if(player_y + 10'd50 == threestair_y && (threestair_x + 10'd5 == player_x || threestair_x + 10'd45 == player_x || threestair_x + 10'd85 == player_x))begin onstair <= 1; threestair_on <= 1; twostair_on <= 0;twostair_on1<=0;twostair_on2<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
/* 2str*/  else if (player_y  + 10'd50 == twostair_y && (player_x == twostair_x + 10'd5 || player_x == twostair_x + 10'd45))begin onstair <= 1; threestair_on <= 0; twostair_on <= 1;twostair_on1<=0;twostair_on2<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
/* 2str1*/ else if (player_y + 10'd50 == twostair_y1 && (player_x == twostair_x1 + 10'd5 || player_x == twostair_x1 + 10'd45))begin onstair <= 1; threestair_on <= 0; twostair_on <= 0;twostair_on1<=1;twostair_on2<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
/* 2str2*/ else if (player_y + 10'd50 == twostair_y2 && (player_x == twostair_x2 + 10'd5 || player_x == twostair_x2 + 10'd45))begin onstair <= 1; threestair_on <= 0; twostair_on <= 0;twostair_on1<=0;twostair_on2<=1;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
/* 3str1*/ else if (player_y + 10'd50 == threestair_y1 && (player_x == threestair_x1 + 10'd5 || player_x == threestair_x1 + 10'd45 || player_x == threestair_x1 + 10'd85))begin onstair <= 1; threestair_on <= 0; twostair_on <= 0;twostair_on1<=0;twostair_on2<=0;threestair_on1<=1;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
/* 4str*/  else if (player_y + 10'd50 == fourstair_y  && (player_x == fourstair_x + 10'd5 || player_x == fourstair_x + 10'd45 || player_x == fourstair_x + 10'd85 || player_x == fourstair_x + 10'd125))begin onstair <= 1; threestair_on <= 0; twostair_on <= 0;twostair_on1<=0;twostair_on2<=0;threestair_on1<=0;fourstair_on<=1;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
/* 4spk*/ else if (player_y == fourspike_y  && (player_x == fourspike_x || player_x == fourspike_x + 10'd40 || player_x == fourspike_x + 10'd80 || player_x == fourspike_x + 10'd120))begin onstair <= 1; threestair_on <= 0; twostair_on <= 0;twostair_on1<=0;twostair_on2<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=1;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
        else if (player_y == threespike_y && (player_x == threespike_x || player_x == threespike_x + 10'd40 || player_x == threespike_x + 10'd80))begin onstair <= 1; threestair_on <= 0; twostair_on <= 0;twostair_on1<=0;twostair_on2<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=1;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
        else if (player_y == threespike_y1 && (player_x == threespike_x1 + 10'd10 || player_x == threespike_x1 + 10'd50 || player_x == threespike_x1 + 10'd90))begin onstair <= 1; threestair_on <= 0; twostair_on <= 0;twostair_on1<=0;twostair_on2<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=1;twospike_on<=0;twospike_on1<=0;end
        else if (player_y == twospike_y &&(player_x == twospike_x + 10'd5 || player_x == twospike_x + 10'd45))begin onstair <= 1; threestair_on <= 0; twostair_on <= 0;twostair_on1<=0;twostair_on2<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=1;twospike_on1<=0;end 
        else if (player_y == twospike_y1 &&(player_x == twospike_x1 || player_x == twospike_x1 + 10'd40))begin onstair <= 1; threestair_on <= 0; twostair_on <= 0;twostair_on1<=0;twostair_on2<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=1;end 
        else begin onstair <= 0; threestair_on <= 0; twostair_on <= 0;twostair_on1<=0;twostair_on2<=0;threestair_on1<=0;fourstair_on<=0;fourspike_on<=0;threespike_on<=0;threespike_on1<=0;twospike_on<=0;twospike_on1<=0;end
    end
end
always @(posedge clk or negedge rst)begin
    if(!rst)player_x <= 10'd5;
    else if (de_s0 && cs == playing)player_x <= player_x + 10'd40;
    else if (de_s3 && cs == playing)player_x <= player_x - 10'd40;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        twospike_x <= 10'd800;
        twospike_y <= 10'd600;
    end
    else if (twospike_y == 10'd61 && cs == playing)begin
        twospike_x <= 10'd800;
        twospike_y <= 10'd600;
    end
    else if (twospike_y > 10'd61 && twospike_y <= 10'd421 && cs == playing)twospike_y <= twospike_y - 10'd60;
    else if (counter_easy == 5'd2 && cs == playing)begin
        twospike_x <= 10'd160;
        twospike_y <= 10'd421;
    end
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        threespike_x <= 10'd800;
        threespike_y <= 10'd600;
    end
    else if (threespike_y == 10'd61 && cs == playing)begin
        threespike_x <= 10'd800;
        threespike_y <= 10'd600;
    end
    else if (threespike_y > 10'd61 && threespike_y <= 10'd421 && cs == playing)threespike_y <= threespike_y - 10'd60;
    else if (counter_easy == 5'd4 && cs == playing)begin
        threespike_x <= 10'd5;
        threespike_y <= 10'd421;
    end
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        fourspike_x <= 10'd5;
        fourspike_y <= 10'd361;
    end
    else if (fourspike_y == 10'd61 && cs == playing)begin
        fourspike_x <= 10'd800;
        fourspike_y <= 10'd600;
    end
    else if (fourspike_y > 10'd61 && fourspike_y <= 10'd421 && cs == playing)fourspike_y <= fourspike_y - 10'd60;
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        twostair_x <= 10'd160;
        twostair_y <= 10'd291;
    end
    else if (twostair_y == 10'd111 && cs == playing)begin
        twostair_x <= 10'd800;
        twostair_y <= 10'd600;
    end
    else if (twostair_y > 10'd111 && twostair_y <= 10'd471 && cs == playing)twostair_y <= twostair_y - 10'd60;
    else if (counter_easy == 5'd11 && cs == playing)begin
        twostair_x <= 10'd80;
        twostair_y <= 10'd471;
    end
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        threestair_x <= 10'd0;
        threestair_y <= 10'd231;
    end
    else if (threestair_y == 10'd111 && cs == playing)begin
        threestair_x <= 10'd800;
        threestair_y <= 10'd600;
    end
    else if (threestair_y > 10'd111 && threestair_y <= 10'd471 && cs == playing)threestair_y <= threestair_y - 10'd60;
    else if (counter_easy == 5'd6 && cs == playing)begin
        threestair_x <= 10'd80;
        threestair_y <= 10'd471;
    end
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        fourstair_x <= 10'd800;
        fourstair_y <= 10'd600;
    end
    else if (fourstair_y == 10'd111 && cs == playing)begin
        fourstair_x <= 10'd800;
        fourstair_y <= 10'd600;
    end
    else if (fourstair_y > 10'd111 && fourstair_y <= 10'd471 && cs == playing)fourstair_y <= fourstair_y - 10'd60;
    else if (counter_easy == 5'd3 && cs == playing)begin
        fourstair_x <= 10'd160;
        fourstair_y <= 10'd471;
    end
    else if (counter_easy == 5'd13 && cs == playing)begin
        fourstair_x <= 10'd0;
        fourstair_y <= 10'd471;
    end
    else;
end

always @(posedge clk_difficulty or negedge rst)
begin
    if(!rst)begin
        twospike_x1 <= 10'd800;
        twospike_y1 <= 10'd600;
    end
    else if (twospike_y1 == 10'd61 && cs == playing)begin
        twospike_x1 <= 10'd800;
        twospike_y1 <= 10'd600;
    end
    else if (twospike_y1 > 10'd61 && twospike_y1 <= 10'd421 && cs == playing)twospike_y1 <= twospike_y1 - 10'd60;
    else if (counter_easy == 5'd9 && cs == playing)begin
        twospike_x1 <= 10'd5;
        twospike_y1 <= 10'd421;
    end
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        threespike_x1 <= 10'd800;
        threespike_y1 <= 10'd600;
    end
    else if (threespike_y1 == 10'd61 && cs == playing)begin
        threespike_x1 <= 10'd800;
        threespike_y1 <= 10'd600;
    end
    else if (threespike_y1 > 10'd61 && threespike_y1 <= 10'd421 && cs == playing)threespike_y1 <= threespike_y1 - 10'd60;
    else if (counter_easy == 5'd12 && cs == playing)begin
        threespike_x1 <= 10'd195;
        threespike_y1 <= 10'd421;
    end
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        fourspike_x1 <= 10'd800;
        fourspike_y1 <= 10'd600;
    end
    else if (fourspike_y1 == 10'd61 && cs == playing)begin
        fourspike_x1 <= 10'd800;
        fourspike_y1 <= 10'd600;
    end
    else if (fourspike_y1 > 10'd61 && fourspike_y1 <= 10'd421 && cs == playing)fourspike_y1 <= fourspike_y1 - 10'd60;
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        twostair_x1 <= 10'd240;
        twostair_y1 <= 10'd411;
    end
    else if (twostair_y1 == 10'd111 && cs == playing)begin
        twostair_x1 <= 10'd800;
        twostair_y1 <= 10'd600;
    end
    else if (twostair_y1 > 10'd111 && twostair_y1 <= 10'd471 && cs == playing)twostair_y1 <= twostair_y1 - 10'd60;
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        threestair_x1 <= 10'd800;
        threestair_y1 <= 10'd600;
    end
    else if (threestair_y1 == 10'd111 && cs == playing)begin
        threestair_x1 <= 10'd800;
        threestair_y1 <= 10'd600;
    end
    else if (threestair_y1 > 10'd111 && threestair_y1 <= 10'd471 && cs == playing)threestair_y1 <= threestair_y1 - 10'd60;
    else if (counter_easy == 5'd8 && cs == playing)begin
        threestair_x1 <= 10'd200;
        threestair_y1 <= 10'd471;
    end
    else;
end

always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        fourstair_x1 <= 10'd800;
        fourstair_y1 <= 10'd600;
    end
    else if (fourstair_y1 == 10'd111 && cs == playing)begin
        fourstair_x1 <= 10'd800;
        fourstair_y1 <= 10'd600;
    end
    else if (fourstair_y1 > 10'd111 && fourstair_y1 <= 10'd471 && cs == playing)fourstair_y1 <= fourstair_y1 - 10'd60;
    else;
end


always @(posedge clk_difficulty or negedge rst)begin
    if(!rst)begin
        twostair_x2 <= 10'd800;
        twostair_y2 <= 10'd600;
    end
    else if (twostair_y2 == 10'd111 && cs == playing)begin
        twostair_x2 <= 10'd800;
        twostair_y2 <= 10'd600;
    end
    else if (twostair_y2 > 10'd111 && twostair_y2 <= 10'd471 && cs == playing)twostair_y2 <= twostair_y2 - 10'd60;
    else if (counter_easy == 5'd1 && cs == playing)begin
        twostair_x2 <= 10'd80;
        twostair_y2 <= 10'd471;
    end
    else;
end


endmodule
