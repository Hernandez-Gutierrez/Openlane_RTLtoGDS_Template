//created 17/09/2025
//Oscar Urbina Burguete

`timescale 1ns / 1ps
//Stage 3
module FPU_packaging(clk, reset, i_data_stage3, out, flag_invalid, flag_overflow, flag_underflow, flag_valid, Sign_stage3, Exponent_out, mantissa_rounted,
                         Out_inf_stage3, Out_NaN_stage3, Out_zero_stage3, NaN_stage3);

output reg[31:0] out;
output reg flag_invalid, flag_overflow, flag_underflow, flag_valid;

//variables generales
input clk, reset;

//variables internas provenientes de FPU_mult2
input Sign_stage3, i_data_stage3; 
input [7:0] Exponent_out;
input [22:0] mantissa_rounted;
input Out_inf_stage3, Out_NaN_stage3, Out_zero_stage3;
input [31:0] NaN_stage3;

wire unused_NaN_bit22 = NaN_stage3[22];

    //Casos especiales de NaN, overflow, underflow 
    always @(posedge reset, posedge clk) 
        begin
            if (reset)   
                begin
                    out <= 0;
                    flag_invalid <= 1'b0;
                    flag_overflow <= 1'b0;
                    flag_underflow <= 1'b0;
                    flag_valid <= 1'b0;
                end
            else if(i_data_stage3)
                begin
                    if(Out_NaN_stage3)
                        begin
                            out<= {NaN_stage3[31:23], 1'b1, NaN_stage3[21:0]}; //NaN
                            flag_invalid <= 1'b1;
                            flag_overflow <= 1'b0;
                            flag_underflow <= 1'b0;
                            flag_valid <= 1'b0;
                        end
                    else if(Out_inf_stage3 || Exponent_out >= 8'd255)
                        begin
                            out<= {Sign_stage3, 8'hFF, 23'b0}; //infinito
                            flag_invalid <= 1'b0;
                            flag_overflow <= 1'b1;
                            flag_underflow <= 1'b0;
                            flag_valid <= 1'b0;
                        end
                    else if (((Exponent_out <= 8'd0) && (mantissa_rounted == 0)) || Out_zero_stage3)
                        begin
                            out <= {Sign_stage3, 8'h00, 23'b0};  // underflow
                            flag_invalid <= 1'b0;
                            flag_overflow <= 1'b0;
                            flag_underflow <= 1'b1;
                            flag_valid <= 1'b0;
                        end
                    else
                        begin
                            out <= {Sign_stage3, Exponent_out, mantissa_rounted};
                            flag_invalid <= 1'b0;
                            flag_overflow <= 1'b0;
                            flag_underflow <= 1'b0;
                            flag_valid <= 1'b1;
                        end
                end   
            else
                begin
                    out <= 32'd0;
                    flag_invalid <= 1'b0;
                    flag_overflow <= 1'b0;
                    flag_underflow <= 1'b0;
                    flag_valid <= 1'b0;
                end 
        end    
endmodule
