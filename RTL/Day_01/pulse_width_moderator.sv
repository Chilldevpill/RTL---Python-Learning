module pulse_width_moderator #(
  parameter RESOLUTION = 8) (input logic clk, input logic rst_n, input logic[RESOLUTION-1 : 0] duty_cycle, output logic pwm_out);
  logic[RESOLUTION-1 : 0] counter;
  
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      counter <= '0;
    else
      counter <= counter + 1'b1;
  end
  
  assign pwm_out = counter < duty_cycle;
  
endmodule