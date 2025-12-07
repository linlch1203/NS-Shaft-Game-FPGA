`timescale 1ns / 1ps

module segment(value,seg);
    input  [3:0]value;
    output reg [7:0]seg;
    always @(*)
        case (value)
        4'b0000 :seg = 8'b01111110;
        4'b0001 :seg = 8'b00110000;
        4'b0010 :seg = 8'b01101101; 
        4'b0011 :seg = 8'b01111001;
        4'b0100 :seg = 8'b00110011;
        4'b0101 :seg = 8'b01011011;  
        4'b0110 :seg = 8'b01011111;
        4'b0111 :seg = 8'b01110000;
        4'b1000 :seg = 8'b01111111;
        4'b1001 :seg = 8'b01111011;
        default :seg = 8'b00000000;
        endcase
endmodule

