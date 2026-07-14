// Designed 17/9/2025
// Oscar Urbina Burguete
    
`timescale 1ns / 1ps
//Stage 1
//modulo de multiplicacion
module add_sub_1(clk, reset, i_data, select, iA, iB, Sign_stage1, Exponent_stage1, Mantisa_stage1, A_sign, B_sign, exp_large, A_mantisa_cloud2, B_mantisa_cloud2, 
                A_NaN, B_NaN, A_inf, B_inf, A_subnormal, B_subnormal, A_zero, B_zero, A_normal, B_normal,
                Out_inf_stage1, Out_NaN_stage1, Out_zero_stage1, NaN_stage1, i_data_stage1);

 //variables provenientes de FPU_converter
input clk, reset, i_data, A_sign, B_sign;
input [1:0] select;
input signed [9:0] exp_large;  
input [47:0] A_mantisa_cloud2, B_mantisa_cloud2;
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

    always@(posedge reset, posedge clk)
        begin        
            if (reset)
            begin   
                Sign_stage1 <= 1'b0;        Exponent_stage1 <= 10'sd0;       Mantisa_stage1 <= 48'd0;    
                Out_inf_stage1 <= 1'b0;     Out_NaN_stage1 <= 1'b0;          NaN_stage1 <= 32'd0;  
                i_data_stage1 <= 1'b0;      Out_zero_stage1 <= 1'b0;
            end             
        else
            begin
                // 00 is add, 01 is sub, 10 is mult, 11 is div
                //Operacion XOR, Suma de exponentes y Multiplicacion de mantisas 
                Exponent_stage1 <=  $signed(exp_large);
                if (select == 2'b00)
                    begin
                        //variables para pipeline
                        i_data_stage1 <= i_data;
                        Out_NaN_stage1 <= (A_NaN || B_NaN) || ((A_sign & A_inf) & (!B_sign & B_inf)) || ((!A_sign & A_inf) & (B_sign & B_inf));
                        Out_inf_stage1 <= ((A_sign & A_inf) & (B_sign & B_inf)) || ((!A_sign & A_inf) & (!B_sign & B_inf)) || (A_inf & (B_normal | B_subnormal | B_zero)) || (B_inf & (A_normal | A_subnormal | A_zero));
                        Out_zero_stage1 <=  ((iA[30:0] == iB[30:0]) & ((!A_sign & B_sign) || (A_sign & !B_sign))) || 
                                            ((iA == 32'h80000000) & (iB == 32'h80000000)) || ((iA == 32'h00000000) & (iB == 32'h00000000));
                        Sign_stage1 <= (A_sign == B_sign) ? A_sign : ((A_mantisa_cloud2 > B_mantisa_cloud2) ? A_sign : (A_mantisa_cloud2 < B_mantisa_cloud2) ? B_sign : 1'b0);  
                        if(A_sign == B_sign)
                            Mantisa_stage1 <= A_mantisa_cloud2 + B_mantisa_cloud2;
                        else if(A_sign > B_sign)
                            Mantisa_stage1 <= (A_mantisa_cloud2 > B_mantisa_cloud2) ? (A_mantisa_cloud2 - B_mantisa_cloud2) :
                                                                                      (B_mantisa_cloud2 - A_mantisa_cloud2);
                        else 
                            Mantisa_stage1 <= (A_mantisa_cloud2 > B_mantisa_cloud2) ? (A_mantisa_cloud2 - B_mantisa_cloud2) :
                                                                                      (B_mantisa_cloud2 - A_mantisa_cloud2); 
                        //en caso de ser NaN devuelve la misma NaN de entrada
                        NaN_stage1 <=   (A_NaN & B_NaN) ? iA :   
                                        (A_NaN & B_inf) ? iA : 
                                        (B_NaN & A_inf) ? iB :      
                                        (A_NaN & B_normal) ? iA : 
                                        (B_NaN & A_normal) ? iB : 
                                        (A_NaN & B_zero) ? iA : 
                                        (B_NaN & A_zero) ? iB : 
                                        (A_NaN & B_subnormal) ? iA :
                                        (B_NaN & A_subnormal) ? iB :
                                        ((A_sign & A_inf) & (!B_sign & B_inf)) ? iA :
                                        ((!A_sign & A_inf) & (B_sign & B_inf)) ? iB : 32'd0;                                                                                      
                    end
                else if(select == 2'b01)
                    begin
                        //variables para pipeline
                        i_data_stage1 <= i_data;
                        Out_NaN_stage1 <= (A_NaN || B_NaN)|| (A_inf & B_inf & ((A_sign & B_sign) || (!A_sign & !B_sign)));
                        Out_inf_stage1 <= ((A_sign & A_inf) & (!B_sign & B_inf)) || ((!A_sign & A_inf) & (B_sign & B_inf)) || (A_inf & (B_normal | B_subnormal | B_zero)) || (B_inf & (A_normal | A_subnormal | A_zero));
                        Out_zero_stage1 <=  ((iA[30:0] == iB[30:0]) & ((A_sign == B_sign))) || 
                                            (A_zero & B_zero);
                        Sign_stage1 <= (A_sign == !B_sign) ? A_sign : ((A_mantisa_cloud2 > B_mantisa_cloud2) ? A_sign : (A_mantisa_cloud2 < B_mantisa_cloud2) ? !B_sign : 1'b0);        
                        if(A_sign == !B_sign)
                            Mantisa_stage1 <= A_mantisa_cloud2 + B_mantisa_cloud2;
                        else if(A_sign > !B_sign)
                            Mantisa_stage1 <= (A_mantisa_cloud2 > B_mantisa_cloud2) ? (A_mantisa_cloud2 - B_mantisa_cloud2) :
                                                                                      (B_mantisa_cloud2 - A_mantisa_cloud2);
                        else 
                            Mantisa_stage1 <= (A_mantisa_cloud2 > B_mantisa_cloud2) ? (A_mantisa_cloud2 - B_mantisa_cloud2) :
                                                                                      (B_mantisa_cloud2 - A_mantisa_cloud2); 
                        //en caso de ser NaN devuelve la misma NaN de entrada
                        NaN_stage1 <=   (A_NaN & B_NaN) ? iA :   
                                        (A_NaN & B_inf) ? iA : 
                                        (B_NaN & A_inf) ? iB :      
                                        (A_NaN & B_normal) ? iA : 
                                        (B_NaN & A_normal) ? iB : 
                                        (A_NaN & B_zero) ? iA : 
                                        (B_NaN & A_zero) ? iB : 
                                        (A_NaN & B_subnormal) ? iA :
                                        (B_NaN & A_subnormal) ? iB :
                                        ((A_sign & A_inf) & (B_sign & B_inf)) ? iA :
                                        ((!A_sign & A_inf) & (!B_sign & B_inf)) ? iB : 32'd0;   
                    end
                else
                    begin
                        Sign_stage1 <= 1'b0;
                        Mantisa_stage1 <= 48'd0;
                        //revisa los casos en que la multiplicacion pueda dar una NaN o infinito    
                        Out_NaN_stage1 <=  1'b0;                                           
                        Out_inf_stage1 <= 1'b0;
                        Out_zero_stage1 <= 1'b0; 
                        NaN_stage1 <= 32'd0;
                        i_data_stage1 <= 1'b0;
                    end                     
            end  
        end                         
endmodule
