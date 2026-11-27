`timescale 1ns/1ps

module tb_pattern_finder ();
  
  logic clk_i = 1'b0;
  logic rstn_i;
  logic in_i = 1'b0;
  logic out_o;
  
  logic[3:0] history = 4'b0;
  int cycles = 0;
  int detection = 0;
  int count_before;
  
  pattern_finder dut(
    .clk_i(clk_i),
    .rstn_i(rstn_i),
    .in_i(in_i),
    .out_o(out_o)
  );
  
  // 10ns clock interval
  always #5 clk_i = ~clk_i;
  
  // Drive a bit and verify the output
  task automatic send_bit(input logic b);
    logic[3:0] next_history;
    logic expected;
    
    begin
      @(negedge clk_i);
      in_i = b;
      
      next_history = {history[2:0], b};
      
      @(posedge clk_i);
      #1;
      
      expected = (next_history == 4'b1011);
      
      if (out_o !== expected)
        $fatal(1, "FAILED CYCLE: %0d, Expected: %b, Got: %b", cycles + 1, expected, out_o);
      
      history = next_history;
      cycles++;
      
      if (out_o) detection++;
      
      $display("Cycle = %0d, in = %b, window = %b, out: %b", cycles, b, history, out_o);
    end
  endtask
  
  // To send a sequence, the MSB first
  task automatic send_sequence(input logic[31:0] bits, input int length);
    begin
      for (int i = length - 1; i >= 0; i--) begin
        send_bit(bits[i]);
      end
    end
  endtask
  
  // Asynchronous Reset Task
  task automatic reset_dut();
    begin
      @(negedge clk_i);
      rstn_i = 1'b0;
      in_i = 1'b0;
      history = 4'b0;
      
      #1;
      if (out_o !== 1'b0)
        $fatal(1, "FAILED Asynchronous Reset");
      
      @(negedge clk_i);
      rstn_i = 1'b1;
    end
  endtask
  
  
  initial begin
    
    rstn_i = 1'b0;
    
    $dumpfile("pattern_finder.vcd");
    $dumpvars(0, tb_pattern_finder);
    
    // TEST 1: OVERLAPPING DETECTION
    reset_dut();
    count_before = detection;
    
    send_sequence(7'b1011011, 7); // Technically, this task sends bit one at a time
    if (detection - count_before != 2) begin
      $fatal(1, "TEST 1 FAILED: Expected 2 detections");
    end
    
    
    // TEST 2: REPITION AND THEN ANOTHER MATCH
    reset_dut();
    count_before = detection;
    
    send_sequence(25'b1111011101111001111011111, 25);
    if (detection - count_before != 3) begin
      $fatal(1, "TEST 2 FAILED: Expected 3 detections");
    end
    
    
    // TEST 3: RESET DURING PARTIAL PATTERN
    reset_dut();
    send_sequence(3'b101, 3);
    
    reset_dut();
    count_before = detection;
    
    send_sequence(1'b1, 1);
    send_sequence(4'b1011, 4);
    if (detection - count_before != 1) begin
      $fatal(1, "TEST 3 FAILED: Expection only one detection after partial reset");
    end
    
    $display("PASS: %0d bits checked, %0d detections", cycles, detection);
    
    $finish();
  end
  
endmodule