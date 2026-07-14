//Designed 21/11/2025
//Oscar Urbina Burguete

    `timescale 1ns / 1ps
    
    //modulo top de FPU
    module add_sub_top(clk, reset, i_data, select, iA, iB, out, flag_invalid, flag_overflow, flag_underflow, flag_valid);
      
    //variables generales
    input clk, reset, i_data; 
    input [1:0] select;
    
    //variables de entrada
    input[31:0] iA, iB;
      
    //variables de FPU_converter
    wire A_sign, B_sign;
    wire [7:0] A_exponent, B_exponent; 
    wire [23:0] A_mantisa, B_mantisa;
    wire A_NaN, B_NaN;
    wire A_inf, B_inf;
    wire A_subnormal, B_subnormal;
    wire A_zero, B_zero;
    wire A_normal, B_normal;
      
    //variables de FPU_add_combinational1
    wire signed [9:0] exp_large;
    wire[47:0] A_mantisa_cloud2, B_mantisa_cloud2;
      
    //variables de FPU_mult
    wire signed[9:0] Exponent_stage1;
    wire[47:0] Mantisa_stage1;
    wire Sign_stage1;
    wire Out_inf_stage1, Out_NaN_stage1, Out_zero_stage1;
    wire [31:0] NaN_stage1;
    wire i_data_stage1;
    
    //variables de FPU_mult_combinational
    wire signed [9:0] shift;  
    wire signed [9:0] shift_subnormal;
      
    //variables de FPU_mult_normalization
    wire Sign_stage2;
    wire signed [9:0] Exponent_stage2;
    wire [47:0] Mantisa_stage2;
    wire i_data_stage2;
    wire Out_inf_stage2, Out_NaN_stage2, Out_zero_stage2;
    wire [31:0] NaN_stage2;
    
    //variables de FPU_mult2
    wire Sign_stage3, G, R, S;
    wire [7:0] Exponent_stage3;
    wire [22:0] Mantisa_stage3;
    wire Out_inf_stage3, Out_NaN_stage3, Out_zero_stage3;
    wire [31:0] NaN_stage3;
    wire i_data_stage3;
    
    //variables de FPU_mult_rounted
    wire [22:0] mantissa_rounted;
    wire [7:0] Exponent_out;
    
    //variable de salida en FPU_normalization
    output[31:0] out;
    output flag_invalid, flag_overflow, flag_underflow, flag_valid;  
    
    add_sub_converter Cloud_1(   //variables de entrada
                            .iA(iA),.iB(iB),
                            //variables de salida
                            .A_sign( A_sign),.A_exponent(A_exponent),.A_mantisa(A_mantisa),.B_sign(B_sign),.B_exponent(B_exponent),
                            .B_mantisa(B_mantisa),.A_NaN(A_NaN),.B_NaN(B_NaN),. A_inf(A_inf),.B_inf(B_inf),
                            .A_subnormal(A_subnormal),.B_subnormal(B_subnormal),.A_zero(A_zero),.B_zero(B_zero),.A_normal(A_normal),.B_normal(B_normal));
    
    add_sub_combinational1 Cloud2( //variables de entrada
                            .A_exponent(A_exponent),.B_exponent(B_exponent),.A_mantisa(A_mantisa),.B_mantisa(B_mantisa),
                            //salidas a FPU_add1
                            .A_mantisa_cloud2(A_mantisa_cloud2),.B_mantisa_cloud2(B_mantisa_cloud2),.exp_large(exp_large));
                               
    add_sub_1 Stage_1(   //variables generales
                        .clk(clk),.reset(reset),.i_data(i_data),.select(select),
                        //variables de FPU_converter
                        .iA(iA),.iB(iB),.A_sign(A_sign),.B_sign(B_sign),
                        .A_mantisa_cloud2(A_mantisa_cloud2),.B_mantisa_cloud2(B_mantisa_cloud2),.exp_large(exp_large),.A_NaN(A_NaN),.B_NaN(B_NaN),. A_inf(A_inf),.B_inf(B_inf),
                        .A_subnormal(A_subnormal),.B_subnormal(B_subnormal),.A_zero(A_zero),.B_zero(B_zero),.A_normal(A_normal),.B_normal(B_normal),
                        //variables de salida a FPU_mult_combinational
                        .i_data_stage1(i_data_stage1),.Sign_stage1(Sign_stage1),.Exponent_stage1(Exponent_stage1),.Mantisa_stage1(Mantisa_stage1),
                        .Out_inf_stage1(Out_inf_stage1),.Out_NaN_stage1(Out_NaN_stage1),.Out_zero_stage1(Out_zero_stage1),.NaN_stage1(NaN_stage1));
                    
    add_sub_combinational2 Cloud_2(  //variables proveniente de FPU_mult                                
                                    .Mantisa_stage1(Mantisa_stage1),.Exponent_stage1(Exponent_stage1),
                                     //variable de salida a FPU_mult2
                                    .shift(shift),.shift_subnormal(shift_subnormal));
                                                                      
    add_sub_normalization Stage_2( //variables generales
                                    .clk(clk),.reset(reset),.i_data_stage1(i_data_stage1), 
                                    //variables proveniente de FPU_mult                                
                                    .Exponent_stage1(Exponent_stage1),.Mantisa_stage1(Mantisa_stage1),.Sign_stage1(Sign_stage1),.Out_inf_stage1(Out_inf_stage1),.Out_NaN_stage1(Out_NaN_stage1),.Out_zero_stage1(Out_zero_stage1),.NaN_stage1(NaN_stage1), 
                                    //variable proveniente de FPU_mult_combinational
                                    .shift_subnormal(shift_subnormal),.shift(shift),
                                    //variable de salida a FPU_mult2
                                    .Exponent_stage2(Exponent_stage2),.Mantisa_stage2(Mantisa_stage2),.i_data_stage2(i_data_stage2),
                                    .Sign_stage2(Sign_stage2),.Out_inf_stage2(Out_inf_stage2),.Out_NaN_stage2(Out_NaN_stage2),.Out_zero_stage2(Out_zero_stage2),.NaN_stage2(NaN_stage2));                                                                           
                                
    add_sub_2 Stage_3(  //variables generales
                        .clk(clk),.reset(reset),.i_data_stage2(i_data_stage2),
                        //Variables provenientes de FPU_mult
                        .Sign_stage2(Sign_stage2),.Out_inf_stage2(Out_inf_stage2),.Out_NaN_stage2(Out_NaN_stage2),.Out_zero_stage2(Out_zero_stage2),.NaN_stage2(NaN_stage2), 
                        //variables proveniente de FPU_mult_combinational2                                
                        .Exponent_stage2(Exponent_stage2),.Mantisa_stage2(Mantisa_stage2),
                        //variable de salida
                        .i_data_stage3(i_data_stage3),.Sign_stage3(Sign_stage3),.Exponent_stage3(Exponent_stage3),.Mantisa_stage3(Mantisa_stage3),
                        .Out_inf_stage3(Out_inf_stage3),.Out_NaN_stage3(Out_NaN_stage3),.Out_zero_stage3(Out_zero_stage3),.NaN_stage3(NaN_stage3),.G(G),.R(R),.S(S));  
                        
   add_sub_rounted Cloud_3( //variables proveniente de FPU_mult2                                
                                    .Exponent_stage3(Exponent_stage3),.Mantisa_stage3(Mantisa_stage3),.G(G),.R(R),.S(S),                                  
                                    //variable de salida a FPU_normalization
                                    .mantissa_rounted(mantissa_rounted),.Exponent_out(Exponent_out));                                                                              
                                
    FPU_packaging Stage_4(  //variables generales
                                .clk(clk),.reset(reset),.i_data_stage3(i_data_stage3),
                                //variables de NaN o inf
                                .Out_inf_stage3(Out_inf_stage3),.Out_NaN_stage3(Out_NaN_stage3),.Out_zero_stage3(Out_zero_stage3),.NaN_stage3(NaN_stage3),
                                //variables de FPU_mult2
                                .Sign_stage3(Sign_stage3),
                                //variables de FPU_mult_combinational3
                                .mantissa_rounted(mantissa_rounted),.Exponent_out(Exponent_out),
                                //variable de salida
                                .out(out),.flag_invalid(flag_invalid),.flag_overflow(flag_overflow),.flag_underflow(flag_underflow),.flag_valid(flag_valid));  
                                  
    endmodule
