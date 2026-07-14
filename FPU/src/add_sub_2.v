//designed 10/10/2025
//Oscar Urbina Burguete
    
`timescale 1ns / 1ps
//Stage 3
module add_sub_2(clk, reset, i_data_stage2, Sign_stage2, Exponent_stage2, Mantisa_stage2, Sign_stage3, Exponent_stage3, Mantisa_stage3,
                 Out_inf_stage2, Out_NaN_stage2, Out_zero_stage2, NaN_stage2, Out_inf_stage3, Out_NaN_stage3, Out_zero_stage3, NaN_stage3, i_data_stage3, G, R, S);
 //variables generales                
 input clk, reset;
 
//variables provenientes de FPU_mult
input Sign_stage2, i_data_stage2;
input Out_inf_stage2, Out_NaN_stage2, Out_zero_stage2 ;
input [31:0] NaN_stage2;

//variables provenientes de FPU_mult_combinational2 
input signed [9:0] Exponent_stage2; 
input [47:0] Mantisa_stage2;

//salidas a enviar a FPU_normalization
output reg Sign_stage3, i_data_stage3, G, R, S;
output reg [7:0] Exponent_stage3;
output reg [22:0] Mantisa_stage3;
output reg Out_inf_stage3, Out_NaN_stage3, Out_zero_stage3;
output reg [31:0] NaN_stage3;

    //asignacion de signo, exponente y mantisa resultante junto con las variables G, R y S para el redondeo
    always@(posedge reset, posedge clk)
        begin
        if (reset)
            begin   
                Sign_stage3 <= 0;       G <= 0;                 R <= 0;   
                Exponent_stage3 <= 0;   Mantisa_stage3 <= 0;    S <= 0;
                Out_inf_stage3 <= 0;    Out_NaN_stage3 <= 0;    NaN_stage3 <= 0;
                Out_zero_stage3 <= 0;
            end 
        else 
            begin
                //variables pipeline
                Sign_stage3 <= Sign_stage2;
                Mantisa_stage3 <= Mantisa_stage2[47:25];
                Out_inf_stage3 <= Out_inf_stage2; 
                Out_NaN_stage3 <= Out_NaN_stage2;
                Out_zero_stage3 <= Out_zero_stage2;
                NaN_stage3 <= NaN_stage2;
                i_data_stage3 <= i_data_stage2;
                //variales Guard, Round, Sticky para redondeo
                G <= Mantisa_stage2[24];
                R <= Mantisa_stage2[23];
                S <= |Mantisa_stage2[22:0];      
                //overflow si el exponente es mayor a 254                      
                if(Exponent_stage2 > 254)               
                    Exponent_stage3 <= 8'd255;
                //deja en 0 el exponente en caso de ser menor a 0
                else if(Exponent_stage2 <= 0)           
                    Exponent_stage3 <= 8'd0;
                //tomar el exponente sin signo 
                else 
                    Exponent_stage3 <= $unsigned(Exponent_stage2[7:0]);                                                                                               
                end         
        end           
endmodule
