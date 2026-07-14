//Designed 15/09/2025
//Oscar Urbina Burguete

`timescale 1ns / 1ps

//modulo convertidor a binary32 o FPU de presicion simple
module add_sub_converter(iA, iB, A_sign, B_sign, A_exponent, B_exponent, A_mantisa, B_mantisa,
                     A_NaN, B_NaN, A_inf, B_inf, A_subnormal, B_subnormal, A_zero, B_zero, A_normal, B_normal);

// declaracion de variables
input [31:0] iA, iB;
//variables de asignacion a enviar a FPU_mult
output A_sign, B_sign;
output [7:0] A_exponent, B_exponent;
output [23:0] A_mantisa, B_mantisa;
//variables internas para deteccion de inf o NaN
output A_NaN, B_NaN;
output A_inf, B_inf;
output A_subnormal, B_subnormal;
output A_zero, B_zero;
output A_normal, B_normal;
    //asignacion de de signo
    assign A_sign = iA[31];
    assign B_sign = iB[31];
    //asignacion de exponente, en caso de ser 0 algun exponente se tiene que poner como el minimo representable
    assign A_exponent = (iA[30:23] == 0) ? 8'd1 : iA[30:23];
    assign B_exponent = (iB[30:23] == 0) ? 8'd1 : iB[30:23];
    //asignacion de hidden bit a mantisa
    assign A_mantisa = (iA[30:23] == 0) ? {1'b0, iA[22:0]} : {1'b1, iA[22:0]};
    assign B_mantisa = (iB[30:23] == 0) ? {1'b0, iB[22:0]} : {1'b1, iB[22:0]};
    //Detecta si A o B es una NaN                
    assign A_NaN = ((iA[30:23] == 255) & (iA[22:0] > 0))? 1:0;                        
    assign B_NaN = ((iB[30:23] == 255) & (iB[22:0] > 0))? 1:0;
    //Detecta si A o B es un infinito    
    assign A_inf = ((iA[30:23] == 255) & (iA[22:0] == 0))? 1:0;                        
    assign B_inf = ((iB[30:23] == 255) & (iB[22:0] == 0))? 1:0;
    //Detecta si A o B es subnormal                
    assign A_subnormal = ((iA[30:23] == 0) & (iA[22:0] > 0)) ? 1 : 0;              
    assign B_subnormal = ((iB[30:23] == 0) & (iB[22:0] > 0)) ? 1 : 0;
    //detecta si A o B es un Zero        
    assign A_zero = ((iA[30:23] == 0) & (iA[22:0] == 0))? 1:0;                         
    assign B_zero = ((iB[30:23] == 0) & (iB[22:0] == 0))? 1:0;
    //Detecta A o B es un numero normal        
    assign A_normal = ((iA[30:23] < 255 & iA[30:23] > 0))? 1:0;    
    assign B_normal = ((iB[30:23] < 255 & iB[30:23] > 0))? 1:0;
                             
endmodule
