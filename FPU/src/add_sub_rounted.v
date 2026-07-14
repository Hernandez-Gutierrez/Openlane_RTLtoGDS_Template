//designed 07/11/2025
//Oscar Urbina Burguete
`timescale 1ns / 1ps

module add_sub_rounted(G, R, S, Exponent_stage3, Mantisa_stage3, mantissa_rounted, Exponent_out);

//variables internas provenientes de FPU_mult2
input G, R, S;
input [7:0] Exponent_stage3;
input [22:0] Mantisa_stage3;

//variables y calculos para el redondeo round to nearest even 
wire round;
output [22:0] mantissa_rounted;
output [7:0] Exponent_out; 

//aplicar el redondeo a la mantisa
assign round = (G & (R | S)) | (G & ~R & ~S & Mantisa_stage3[0]);
assign mantissa_rounted = Mantisa_stage3 + {22'b0, round};
//sumar 1 al exponente en caso de que se desborde la mantisa con el redondeo
assign Exponent_out = ((Mantisa_stage3[22:0] == 23'b11111111111111111111111) && round) ? Exponent_stage3 + 1 : Exponent_stage3; 
endmodule
