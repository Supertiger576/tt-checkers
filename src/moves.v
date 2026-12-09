module moves #(
)(
    input  wire [7:0] ui_in,    // Dedicated inputs
    input  wire       clk,      // clock
    input  wire       rst_n,     // reset_n - low to reset
    input wire [2:0] board [7:0][7:0],
    input wire [2:0] turn,
    output reg [7:0] pos[0:1],
    output reg valid_move_2,
    output reg [7:0] prev_pos [0:1],
    output reg [7:0] empty_this [0:1],
    output wire king


);
reg [7:0] prev_in;
wire valid_move;

accept truth(
    .clk(clk),
    .rst_n(rst_n),
    .pos(prev_pos),
    .new_pos(pos),
    .board(board),
    .valid_move(valid_move),
    .king(king),
    .turn(turn),
    .empty_this(empty_this)
);
always@(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    pos[0] <= 8'd1;
    pos[1] <= 8'd0;
    prev_in <= 8'd8;
    valid_move_2 <= 1'b0;
    prev_pos[0] <= 8'd0;
    prev_pos[1] <= 8'd0;


  end else if ((ui_in == 8'd16)&&(board[pos[1]][pos[0]]!=3'b000)) begin
    prev_pos <= pos;

    end else begin
      if((ui_in != prev_in)) begin
        prev_in <= ui_in;
        case(ui_in) 
          8'd1: pos[0] <= (pos[0] > (0)) ? (pos[0]-1'b1) : pos[0];
          8'd2: pos[0] <= (pos[0]<7) ? pos[0]+1'b1: pos[0];
          8'd4: pos[1] <= (pos[1]> (0)) ? pos[1]-1'b1: pos[1];
          8'd8: pos[1] <= (pos[1]<7) ? pos[1]+1'b1: pos[1];
          default: begin
          end             
    endcase
  if ((ui_in==8'd32)) begin
    if (valid_move) begin
      valid_move_2 <= valid_move;
    end else begin
      valid_move_2 <= 1'b0;
    end 
    end 
      end else begin
        valid_move_2 <= 1'b0;
      end 
end 
end
endmodule
