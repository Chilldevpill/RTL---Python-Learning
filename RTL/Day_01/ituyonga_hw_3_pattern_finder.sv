module pattern_finder (
  input logic clk_i,
  input logic rstn_i,
  input logic in_i,
  
  output logic out_o
);
  typedef enum logic[2:0] {
    IDLE,
    SEEN_1,
    SEEN_10,
    SEEN_101,
    MATCH
  } state_t;
  
  state_t state, next_state;
  
  always_ff @(posedge clk_i or negedge rstn_i) begin
    if (!rstn_i) begin
      state <= IDLE;
    end
    else begin
      state <= next_state;
    end
  end
  
  always_comb begin
    next_state = IDLE;
    
    
    case (state)
      IDLE: begin
        if (in_i)
          next_state = SEEN_1;
        else
          next_state = IDLE;
      end
      
      SEEN_1: begin
        if (in_i)
          next_state = SEEN_1;
        else
          next_state = SEEN_10;
      end
      
      SEEN_10: begin
        if (in_i)
          next_state = SEEN_101;
        else
          next_state = IDLE;
      end
      
      SEEN_101: begin
        if (in_i)
          next_state = MATCH;
        else
          next_state = SEEN_10;
      end
      
      MATCH: begin
        if (in_i)
          next_state = SEEN_1;
        else
          next_state = SEEN_10;
      end
      
      default: next_state = IDLE;
    endcase
  end
  
  
  // OUTPUT LOGIC
  assign out_o = (state == MATCH);
  
  
endmodule