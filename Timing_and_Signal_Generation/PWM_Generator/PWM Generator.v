module pwm_generator(input clk,rst,input [7:0] dutycycle ,output reg [7:0] count,output reg pwm_out);
  
  always @(posedge clk) begin
    if(rst) 
      count<=8'b00000000;
    else if(count==8'd255)
      count<=8'b00000000;
    else
      count<=count+1'b1;
  end
  
  always @(*) begin
    if(rst)
        pwm_out = 1'b0;
    else if(count < dutycycle)
        pwm_out = 1'b1;
    else
        pwm_out = 1'b0;
end
endmodule
