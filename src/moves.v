module moves #(
)(
    input  wire [7:0] ui_in,    // Dedicated inputs
    input  wire       clk,      // clock
    input  wire       rst_n,     // reset_n - low to reset
    input wire [191:0] board,
    input wire [2:0] turn,
    output reg [15:0] pos_flat,
    output reg valid_move_2,
    output wire [15:0] prev_pos_flat,
    output reg [15:0] empty_this,
    output wire king


);
reg [7:0] prev_in;
assign pos_flat = {pos[1], pos[0]};
assign prev_pos_flat = {prev_pos[1], prev_pos[0]};
reg [7:0] pos [0:1];
reg [7:0] prev_pos [0:1];

// Pack the unpacked arrays into output vectors
assign pos_flat = {pos[1], pos[0]};
assign prev_pos_flat = {prev_pos[1], prev_pos[0]};

wire valid_move;
  reg [2:0] board_new [7:0][7:0];  
genvar i, j;
generate
    for (i = 0; i < 8; i = i + 1) begin
        for (j = 0; j < 8; j = j + 1) begin
            assign board_new[i][j] =
                board[((i*8+j)*3) +: 3];
        end
    end
endgenerate
accept truth(
    .clk(clk),
    .rst_n(rst_n),
    .pos_flat(prev_pos_flat),
    .new_pos_flat(pos_flat),
    .board_flat(board),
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


  end else if ((ui_in == 8'd16)&&(board_new[pos[1]][pos[0]]!=3'b000)) begin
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
