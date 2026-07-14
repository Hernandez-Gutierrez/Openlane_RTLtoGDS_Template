//designed 10/21/2025
//Oscar Urbina Burguete

`timescale 1ns / 1ps
//cloud 2
module add_sub_combinational1(A_exponent, B_exponent, A_mantisa, 
                               B_mantisa, A_mantisa_cloud2, B_mantisa_cloud2, exp_large );

input [7:0] A_exponent, B_exponent;
input [23:0] A_mantisa, B_mantisa;

reg [7:0] dif_exp;
output reg signed [9:0] exp_large;
output reg[47:0] A_mantisa_cloud2, B_mantisa_cloud2;

//operaciones, toma el signo mas grande, iguala exponentes y suma mantisas
always@(*)
    begin
        dif_exp = (A_exponent > B_exponent) ? (A_exponent - B_exponent) : (B_exponent - A_exponent);

        exp_large = (A_exponent > B_exponent) ? {2'b00, A_exponent} : ((B_exponent > A_exponent) ? {2'b00, B_exponent} : {2'b00, A_exponent});
        if(A_exponent > B_exponent)
            begin   
                A_mantisa_cloud2 = {1'b0, A_mantisa, 23'b00000000000000000000000};
                B_mantisa_cloud2 = ({1'b0, B_mantisa, 23'b00000000000000000000000} >> (dif_exp));
            end
        else if(B_exponent > A_exponent)
            begin
                A_mantisa_cloud2 = ({1'b0, A_mantisa, 23'b00000000000000000000000} >> (dif_exp));
                B_mantisa_cloud2 = {1'b0, B_mantisa, 23'b00000000000000000000000};
            end
        else 
            begin
                A_mantisa_cloud2 = {1'b0, A_mantisa, 23'b00000000000000000000000};
                B_mantisa_cloud2 = {1'b0, B_mantisa, 23'b00000000000000000000000};
            end
    end
endmodule
