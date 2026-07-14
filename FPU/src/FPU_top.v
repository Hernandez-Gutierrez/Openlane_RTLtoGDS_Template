//designed 03/12/2025
//Oscar Urbina Burguete

`timescale 1ns / 1ps

module FPU_top(clk, reset, i_data, select, iA, iB, out_mult, out_add_sub, flag_invalid_mult, flag_overflow_mult, flag_underflow_mult, flag_valid_mult,
                                                                          flag_invalid_add_sub, flag_overflow_add_sub, flag_underflow_add_sub, flag_valid_add_sub);

input clk, reset, i_data;
input [1:0] select;
input [31:0] iA, iB;

output [31:0] out_mult, out_add_sub;
output flag_invalid_mult, flag_overflow_mult, flag_underflow_mult, flag_valid_mult;
output flag_invalid_add_sub, flag_overflow_add_sub, flag_underflow_add_sub, flag_valid_add_sub;

mult_top mult(.clk(clk),.reset(reset),.i_data(i_data),.select(select),.iA(iA),.iB(iB),.out(out_mult),.flag_invalid(flag_invalid_mult),.flag_overflow(flag_overflow_mult),.flag_underflow(flag_underflow_mult),.flag_valid(flag_valid_mult));

add_sub_top add_sub(.clk(clk),.reset(reset),.i_data(i_data),.select(select),.iA(iA),.iB(iB),.out(out_add_sub),.flag_invalid(flag_invalid_add_sub),.flag_overflow(flag_overflow_add_sub),.flag_underflow(flag_underflow_add_sub),.flag_valid(flag_valid_add_sub));

endmodule
