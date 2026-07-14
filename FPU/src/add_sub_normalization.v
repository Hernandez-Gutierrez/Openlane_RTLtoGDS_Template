//designed 07/11/2025
//Oscar Urbina Burguete
`timescale 1ns / 1ps
//stage 2
module add_sub_normalization(clk, reset, i_data_stage1, Out_inf_stage1, Out_NaN_stage1, Out_zero_stage1, NaN_stage1, Sign_stage1, Exponent_stage1, Mantisa_stage1, shift, shift_subnormal, Exponent_stage2, Mantisa_stage2,
                               NaN_stage2, Out_inf_stage2, Out_NaN_stage2, Out_zero_stage2, i_data_stage2, Sign_stage2 );

    //variabls generales
    input clk, reset, i_data_stage1;
    input [31:0] NaN_stage1;
    input Out_inf_stage1, Out_NaN_stage1, Out_zero_stage1;

    //variable proveniente de FPU_mult
    input Sign_stage1;
    input signed [9:0] Exponent_stage1; 
    input [47:0] Mantisa_stage1;
    input signed [9:0] shift;
    input signed [9:0] shift_subnormal;

    //variables de salida a FPU_mult2
    output reg signed [9:0] Exponent_stage2;
    output reg [47:0] Mantisa_stage2;
    
    //variables pipeline
    output reg [31:0] NaN_stage2;
    output reg Out_inf_stage2, Out_NaN_stage2, Out_zero_stage2, i_data_stage2, Sign_stage2;
    
    //variables internas 
    //banderas
    //reg overflow,normalizacion,subnormal,normal;
    
    always@(posedge reset, posedge clk)
        begin
            if (reset) begin
                // inicializa tus señales
                Sign_stage2      <= 0;  Out_inf_stage2   <= 0;  Out_NaN_stage2   <= 0;
                NaN_stage2       <= 0;  i_data_stage2    <= 0;  Mantisa_stage2   <= 0;
                Exponent_stage2  <= 0;  Out_zero_stage2  <= 0; 
                //overflow         <= 0;  normalizacion    <= 0;
                //subnormal        <= 0;  normal           <= 0;
            end else begin
                Sign_stage2 <= Sign_stage1;
                Out_inf_stage2 <= Out_inf_stage1; 
                Out_NaN_stage2 <= Out_NaN_stage1;
                Out_zero_stage2 <= Out_zero_stage1;
                NaN_stage2 <= NaN_stage1;
                i_data_stage2 <= i_data_stage1;
                //Normalizacion
                // caso de overflow por mantisa entre 2-4, se hace 1 shift a la derecha para normalizar
                if (shift == 0 && Mantisa_stage1[47] == 1 && Exponent_stage1 >= 0) 
                    begin
                        Mantisa_stage2 <= Mantisa_stage1 << 1;
                        Exponent_stage2 <= Exponent_stage1 + 1;  
                      /*overflow <= 1; 
                        normalizacion <= 0;
                        subnormal <= 0;
                        normal <= 0; */                       
                    end
                //caso de normalizacion, mantisa entre 0-1 pero con exponente todavia dentro del rango de 1-254
                else if (((Exponent_stage1 - $signed(shift)) >= 1) && shift != 0 && Exponent_stage1 > 0) 
                    begin
                        Mantisa_stage2 <= Mantisa_stage1 << $signed(shift + 2);
                        Exponent_stage2 <= Exponent_stage1 - $signed(shift);
                      /*overflow <= 0; 
                        normalizacion <= 1;
                        subnormal <= 0;
                        normal <= 0;*/   
                    end
                //caso de subnormal, mantisa entre 0-1 pero el exponente no es suficiente para los shift que se necesitan
                else if (((Exponent_stage1 <= $signed(shift)) & Mantisa_stage1[46] == 0) || Exponent_stage1 <= 0)
                    begin                                   
                        Mantisa_stage2 <= (shift_subnormal > 2) ? (Mantisa_stage1 >> shift_subnormal - 2) : 
                                                                 (Mantisa_stage1 << -(shift_subnormal) + 2);
                        Exponent_stage2 <= 0;       
                      /*overflow <= 0; 
                        normalizacion <= 0;
                        subnormal <= 1;
                        normal <= 0;*/                   
                    end
                //caso nomral, donde no se necesita ningun shifteo pero la mantisa a tomar se coloca en la posicion [47:25]
                else
                    begin
                        Mantisa_stage2 <= Mantisa_stage1 << 2;
                        Exponent_stage2 <= Exponent_stage1;
                      /*overflow <= 0; 
                        normalizacion <= 0;
                        subnormal <= 0;
                        normal <= 1;*/   
                    end 
              end
        end                 
endmodule
