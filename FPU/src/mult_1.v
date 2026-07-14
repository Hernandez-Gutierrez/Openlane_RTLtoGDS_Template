// Designed 17/9/2025
// Oscar Urbina Burguete
    
`timescale 1ns / 1ps
//Stage 1
//modulo de multiplicacion
module mult_1(clk, reset, i_data, select, iA, iB, Sign_stage1, Exponent_stage1, Mantisa_stage1, A_sign, B_sign, A_exponent, B_exponent, A_mantisa, B_mantisa, 
                A_NaN, B_NaN, A_inf, B_inf, A_subnormal, B_subnormal, A_zero, B_zero, A_normal, B_normal,
                Out_inf_stage1, Out_NaN_stage1, Out_zero_stage1, NaN_stage1, i_data_stage1);

 //variables provenientes de FPU_converter
input clk, reset, i_data,  A_sign, B_sign;
input [1:0] select;
input [7:0] A_exponent, B_exponent; 
input [23:0] A_mantisa, B_mantisa;
//banderas para deteccion de inf o NaN
input A_NaN, B_NaN;
input A_inf, B_inf;
input A_subnormal, B_subnormal;
input A_zero, B_zero;
input A_normal, B_normal;
//entradas A y B
input [31:0] iA, iB;
//variables de salida;
output reg Sign_stage1, i_data_stage1;    
output reg signed[9:0] Exponent_stage1;       
output reg[47:0] Mantisa_stage1;
output reg Out_inf_stage1, Out_NaN_stage1, Out_zero_stage1;
output reg [31:0] NaN_stage1;
    
    // 00 is add, 01 is sub, 10 is mult, 11 is div
    //operacion XOR de signos, Suma de exponentes y Multiplicacion de mantisas
    always@(posedge reset, posedge clk)
        begin        
            if (reset)
                begin   
                    Sign_stage1 <= 1'b0;       Exponent_stage1 <= 10'sd0;       Mantisa_stage1 <= 48'd0;    
                    Out_inf_stage1 <= 1'b0;    Out_NaN_stage1 <= 1'b0;          NaN_stage1 <= 32'd0;  
                    i_data_stage1 <= 1'b0;
                end             
            else if(select == 2'b10)
                begin
                    //variables para pipeline
                    i_data_stage1 <= i_data;
                    //Operacion XOR, Suma de exponentes y Multiplicacion de mantisas 
                    Sign_stage1 <= A_sign ^ B_sign;            
                    Exponent_stage1 <=  $signed({2'b00, A_exponent}) + $signed({2'b00, B_exponent}) - 10'sd127;
                    Mantisa_stage1 <= A_mantisa * B_mantisa; 
                    
                    //revisa los casos en que la multiplicacion pueda dar una NaN o infinito                                                
                    Out_NaN_stage1 <= (A_NaN | B_NaN) || ((A_inf & B_zero) || (B_inf & A_zero));
                    Out_inf_stage1 <= ((A_inf & (B_normal || B_subnormal)) || (B_inf & (A_normal || A_subnormal)));
                    Out_zero_stage1 <= ((A_zero & (B_normal || B_subnormal)) || (B_zero & (A_normal || A_subnormal)));
                    //en caso de ser NaN devuelve la misma NaN de entrada
                    NaN_stage1 <=    (A_NaN & B_NaN) ? iA :   
                                    (A_NaN & B_inf) ? iA : 
                                    (B_NaN & A_inf) ? iB :     
                                    (A_inf & B_zero) ? iA :         
                                    (B_inf & A_zero) ? iB : 
                                    (A_NaN & B_normal) ? iA : 
                                    (B_NaN & A_normal) ? iB : 
                                    (A_NaN & B_zero) ? iA : 
                                    (B_NaN & A_zero) ? iB : 
                                    (A_NaN & B_subnormal) ? iA :
                                    (B_NaN & A_subnormal) ? iB : 32'd0;                       
                end  
            else
                begin   
                    Sign_stage1 <= 1'b0;       
                    Exponent_stage1 <= 10'sd0;       
                    Mantisa_stage1 <= 48'd0;    
                    Out_inf_stage1 <= 1'b0;    
                    Out_NaN_stage1 <= 1'b0; 
                    Out_zero_stage1 <= 1'b0;         
                    NaN_stage1 <= 32'd0;  
                    i_data_stage1 <= 1'b0;
                end    
        end                         
endmodule
