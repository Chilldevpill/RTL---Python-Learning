`timescale 1ns/1ps

module tb_logic_gates ();
  
  logic a, b;
  logic y_and, y_or, y_xor;
  
  // Instantiate the logic gates
  and_gate u_and(
    .a(a),
    .b(b),
    .y(y_and)
  );
  
  or_gate u_or(
    .a(a),
    .b(b),
    .y(y_or)
  );
  
  xor_gate u_xor(
    .a(a),
    .b(b),
    .y(y_xor)
  );
  
  initial begin
    //Generate GTKWave form
    $dumpfile("logic_gates.vcd");
    $dumpvars(0, tb_logic_gates);
    
    $display("a b | AND OR XOR");
    
    a = 0;
    b = 0;
    #10;
    $display("%b %b | %b %b %b", a, b, y_and, y_or, y_xor);
    
    a = 0;
    b = 1;
    #10;
    $display("%b %b | %b %b %b", a, b, y_and, y_or, y_xor);
    
    a = 1;
    b = 0;
    #10;
    $display("%b %b | %b %b %b", a, b, y_and, y_or, y_xor);
    
    a = 1;
    b = 1;
    #10;
    $display("%b %b | %b %b %b", a, b, y_and, y_or, y_xor);
    
    $finish();
  end
endmodule